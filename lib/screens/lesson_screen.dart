import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/widgets/app_button.dart';
import 'package:umdeutsch/core/widgets/exercise_controls.dart';
import 'package:umdeutsch/core/widgets/lesson_components.dart';
import 'package:umdeutsch/core/widgets/lesson_result.dart' as result_ui;
import 'package:umdeutsch/lesson/lesson_audio_service.dart';
import 'package:umdeutsch/lesson/lesson_catalog.dart';
import 'package:umdeutsch/lesson/lesson_question.dart';
import 'package:umdeutsch/lesson/lesson_repository.dart';
import 'package:umdeutsch/lesson/lesson_session.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/preview_app.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({
    super.key,
    required this.lessonId,
    required this.onClose,
    required this.onComplete,
    this.repository,
    this.title,
    this.goal,
    this.xp = 10,
  });

  final String lessonId;
  final VoidCallback onClose;
  final ValueChanged<LessonResult> onComplete;
  final LessonRepository? repository;
  final String? title;
  final String? goal;
  final int xp;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late final LessonRepository _repository;
  late final TextEditingController _answerController;
  late String _sessionId;
  LessonSession? _session;
  LessonContent? _content;
  List<LessonQuestion> _questions = const [];
  String? _selected;
  List<String> _selectedWordIds = const [];
  bool _feedbackVisible = false;
  bool _isAlmost = false;
  bool _isCorrect = false;
  bool _listeningReady = false;
  bool _completionSent = false;
  late final LessonAudioService _audioService = LessonAudioService();

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? SharedPreferencesLessonRepository();
    _answerController = TextEditingController();
    _sessionId = 'lesson-model-v1-${widget.lessonId}';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_session == null && _questions.isEmpty) _initialize();
  }

  @override
  void didUpdateWidget(covariant LessonScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lessonId != widget.lessonId) {
      _session = null;
      _content = null;
      _questions = const [];
      _sessionId = 'lesson-model-v1-${widget.lessonId}';
      _completionSent = false;
      _selected = null;
      _selectedWordIds = const [];
      _answerController.clear();
      _initialize();
    }
  }

  Future<void> _initialize() async {
    final content = LessonCatalog.find(widget.lessonId);
    final questions = content?.questions ?? const <LessonQuestion>[];
    final playableQuestions = questions
        .where(
          (question) =>
              question.type != LessonQuestionType.listening ||
              question.acceptedAnswers.isNotEmpty,
        )
        .toList(growable: false);
    final restored = await _repository.loadSession(
      widget.lessonId,
      _sessionId,
      playableQuestions,
    );
    if (!mounted) return;
    final session =
        restored ??
        LessonSession(
          lessonId: widget.lessonId,
          sessionId: _sessionId,
          questions: playableQuestions,
        );
    final currentId = session.currentQuestion?.id;
    final draft = currentId == null ? null : session.draftFor(currentId);
    setState(() {
      _content = content;
      _questions = playableQuestions;
      _session = session;
      _answerController.text = draft ?? '';
      _selected = draft;
      _selectedWordIds = draft == null || draft.isEmpty
          ? const []
          : draft.split(',');
    });
  }

  String get _answer =>
      _session?.currentQuestion?.type == LessonQuestionType.written
      ? _answerController.text.trim()
      : _session?.currentQuestion?.type == LessonQuestionType.wordBank
      ? _selectedWordIds
            .map(
              (id) => _questions
                  .firstWhere((q) => q.type == LessonQuestionType.wordBank)
                  .choices[int.parse(id)],
            )
            .join(' ')
      : _selected ?? '';

  String _normalize(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[.!?]+$'), '')
      .replaceAll(RegExp(r'\s+'), ' ');

  String _localizedQuestionText(LessonQuestion question, String language) {
    final parts = question.prompt.split(' / ');
    if (parts.length != 2) return question.prompt;
    return language == 'de' ? parts.first : parts.last;
  }

  bool _matches(String answer, String expected) =>
      _normalize(answer) == _normalize(expected);

  bool get _correct {
    final q = _session?.currentQuestion;
    return q != null &&
        q.acceptedAnswers.any((answer) => _matches(_answer, answer));
  }

  bool _almost(LessonQuestion q, String answer) {
    if (q.type != LessonQuestionType.written &&
        q.type != LessonQuestionType.wordBank) {
      return false;
    }
    final typed = _normalize(answer)
        .split(' ')
        .where((word) => word.isNotEmpty)
        .toSet();
    return q.acceptedAnswers.any(
      (expected) =>
          typed.intersection(_normalize(expected).split(' ').toSet()).length >=
          2,
    );
  }

  Future<void> _save(LessonSession session) async {
    await _repository.saveSession(session);
  }

  Future<void> _submit() async {
    final session = _session;
    final q = session?.currentQuestion;
    if (session == null || q == null || _answer.isEmpty || _feedbackVisible) {
      return;
    }
    final correct = _correct;
    final isAlmostRetry =
        session.progress[q.id]?.firstAttempt?.outcome ==
            LessonAttemptOutcome.almost &&
        session.progress[q.id]!.attempts.length == 1;
    final almost = !correct && !isAlmostRetry && _almost(q, _answer);
    setState(() {
      _feedbackVisible = true;
      _isCorrect = correct;
      _isAlmost = almost;
    });
    if (session.phase == LessonSessionPhase.corrections) {
      return;
    }
    final updated = isAlmostRetry
        ? session.resolveAlmost(q.id, resolved: correct, answer: _answer)
        : session.recordFirstAttempt(
            q.id,
            correct
                ? LessonAttemptOutcome.correct
                : almost
                ? LessonAttemptOutcome.almost
                : LessonAttemptOutcome.incorrect,
            answer: _answer,
          );
    setState(() => _session = updated);
    await _save(updated);
  }

  Future<void> _next() async {
    final session = _session;
    final q = session?.currentQuestion;
    if (session == null || q == null) return;
    var updated = session;
    if (session.phase == LessonSessionPhase.corrections) {
      updated = session.resolveCorrection(
        q.id,
        correct: _isCorrect,
        listeningEligible:
            q.type != LessonQuestionType.listening || _listeningReady,
        answer: _answer,
      );
    } else {
      updated = session.advanceFirstPass();
    }
    _resetAnswer();
    final nextId = updated.currentQuestion?.id;
    final nextDraft = nextId == null ? null : updated.draftFor(nextId);
    setState(() {
      _session = updated;
      _feedbackVisible = false;
      _isCorrect = false;
      _isAlmost = false;
      _restoreDraft(nextDraft, updated.currentQuestion);
    });
    await _save(updated);
    await _finishIfComplete(updated);
  }

  void _retryAlmost() {
    final session = _session;
    final question = session?.currentQuestion;
    if (session == null || question == null) return;
    final draft = session.draftFor(question.id);
    setState(() {
      _feedbackVisible = false;
      _isAlmost = false;
      _restoreDraft(draft, question);
    });
  }

  void _resetAnswer() {
    _selected = null;
    _selectedWordIds = const [];
    _answerController.clear();
  }

  void _restoreDraft(String? draft, LessonQuestion? question) {
    _answerController.text = question?.type == LessonQuestionType.written
        ? draft ?? ''
        : '';
    _selected =
        question?.type == LessonQuestionType.choice ||
            question?.type == LessonQuestionType.listening
        ? draft
        : null;
    _selectedWordIds =
        question?.type == LessonQuestionType.wordBank &&
            draft != null &&
            draft.isNotEmpty
        ? draft.split(',')
        : const [];
  }

  Future<void> _saveDraft(String? value) async {
    final session = _session;
    final question = session?.currentQuestion;
    if (session == null || question == null) return;
    final updated = session.setDraft(question.id, value);
    _session = updated;
    await _save(updated);
  }

  Future<void> _skipListening() async {
    final session = _session;
    final q = session?.currentQuestion;
    if (session == null || q?.type != LessonQuestionType.listening) return;
    final updated = session.skipListening(q!.id);
    setState(() {
      _session = updated;
      _feedbackVisible = false;
      _resetAnswer();
    });
    await _save(updated);
    await _finishIfComplete(updated);
  }

  Future<void> _confirmExit(AppLocalizations l10n) async {
    final session = _session;
    if (session != null) await _save(session);
    if (!mounted) return;
    final german = Localizations.localeOf(context).languageCode == 'de';
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(german ? 'Lektion verlassen?' : 'Leave lesson?'),
        content: Text(
          german
              ? 'Dein Fortschritt wird gespeichert.'
              : 'Your progress will be saved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(german ? 'Weiterlernen' : 'Keep learning'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.lessonClose),
          ),
        ],
      ),
    );
    if (shouldExit == true) widget.onClose();
  }

  Future<void> _playAudio(LessonQuestion question) async {
    final text =
        question.audioId ??
        (question.acceptedAnswers.isEmpty
            ? null
            : question.acceptedAnswers.first);
    if (text == null) {
      await _skipListening();
      return;
    }
    final played = await _audioService.speak(text);
    if (!mounted) return;
    if (!played) {
      await _skipListening();
      return;
    }
    setState(() => _listeningReady = true);
  }

  Future<void> _finishIfComplete(LessonSession session) async {
    if (session.phase != LessonSessionPhase.complete || _completionSent) return;
    final complete = session.complete(xp: widget.xp);
    if (complete.result == null) return;
    _completionSent = true;
    await _repository.saveSession(complete);
    if (mounted) setState(() => _session = complete);
  }

  void _completeResult() {
    final result = _session?.result;
    if (result != null) widget.onComplete(result);
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final session = _session;
    if (session == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final q = session.currentQuestion;
    final complete = session.phase == LessonSessionPhase.complete;
    final correction = session.phase == LessonSessionPhase.corrections;
    final currentIndex = correction ? session.position : session.position;
    final progress = complete
        ? 1.0
        : correction
        ? 0.9
        : (currentIndex + 1) / (_questions.length + 1);
    final result = session.result ?? session.complete(xp: widget.xp).result;
    if (complete && result != null && !_completionSent) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _finishIfComplete(session);
      });
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            LessonHeader(
              progress: progress,
              count: complete
                  ? ''
                  : correction
                  ? l10n.lessonCorrection
                  : '${currentIndex + 1} / ${_questions.length}',
              onClose: () => _confirmExit(l10n),
            ),
            Expanded(
              child: complete && result != null
                  ? result_ui.LessonResult(
                      firstTryScore: result.percentage ?? 0,
                      xpEarned: result.xp,
                      scoreLabel: l10n.lessonFirstTryScore,
                      xpLabel: l10n.lessonXpEarnedLabel,
                      continueLabel: l10n.lessonDone,
                      heading: l10n.lessonCompleteTitle,
                      message: l10n.lessonResultMessage,
                      onContinue: _completeResult,
                      wasCorrected: session.progress.values.any(
                        (item) => item.attempts.length > 1,
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 560),
                          child: q == null
                              ? const SizedBox.shrink()
                              : _questionContent(q, correction, l10n),
                        ),
                      ),
                    ),
            ),
            if (!complete && q != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: AppButton(
                    buttonText: _feedbackVisible
                        ? (_isAlmost
                              ? l10n.lessonTryAgain
                              : l10n.lessonContinue)
                        : q.type == LessonQuestionType.teaching
                        ? l10n.lessonContinue
                        : l10n.lessonCheck,
                    onPressed: _feedbackVisible
                        ? (_isAlmost ? _retryAlmost : _next)
                        : q.type == LessonQuestionType.teaching
                        ? _next
                        : (_answer.isEmpty ? null : _submit),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _questionContent(
    LessonQuestion q,
    bool correction,
    AppLocalizations l10n,
  ) {
    final language = Localizations.localeOf(context).languageCode;
    final title =
        widget.title ??
        (language == 'de' ? _content?.title.de : _content?.title.en) ??
        l10n.homeLessonHelloTitle;
    final goal =
        widget.goal ??
        (language == 'de' ? _content?.goal.de : _content?.goal.en) ??
        l10n.homeLessonHelloGoal;
    final correct = _feedbackVisible && _isCorrect;
    final state = correct
        ? ExerciseFeedbackState.correct
        : _isAlmost
        ? ExerciseFeedbackState.almost
        : ExerciseFeedbackState.incorrect;
    if (q.type == LessonQuestionType.teaching) {
      return _teachingContent(q, title, goal, language, l10n);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 8),
        Text(correction ? l10n.lessonCorrectionHint : goal),
        const SizedBox(height: 24),
        Text(
          _localizedQuestionText(q, language),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 20),
        if (q.type == LessonQuestionType.choice ||
            q.type == LessonQuestionType.listening)
          ...q.choices.map(
            (choice) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AnswerOption(
                label: choice,
                selected: _selected == choice,
                enabled: !_feedbackVisible,
                onTap: () {
                  setState(() => _selected = choice);
                  _saveDraft(choice);
                },
              ),
            ),
          ),
        if (q.type == LessonQuestionType.written)
          LabeledTextAnswerField(
            controller: _answerController,
            label: l10n.lessonYourAnswer,
            hint: l10n.lessonWrittenHint,
            onChanged: (value) {
              setState(() {});
              _saveDraft(value);
            },
          ),
        if (q.type == LessonQuestionType.wordBank)
          SentenceWordBank(
            items: [
              for (var i = 0; i < q.choices.length; i++)
                WordBankItem(id: '$i', word: q.choices[i]),
            ],
            selectedIds: _selectedWordIds,
            onSelectedIdsChanged: (ids) {
              setState(() => _selectedWordIds = ids);
              _saveDraft(ids.join(','));
            },
            label: l10n.lessonYourSentence,
            emptyMessage: l10n.lessonWordBankEmpty,
            undoLabel: l10n.lessonWordBankClear,
            moveLeftLabel: l10n.lessonMoveLeft,
            moveRightLabel: l10n.lessonMoveRight,
          ),
        if (q.type == LessonQuestionType.listening) ...[
          const SizedBox(height: 12),
          ListeningPrompt(
            prompt: _listeningReady
                ? l10n.lessonTapToListen
                : l10n.lessonAudioPlayed,
            label: l10n.lessonReplayAudio,
            onTap: () => _playAudio(q),
          ),
          TextButton(
            onPressed: _skipListening,
            child: Text(l10n.lessonCantListen),
          ),
        ],
        if (_feedbackVisible) ...[
          const SizedBox(height: 16),
          ExerciseFeedback(
            state: state,
            message: correct
                ? l10n.lessonCorrect
                : _isAlmost
                ? l10n.lessonAlmost
                : l10n.lessonNotQuite,
          ),
          if (_isAlmost)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(l10n.lessonAlmostHint),
            ),
          if (correct && q.explanation != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(q.explanation!),
            ),
          if (!_isAlmost && !correct)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '${l10n.lessonCorrectAnswer}: ${q.acceptedAnswers.join(' / ')}',
              ),
            ),
        ],
      ],
    );
  }

  Widget _teachingContent(
    LessonQuestion question,
    String title,
    String goal,
    String language,
    AppLocalizations l10n,
  ) {
    final content = _content;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final prompt = _localizedQuestionText(question, language);
    final teaching = content == null
        ? question.explanation ?? question.prompt
        : language == 'de'
        ? content.teaching.de
        : content.teaching.en;

    Widget sectionLabel(String label) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        label.toUpperCase(),
        style: textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.primary,
          letterSpacing: 1.1,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: textTheme.headlineLarge),
        const SizedBox(height: 8),
        Text(goal, style: textTheme.bodyLarge),
        const SizedBox(height: 28),
        sectionLabel(language == 'de' ? 'Lektion' : 'Lesson'),
        Text(prompt, style: textTheme.headlineMedium),
        const SizedBox(height: 12),
        Text(teaching, style: textTheme.bodyLarge),
        if (content != null) ...[
          const SizedBox(height: 28),
          sectionLabel(l10n.lessonReadingLabel),
          Text(
            language == 'de' ? content.article.de : content.article.en,
            style: textTheme.bodyLarge?.copyWith(height: 1.55),
          ),
          if (content.dialogue.isNotEmpty) ...[
            const SizedBox(height: 16),
            for (final line in content.dialogue)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 58,
                      child: Text(line.speaker, style: textTheme.titleSmall),
                    ),
                    Expanded(
                      child: Text(
                        language == 'de' ? line.text.de : line.text.en,
                        style: textTheme.bodyLarge,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 18),
          GrammarBlock(
            title: l10n.lessonGrammarLabel,
            child: Text(
              language == 'de' ? content.grammar.de : content.grammar.en,
            ),
          ),
          const SizedBox(height: 24),
          sectionLabel(language == 'de' ? 'Wortschatz' : 'Vocabulary'),
          for (final vocabulary in content.vocabulary)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: VocabularyRow(
                word:
                    '${vocabulary.article == null ? '' : '${vocabulary.article} '}${vocabulary.german}',
                meaning: language == 'de'
                    ? vocabulary.german
                    : vocabulary.english,
              ),
            ),
        ],
      ],
    );
  }
}

@Preview(name: 'Lesson · English', group: 'Lesson', size: Size(390, 844))
Widget lessonScreenEnglishPreview() => wrapAppPreview(
  const LessonScreen(
    lessonId: 'hello',
    onClose: _noop,
    onComplete: _ignoreResult,
  ),
  locale: const Locale('en'),
);

@Preview(name: 'Lesson · Deutsch', group: 'Lesson', size: Size(320, 760))
Widget lessonScreenGermanPreview() => wrapAppPreview(
  const LessonScreen(
    lessonId: 'hello',
    onClose: _noop,
    onComplete: _ignoreResult,
  ),
  locale: const Locale('de'),
);

void _noop() {}
void _ignoreResult(LessonResult result) {}

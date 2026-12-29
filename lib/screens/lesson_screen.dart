import 'dart:async';
import 'dart:math';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:umdeutsch/data/learner_streak.dart';
import 'package:umdeutsch/core/widgets/page_recovery_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/app_button.dart';
import 'package:umdeutsch/core/widgets/exercise_controls.dart';
import 'package:umdeutsch/core/widgets/answer_option.dart';
import 'package:umdeutsch/core/widgets/exercise_feedback.dart';
import 'package:umdeutsch/core/widgets/grammar_block.dart';
import 'package:umdeutsch/core/widgets/lesson_header.dart';
import 'package:umdeutsch/core/widgets/lesson_passage.dart';
import 'package:umdeutsch/core/widgets/tappable_word.dart';
import 'package:umdeutsch/core/widgets/translation_sheet.dart';
import 'package:umdeutsch/core/widgets/vocabulary_row.dart';
import 'package:umdeutsch/core/widgets/lesson_result.dart' as result_ui;
import 'package:umdeutsch/lesson/lesson_audio_service.dart';
import 'package:umdeutsch/lesson/lesson_catalog.dart';
import 'package:umdeutsch/lesson/lesson_question.dart';
import 'package:umdeutsch/lesson/lesson_repository.dart';
import 'package:umdeutsch/lesson/lesson_session.dart';
import 'package:umdeutsch/lesson/practice_catalog.dart';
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
    this.preview = false,
    this.practiceQuestions,
    this.internetConnection,
  }) : assert(practiceQuestions == null || repository != null || preview);

  final String lessonId;
  final VoidCallback onClose;
  final ValueChanged<LessonResult> onComplete;
  final LessonRepository? repository;
  final String? title;
  final String? goal;
  final bool preview;

  /// Supply a curated scored round to reuse the same player in Practice mode.
  final List<LessonQuestion>? practiceQuestions;
  final InternetConnection? internetConnection;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  bool get _isPractice => widget.practiceQuestions != null;
  late final LessonRepository _repository =
      widget.repository ??
      (_isPractice && !widget.preview
          ? throw StateError('Practice needs its own repository')
          : SharedPreferencesLessonRepository());
  final _answerController = TextEditingController();
  final _audioService = LessonAudioService();
  late final _connection = widget.internetConnection ?? InternetConnection();
  StreamSubscription<InternetStatus>? _subscription;
  LessonSession? _session;
  LessonContent? _content;
  String? _selected;
  List<String> _selectedWordIds = const [];
  bool _listeningReady = false;
  bool _isAudioPlaying = false;
  bool _audioPending = false;
  int _audioToken = 0;
  bool _offline = false;
  bool _busy = false;
  bool _exiting = false;
  bool _loadFailed = false;
  bool _saveFailed = false;
  String? _activityDate;
  int _saveVersion = 0;
  BuildContext? _lookupContext;

  bool get _feedbackVisible => _session?.feedback != null;
  bool get _isAlmost => _session?.feedback == LessonAttemptOutcome.almost;
  bool get _isCorrect => _session?.feedback == LessonAttemptOutcome.correct;
  bool get _showTeachingDetails => _session?.teachingDetails == true;

  @override
  void initState() {
    super.initState();
    if (!widget.preview) {
      _subscription = _connection.onStatusChange.listen((status) {
        if (!mounted ||
            status != InternetStatus.disconnected ||
            _session?.result != null) {
          return;
        }
        _cancelAudio();
        setState(() => _offline = true);
      });
    }
    _initialize();
  }

  Future<void> _initialize() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _loadFailed = false;
    });
    try {
      if (!widget.preview && !await _connection.hasInternetAccess) {
        if (mounted) setState(() => _offline = true);
        return;
      }
      final content = _isPractice ? null : LessonCatalog.find(widget.lessonId);
      final questions = widget.practiceQuestions ?? content?.questions;
      if (questions == null ||
          questions.isEmpty ||
          (_isPractice && questions.any((q) => !q.scored))) {
        throw StateError('Missing learning content');
      }
      final saved = widget.preview
          ? null
          : await _repository.loadSession(widget.lessonId, questions);
      if (!mounted) return;
      _content = content;
      final session =
          saved ??
          LessonSession(
            lessonId: widget.lessonId,
            sessionId:
                '${widget.lessonId}-${DateTime.now().microsecondsSinceEpoch}',
            questions: questions,
          );
      _restore(session);
      if (session.phase == LessonSessionPhase.complete) {
        await _finishIfComplete(session);
      } else {
        _enterQuestion();
      }
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _restore(LessonSession session) {
    final q = session.currentQuestion;
    final draft = q == null ? null : session.draftFor(q.id);
    _answerController.text = q?.type == LessonQuestionType.written
        ? draft ?? ''
        : '';
    _selected =
        q?.type == LessonQuestionType.choice ||
            q?.type == LessonQuestionType.listening
        ? draft
        : null;
    _selectedWordIds =
        q?.type == LessonQuestionType.wordBank &&
            draft != null &&
            draft.isNotEmpty
        ? draft
              .split(',')
              .where(
                (id) =>
                    q!.choices.elementAtOrNull(int.tryParse(id) ?? -1) != null,
              )
              .toList()
        : const [];
    setState(() => _session = session);
  }

  String get _answer {
    final q = _session?.currentQuestion;
    if (q == null) return '';
    if (q.type == LessonQuestionType.written) {
      return _answerController.text.trim();
    }
    if (q.type == LessonQuestionType.wordBank) {
      return _selectedWordIds.map((id) => q.choices[int.parse(id)]).join(' ');
    }
    return _selected ?? '';
  }

  bool get _canCheck {
    final q = _session?.currentQuestion;
    if (q == null ||
        _feedbackVisible ||
        _busy ||
        _offline ||
        _saveFailed ||
        _exiting ||
        _answer.isEmpty) {
      return false;
    }
    if (q.type == LessonQuestionType.listening && !_listeningReady) {
      return false;
    }
    if (q.type == LessonQuestionType.wordBank) {
      return _selectedWordIds.toSet().length == q.choices.length;
    }
    if (q.variant == ChoiceVariant.pictureNoun) {
      final parts = _answer.split(' ');
      return parts.length == 2 &&
          q.choices.contains(parts.first) &&
          q.nouns.contains(parts.last);
    }
    return q.type == LessonQuestionType.written || q.choices.contains(_answer);
  }

  Future<bool> _save(LessonSession session) async {
    final version = ++_saveVersion;
    try {
      if (!widget.preview) {
        await _repository.saveSession(session, activityDate: _activityDate);
      }
      if (version == _saveVersion) _activityDate = null;
      return true;
    } catch (_) {
      if (mounted && version == _saveVersion) {
        _cancelAudio();
        setState(() => _saveFailed = true);
      }
      return false;
    }
  }

  Future<void> _retry() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (!widget.preview && !await _connection.hasInternetAccess) {
        if (mounted) setState(() => _offline = true);
        return;
      }
      if (!mounted) return;
      setState(() => _offline = false);
      final session = _session;
      if (session == null || _loadFailed) {
        _busy = false;
        await _initialize();
        return;
      }
      if (_saveFailed && !await _save(session)) return;
      if (!mounted) return;
      setState(() => _saveFailed = false);
      if (session.phase == LessonSessionPhase.complete) {
        await _finishIfComplete(session);
      } else {
        _enterQuestion();
      }
    } catch (_) {
      if (mounted) setState(() => _offline = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveDraft(String value) async {
    final session = _session!;
    if (_feedbackVisible || _busy || _offline || _saveFailed || _exiting) {
      return;
    }
    final updated = session.setDraft(session.currentQuestion!.id, value);
    setState(() => _session = updated);
    await _save(updated);
  }

  Future<void> _submit() async {
    if (!_canCheck) return;
    FocusScope.of(context).unfocus();
    _cancelAudio();
    final session = _session!;
    final q = session.currentQuestion!;
    final correct = q.accepts(_answer);
    final previous = session.progress[q.id];
    final retry =
        previous?.firstAttempt?.outcome == LessonAttemptOutcome.almost &&
        previous!.attempts.length == 1;
    final almost = !correct && previous == null && q.isClose(_answer);
    final outcome = correct
        ? LessonAttemptOutcome.correct
        : almost
        ? LessonAttemptOutcome.almost
        : LessonAttemptOutcome.incorrect;
    var updated = session;
    if (q.scored) {
      _activityDate = LearnerStreak.dateKey(DateTime.now());
      if (session.phase == LessonSessionPhase.firstPass) {
        updated = retry
            ? session.resolveAlmost(q.id, resolved: correct, answer: _answer)
            : session.recordFirstAttempt(q.id, outcome, answer: _answer);
      }
    }
    updated = updated.showFeedback(outcome);
    setState(() {
      _session = updated;
      _busy = true;
    });
    await _save(updated);
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _next() async {
    if (_busy || _offline || _saveFailed) return;
    final session = _session!;
    final q = session.currentQuestion!;
    if (q.type == LessonQuestionType.teaching && !_showTeachingDetails) {
      await _transition(session.showDetails());
      return;
    }
    if (_isAlmost || (q.guided && !_isCorrect)) {
      await _transition(session.dismissFeedback());
      return;
    }
    var next = session.dismissFeedback().setDraft(q.id, null);
    if (session.phase == LessonSessionPhase.corrections) {
      next = next.resolveCorrection(q.id, correct: _isCorrect, answer: _answer);
    } else {
      next = next.advanceFirstPass();
    }
    await _transition(next);
  }

  Future<void> _transition(LessonSession next) async {
    _cancelAudio();
    _busy = true;
    _listeningReady = false;
    _restore(next);
    final saved = await _save(next);
    if (!mounted) return;
    if (saved) {
      if (next.phase == LessonSessionPhase.complete) {
        await _finishIfComplete(next);
      } else {
        _enterQuestion();
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  void _cancelAudio() {
    Tooltip.dismissAllToolTips();
    final lookup = _lookupContext;
    _lookupContext = null;
    if (lookup != null && lookup.mounted) Navigator.pop(lookup);
    _audioToken++;
    _isAudioPlaying = false;
    _audioPending = false;
    if (!widget.preview) unawaited(_audioService.stop());
  }

  void _enterQuestion() {
    _listeningReady = false;
    final q = _session?.currentQuestion;
    if (_feedbackVisible ||
        _offline ||
        _exiting ||
        q?.type != LessonQuestionType.listening) {
      return;
    }
    if (widget.preview) {
      _listeningReady = true;
      return;
    }
    unawaited(_playAudio(q!));
  }

  Future<void> _playAudio(LessonQuestion question) async {
    if (_feedbackVisible || _offline || _exiting) return;
    // Preview the interactive design without requiring a platform TTS channel.
    if (widget.preview) {
      final token = ++_audioToken;
      setState(() {
        _isAudioPlaying = !_isAudioPlaying;
        _listeningReady = true;
      });
      if (_isAudioPlaying) {
        await Future<void>.delayed(const Duration(milliseconds: 600));
        if (mounted && token == _audioToken) {
          setState(() => _isAudioPlaying = false);
        }
      }
      return;
    }
    if (_audioPending) {
      setState(_cancelAudio);
      return;
    }
    final token = ++_audioToken;
    final id = _session!.sessionId;
    bool current() =>
        mounted &&
        token == _audioToken &&
        _session?.sessionId == id &&
        _session?.currentQuestion == question &&
        !_offline &&
        !_exiting;
    _audioPending = true;
    final played = await _audioService.speak(
      question.audioId ?? '',
      onStart: () {
        if (current()) {
          setState(() {
            _isAudioPlaying = true;
            _listeningReady = true;
          });
        }
      },
    );
    if (!current()) return;
    setState(() {
      _audioPending = false;
      _isAudioPlaying = false;
      _listeningReady = played;
    });
    if (!played) await _skipListening();
  }

  Future<void> _skipListening() async {
    final session = _session!;
    final q = session.currentQuestion;
    if (q == null ||
        q.type != LessonQuestionType.listening ||
        _feedbackVisible ||
        _offline) {
      return;
    }
    await _transition(session.skipListening(q.id));
  }

  Future<void> _finishIfComplete(LessonSession session) async {
    if (session.result != null) return;
    try {
      if (widget.preview) {
        setState(() => _session = session.complete(xp: 0));
        return;
      }
      final score = session.complete(xp: 0).result!;
      final receipt = await _repository.completeLesson(score);
      if (mounted) {
        setState(() {
          _session = session.complete(xp: receipt.xpAwarded);
          _offline = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _saveFailed = true);
    }
  }

  Future<void> _completeResult() async {
    if (_busy) return;
    final result = _session!.result!;
    setState(() => _busy = true);
    try {
      if (!widget.preview) await _repository.acknowledge(result);
      if (mounted) widget.onComplete(result);
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _saveFailed = true;
        });
      }
    }
  }

  Future<void> _confirmExit(AppLocalizations l10n) async {
    if (_exiting || (_busy && _session != null)) return;
    if (_session?.result != null) {
      await _completeResult();
      return;
    }
    _exiting = true;
    setState(_cancelAudio);
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isPractice ? l10n.practiceLeaveTitle : l10n.lessonLeaveTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(_isPractice ? l10n.practiceLeaveBody : l10n.lessonLeaveBody),
              const SizedBox(height: 20),
              AppButton(
                buttonText: l10n.lessonKeep,
                onPressed: () => Navigator.pop(context, false),
              ),
              const SizedBox(height: 12),
              AppButton(
                buttonText: _isPractice ? l10n.practiceLeave : l10n.lessonLeave,
                variant: AppButtonVariant.secondary,
                onPressed: () => Navigator.pop(context, true),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (leave == true) {
      if (_isPractice || _session == null || await _save(_session!)) {
        if (mounted) widget.onClose();
        return;
      }
    }
    _exiting = false;
    if (!_saveFailed) _enterQuestion();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _cancelAudio();
    _answerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopScope<LessonResult?>(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _confirmExit(l10n);
      },
      child: _body(l10n),
    );
  }

  Widget _body(AppLocalizations l10n) {
    final session = _session;
    if (_offline || _loadFailed || _saveFailed) {
      return PageRecoveryView(
        title: _offline
            ? l10n.homeOfflineTitle
            : _saveFailed
            ? l10n.lessonSaveError
            : _isPractice
            ? l10n.practiceLoadError
            : l10n.lessonLoadError,
        description: _offline
            ? l10n.homeOfflineDescription
            : _saveFailed
            ? (_isPractice ? l10n.practiceSaveRetry : l10n.lessonSaveRetry)
            : (_isPractice ? l10n.practiceLoadRetry : l10n.lessonLoadRetry),
        icon: _offline
            ? const IconData(0xe4f2, fontFamily: 'PhosphorRegular')
            : Icons.error_outline,
        iconColor: _offline ? AppTheme.feedbackWarningEdge : null,
        isCritical: !_offline,
        retryLabel: l10n.homeRetry,
        onRetry: _retry,
        isRetrying: _busy,
      );
    }
    if (session == null ||
        (session.phase == LessonSessionPhase.complete &&
            session.result == null)) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              LessonHeader(
                progress: 0,
                count: _isPractice ? l10n.navigationPractice : l10n.lessonLearn,
                closeLabel: _isPractice ? l10n.practiceClose : null,
                progressLabel: _isPractice ? l10n.practiceProgress : null,
                onClose: () => _confirmExit(l10n),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text(
                      _isPractice ? l10n.practiceLoading : l10n.lessonLoading,
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 16),
                    for (var i = 0; i < 3; i++)
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: AppTheme.borderSubtle),
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 16,
                        ),
                        child: const Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ColoredBox(
                                  color: AppTheme.progressTrack,
                                  child: SizedBox(width: 136, height: 16),
                                ),
                                SizedBox(height: 8),
                                ColoredBox(
                                  color: AppTheme.progressTrack,
                                  child: SizedBox(width: 92, height: 12),
                                ),
                              ],
                            ),
                            Spacer(),
                            ColoredBox(
                              color: AppTheme.progressTrack,
                              child: SizedBox.square(dimension: 48),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (session.result case final result?) {
      return Scaffold(
        body: result_ui.LessonResult(
          firstTryScore: result.percentage,
          xpEarned: result.xp,
          reviewedCount: _isPractice ? result.eligibleScoredCount : null,
          reviewedLabel: _isPractice ? l10n.practiceReviewedLabel : null,
          reviewedDetail: _isPractice ? l10n.practiceReviewedDetail : null,
          scoreLabel: l10n.lessonFirstTryScore,
          scoreDetail: l10n.lessonResultScoreDetail(
            result.firstTryCorrectCount,
            result.eligibleScoredCount,
          ),
          xpLabel: l10n.lessonXpEarnedLabel,
          xpDetail: l10n.lessonResultXpDetail,
          continueLabel: l10n.lessonContinue,
          heading: _isPractice
              ? l10n.practiceCompleteTitle
              : l10n.lessonCompleteTitle,
          message: [
            if (result.firstTryCorrectCount < result.eligibleScoredCount)
              _isPractice ? l10n.practiceRepairedMessage : l10n.lessonRepaired
            else if (result.eligibleScoredCount > 0)
              _isPractice
                  ? l10n.practiceCompletedMessage
                  : l10n.lessonResultMessage
            else if (_isPractice)
              l10n.practiceNoScoreMessage,
            if (result.skippedCount > 0)
              l10n.lessonSkipped(result.skippedCount),
          ].join(' '),
          onContinue: _completeResult,
        ),
      );
    }
    final q = session.currentQuestion!;
    final correction = session.phase == LessonSessionPhase.corrections;
    final total = correction
        ? session.correctionTotal
        : session.questions.length + (_isPractice ? 0 : 1);
    final position = correction
        ? total - session.correctionQueue.length
        : session.position +
              (_isPractice ||
                      (q.type == LessonQuestionType.teaching &&
                          !_showTeachingDetails)
                  ? 1
                  : 2);
    final retry = _isAlmost || q.guided && !_isCorrect;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            LessonHeader(
              progress: total == 0 ? 0 : position / total,
              correction: correction,
              count: '$position / $total',
              closeLabel: _isPractice ? l10n.practiceClose : null,
              progressLabel: _isPractice ? l10n.practiceProgress : null,
              onClose: () => _confirmExit(l10n),
            ),
            Expanded(
              child: SingleChildScrollView(
                key: ValueKey((q.id, correction, _showTeachingDetails)),
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: AbsorbPointer(
                      absorbing: _busy || _feedbackVisible,
                      child: ExcludeFocus(
                        excluding: _feedbackVisible,
                        child: _questionContent(q, correction, l10n),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: _feedbackVisible
                    ? ExerciseFeedback(
                        state: _isCorrect
                            ? ExerciseFeedbackState.correct
                            : _isAlmost
                            ? ExerciseFeedbackState.almost
                            : ExerciseFeedbackState.incorrect,
                        heading: _isCorrect
                            ? l10n.lessonFeedbackCorrectTitle
                            : _isAlmost
                            ? l10n.lessonFeedbackAlmostTitle
                            : l10n.lessonFeedbackIncorrectTitle,
                        message: _feedbackMessage(q, l10n),
                        actionLabel: retry
                            ? l10n.lessonTryAgain
                            : q.guided && q.variant == ChoiceVariant.article
                            ? l10n.lessonAssess
                            : l10n.lessonContinue,
                        onAction: _next,
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (q.type == LessonQuestionType.listening)
                            TextButton(
                              onPressed: _busy ? null : _skipListening,
                              child: Text(l10n.lessonCantListen),
                            ),
                          AppButton(
                            buttonText: q.type == LessonQuestionType.teaching
                                ? l10n.lessonContinue
                                : l10n.lessonCheck,
                            onPressed: q.type == LessonQuestionType.teaching
                                ? _next
                                : _canCheck
                                ? _submit
                                : null,
                          ),
                        ],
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
    final theme = Theme.of(context);
    if (q.type == LessonQuestionType.teaching) {
      return _teachingContent(
        q,
        widget.goal ?? _content!.goal.forLanguage(language),
        language,
        l10n,
      );
    }
    final bank = q.type == LessonQuestionType.wordBank;
    final listening = q.type == LessonQuestionType.listening;
    final both = q.variant == ChoiceVariant.pictureNoun;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (correction) ...[
          Text(
            l10n.lessonFix,
            style: theme.textTheme.labelLarge?.copyWith(
              color: AppTheme.feedbackWarningEdge,
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (q.allowLookup && language == 'de' && !_isPractice)
          _lookupLine(q.prompt.de)
        else
          Text(
            q.prompt.forLanguage(language),
            style: theme.textTheme.headlineLarge,
          ),
        if (q.hint != null || both) ...[
          const SizedBox(height: 8),
          Text(
            q.hint?.forLanguage(language) ?? l10n.lessonChooseBoth,
            style: theme.textTheme.bodyMedium,
          ),
        ],
        const SizedBox(height: 16),
        if (q.image case final image?) ...[
          SvgPicture.asset(
            image,
            height: 112,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          ),
          const SizedBox(height: 16),
          Text(
            q.source!,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
        ] else if (q.source != null) ...[
          LessonPassage(
            child: q.allowLookup
                ? _lookupLine(q.source!)
                : Text(
                    q.source!,
                    style: q.type == LessonQuestionType.written && !_isPractice
                        ? theme.textTheme.headlineSmall
                        : theme.textTheme.bodyMedium,
                  ),
          ),
          const SizedBox(height: 16),
        ] else if (q.type == LessonQuestionType.choice && _content != null) ...[
          LessonPassage(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final line in _content!.dialogue)
                  if (q.allowLookup)
                    _lookupLine('— ${line.text.de}')
                  else
                    Text(
                      '— ${line.text.de}',
                      style: theme.textTheme.bodyMedium,
                    ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (listening) ...[
          ListeningPrompt(
            prompt: _isPractice
                ? l10n.practiceListenPrompt
                : l10n.lessonListeningOrder,
            label: _isAudioPlaying
                ? l10n.lessonStopAudio
                : l10n.lessonReplayAudio,
            tapLabel: l10n.lessonTapLabel,
            isPlaying: _isAudioPlaying,
            onTap: () => _playAudio(q),
          ),
          const SizedBox(height: 16),
        ],
        if (both) ...[
          _choiceGroup(l10n.lessonArticle, q.choices, 0),
          const SizedBox(height: 16),
          _choiceGroup(l10n.lessonNoun, q.nouns, 1),
        ] else if (q.type == LessonQuestionType.choice || listening)
          for (final choice in q.choices)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AnswerOption(
                label: choice,
                selected: _selected == choice,
                result: !_feedbackVisible
                    ? AnswerOptionResult.none
                    : q.accepts(choice)
                    ? AnswerOptionResult.correct
                    : _selected == choice
                    ? AnswerOptionResult.incorrect
                    : AnswerOptionResult.none,
                enabled: !_feedbackVisible,
                onTap: () {
                  _selected = choice;
                  _saveDraft(choice);
                },
              ),
            ),
        if (q.type == LessonQuestionType.written)
          LabeledTextAnswerField(
            controller: _answerController,
            label: l10n.lessonYourAnswer,
            hint: l10n.lessonWrittenHint,
            onChanged: _saveDraft,
          ),
        if (bank)
          SentenceWordBank(
            items: [
              for (final i in _tileOrder(q))
                WordBankItem(id: '$i', word: q.choices[i]),
            ],
            selectedIds: _selectedWordIds,
            onSelectedIdsChanged: (ids) {
              _selectedWordIds = ids;
              _saveDraft(ids.join(','));
            },
            label: l10n.lessonYourSentence,
            bankLabel: l10n.lessonWordBankLabel,
            emptyMessage: l10n.lessonWordBankEmpty,
            undoLabel: l10n.lessonWordBankClear,
          ),
      ],
    );
  }

  Widget _choiceGroup(String title, List<String> options, int index) {
    final parts = (_selected ?? ' ').split(' ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.labelLarge),
        Wrap(
          spacing: 8,
          children: [
            for (final option in options)
              ChoiceChip(
                label: Text(option),
                selected: parts[index] == option,
                showCheckmark: false,
                selectedColor: AppTheme.accentReward,
                onSelected: (_) {
                  parts[index] = option;
                  _selected = parts.join(' ');
                  _saveDraft(_selected!);
                },
              ),
          ],
        ),
      ],
    );
  }

  final _orders = <String, List<int>>{};
  List<int> _tileOrder(LessonQuestion q) => _orders.putIfAbsent(q.id, () {
    final indices = List.generate(q.choices.length, (i) => i);
    final seed = '${_session!.sessionId}:${q.id}'.codeUnits.fold(
      0,
      (n, c) => (31 * n + c) & 0x7fffffff,
    );
    indices.shuffle(Random(seed));
    if (indices.length > 1 &&
        q.accepts(indices.map((i) => q.choices[i]).join(' '))) {
      indices.add(indices.removeAt(0));
    }
    return indices;
  });

  Widget _teachingContent(
    LessonQuestion question,
    String goal,
    String language,
    AppLocalizations l10n,
  ) {
    final content = _content;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final prompt = content == null
        ? question.prompt.forLanguage(language)
        : goal;
    final teaching = content == null
        ? (question.explanation ?? question.prompt).forLanguage(language)
        : language == 'de'
        ? content.teaching.de
        : content.teaching.en;

    if (_showTeachingDetails && content != null) {
      final vocabulary = content.id == 'cafe'
          ? content.vocabulary.where((item) => item.article != null)
          : content.vocabulary;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.lessonVocabGrammarTitle, style: textTheme.headlineLarge),
          const SizedBox(height: 20),
          for (final item in vocabulary)
            VocabularyRow(
              word: item.displayWord,
              onStop: _audioService.stop,
              meaning: item.english,
              onAudio: () async {
                await _audioService.speak(item.displayWord);
              },
              audioLabel: l10n.lessonReplayAudio,
            ),
          const SizedBox(height: 16),
          GrammarBlock(
            title: l10n.lessonGrammarLabel,
            child: Text(
              language == 'de' ? content.grammar.de : content.grammar.en,
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(prompt, style: textTheme.headlineLarge),
        const SizedBox(height: 8),
        Text(
          l10n.lessonReadDialogue,
          style: textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 20),
        if (content != null && content.dialogue.isNotEmpty)
          LessonPassage(
            title: content.id == 'cafe' ? 'Im Café' : l10n.lessonDialogue,
            onStop: _audioService.stop,
            onAudio: () => _audioService.speak(
              content.dialogue.map((line) => line.text.de).join(' '),
            ),
            audioLabel: l10n.lessonReplayAudio,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final line in content.dialogue)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '— ',
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        ..._dialogueWords(line.text.de),
                      ],
                    ),
                  ),
              ],
            ),
          )
        else
          LessonPassage(child: Text(teaching, style: textTheme.bodyLarge)),
        const SizedBox(height: 16),
        if (content != null && content.dialogue.isNotEmpty) ...[
          Text(
            teaching,
            style: textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
        ],
      ],
    );
  }

  String _feedbackMessage(LessonQuestion question, AppLocalizations l10n) {
    if (_isAlmost) {
      final noun = question.articleCue(_answer);
      return noun == null
          ? l10n.lessonSpellingHint
          : l10n.lessonArticleHint(noun);
    }
    final language = Localizations.localeOf(context).languageCode;
    if (_isCorrect) {
      return question.explanation?.forLanguage(language) ?? l10n.lessonCorrect;
    }
    return '${l10n.lessonCorrectAnswer}: ${question.acceptedAnswers.first}';
  }

  Widget _lookupLine(String line) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    children: _dialogueWords(line),
  );

  List<Widget> _dialogueWords(String line) {
    final words = line.split(RegExp(r'\s+'));
    return [
      for (final word in words) ...[
        Builder(
          builder: (context) {
            final clean = word.toLowerCase().replaceAll(
              RegExp(r'^[^\p{L}]+|[^\p{L}]+$', unicode: true),
              '',
            );
            final gloss = LessonCatalog.dialogueGlosses[clean];
            if (gloss == null) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text(
                  word,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: AppTheme.textSecondary),
                ),
              );
            }
            return TappableWord(
              label: word,
              tooltip: gloss,
              onTap: () async {
                _cancelAudio();
                await showWordTranslationSheet(
                  context: context,
                  builder: (sheetContext) {
                    _lookupContext = sheetContext;
                    final canonical =
                        LessonCatalog.dictionaryForms[clean] ??
                        word.replaceAll(RegExp(r'[^\p{L}]', unicode: true), '');
                    return TranslationSheet(
                      word: canonical,
                      onStop: _audioService.stop,
                      meaning: gloss,
                      onPlay: () async {
                        if (!_offline) await _audioService.speak(canonical);
                      },
                    );
                  },
                );
                _lookupContext = null;
                await _audioService.stop();
              },
            );
          },
        ),
      ],
    ];
  }
}

@Preview(name: 'Lesson · English', group: 'Lesson', size: Size(390, 844))
Widget lessonScreenEnglishPreview() => wrapAppPreview(
  const LessonScreen(
    lessonId: 'hello',
    preview: true,
    onClose: _noop,
    onComplete: _ignoreResult,
  ),
  locale: const Locale('en'),
);

@Preview(name: 'Lesson · Deutsch', group: 'Lesson', size: Size(320, 760))
Widget lessonScreenGermanPreview() => wrapAppPreview(
  const LessonScreen(
    lessonId: 'hello',
    preview: true,
    onClose: _noop,
    onComplete: _ignoreResult,
  ),
  locale: const Locale('de'),
);

@Preview(
  name: 'Practice player · mixed · EN · 390dp',
  group: 'Practice',
  size: Size(390, 844),
)
Widget practiceMixedPlayerPreview() => _practicePlayerPreview(
  PracticeActivity.mixed,
  const {'hello', 'introduce-yourself', 'cafe'},
  const Locale('en'),
);

@Preview(
  name: 'Practice player · German reading · DE · 320dp',
  group: 'Practice',
  size: Size(320, 844),
)
Widget practiceReadGermanPlayerPreview() => _practicePlayerPreview(
  PracticeActivity.readGerman,
  const {'hello'},
  const Locale('de'),
);

@Preview(
  name: 'Practice player · English reading · EN · 390dp',
  group: 'Practice',
  size: Size(390, 844),
)
Widget practiceReadEnglishPlayerPreview() => _practicePlayerPreview(
  PracticeActivity.readEnglish,
  const {'hello', 'introduce-yourself', 'cafe'},
  const Locale('en'),
);

@Preview(
  name: 'Practice player · written · DE · 320dp',
  group: 'Practice',
  size: Size(320, 844),
)
Widget practiceWritingPlayerPreview() => _practicePlayerPreview(
  PracticeActivity.writeGerman,
  const {'hello', 'introduce-yourself', 'cafe'},
  const Locale('de'),
);

@Preview(
  name: 'Practice player · vocabulary · DE · 320dp',
  group: 'Practice',
  size: Size(320, 844),
)
Widget practiceVocabularyPlayerPreview() => _practicePlayerPreview(
  PracticeActivity.vocabulary,
  const {'hello', 'introduce-yourself', 'cafe', 'shopping'},
  const Locale('de'),
);

@Preview(
  name: 'Practice player · missed listening · EN · 390dp',
  group: 'Practice',
  size: Size(390, 844),
)
Widget practiceListeningPlayerPreview() => _practicePlayerPreview(
  PracticeActivity.missed,
  const {'hello'},
  const Locale('en'),
  missed: const {'hello-listening'},
);

@Preview(
  name: 'Practice player · word bank · EN · 390dp',
  group: 'Practice',
  size: Size(390, 844),
)
Widget practiceWordBankPlayerPreview() => _practicePlayerPreview(
  PracticeActivity.missed,
  const {'hello'},
  const Locale('en'),
  missed: const {'hello-bank'},
);

Widget _practicePlayerPreview(
  PracticeActivity activity,
  Set<String> completed,
  Locale locale, {
  Set<String> missed = const {},
}) => wrapAppPreview(
  LessonScreen(
    lessonId: 'practice-${activity.name}',
    practiceQuestions: PracticeCatalog.questionsFor(
      activity,
      completed,
      missed,
      today: DateTime.utc(1970, 1, 1),
    ),
    preview: true,
    onClose: _noop,
    onComplete: _ignoreResult,
  ),
  locale: locale,
);

void _noop() {}
void _ignoreResult(LessonResult result) {}

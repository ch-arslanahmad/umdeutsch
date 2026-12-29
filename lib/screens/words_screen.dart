import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/app_button.dart';
import 'package:umdeutsch/core/widgets/learner_top_bar.dart';
import 'package:umdeutsch/core/widgets/main_bottom_navigation.dart';
import 'package:umdeutsch/core/widgets/page_recovery_view.dart';
import 'package:umdeutsch/core/widgets/screen_state_card.dart';
import 'package:umdeutsch/core/widgets/translation_sheet.dart';
import 'package:umdeutsch/core/widgets/vocabulary_row.dart';
import 'package:umdeutsch/core/widgets/words_loading_skeleton.dart';
import 'package:umdeutsch/core/widgets/words_search_field.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/lesson/lesson_audio_service.dart';
import 'package:umdeutsch/lesson/lesson_catalog.dart';
import 'package:umdeutsch/preview_app.dart';

/// Learned vocabulary, ordered by the learner record's insertion order.
class WordsScreen extends StatefulWidget {
  const WordsScreen({
    super.key,
    required this.displayName,
    required this.streakCount,
    required this.experiencePoints,
    required this.learnedWordIds,
    required this.onDestinationSelected,
    required this.onStreakPressed,
    this.isLoading = false,
    this.loadFailed = false,
    this.onRetry,
    this.active = true,
    this.initialConnection,
    this.internetConnection,
    this.audioService,
  });

  final String displayName;
  final int streakCount;
  final int experiencePoints;

  /// Oldest-to-newest insertion order from LearnerRecord.vocabulary.
  final Set<String> learnedWordIds;
  final ValueChanged<MainDestination> onDestinationSelected;
  final VoidCallback onStreakPressed;
  final bool isLoading;
  final bool loadFailed;
  final Future<void> Function()? onRetry;

  /// Allows a kept-alive tab to cancel audio when another destination opens.
  final bool active;

  /// Optional preview/test initial connectivity; production leaves this unset.
  final bool? initialConnection;
  final InternetConnection? internetConnection;
  final LessonAudioService? audioService;

  @override
  State<WordsScreen> createState() => _WordsScreenState();
}

class _WordsScreenState extends State<WordsScreen> {
  static const _pageSize = 6;
  static final _catalog = <String, LessonVocabulary>{
    for (final lesson in LessonCatalog.lessons)
      for (final word in lesson.vocabulary) word.id: word,
  };

  final _queryController = TextEditingController();
  final _scrollController = ScrollController();
  late final _internet = widget.internetConnection ?? InternetConnection();
  late final _audio = widget.audioService ?? LessonAudioService();
  late bool? _connected = widget.initialConnection;
  StreamSubscription<InternetStatus>? _connectionSubscription;
  int _visibleCount = _pageSize;
  int _connectionGeneration = 0;
  int _audioGeneration = 0;
  bool _checkingConnection = false;
  bool _retryingData = false;
  String? _currentAudioId;
  Completer<void>? _audioCompletion;
  BuildContext? _sheetContext;
  bool _sheetOpening = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    if (widget.initialConnection == null) {
      _connectionSubscription = _internet.onStatusChange.listen((status) {
        _connectionGeneration++;
        _setConnection(status == InternetStatus.connected);
      }, onError: (Object _) => _setConnection(false));
      unawaited(_checkConnection());
    }
  }

  @override
  void didUpdateWidget(covariant WordsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active && !widget.active) {
      unawaited(_stopAudio());
      Tooltip.dismissAllToolTips();
    }
  }

  @override
  void dispose() {
    _connectionSubscription?.cancel();
    _queryController.dispose();
    _scrollController.dispose();
    unawaited(_stopAudio());
    super.dispose();
  }

  Future<void> _checkConnection() async {
    final generation = ++_connectionGeneration;
    if (_connected != null) setState(() => _checkingConnection = true);
    var online = false;
    try {
      online = await _internet.hasInternetAccess;
    } catch (_) {
      // A connectivity check failure belongs to blocking offline recovery.
    }
    if (!mounted || generation != _connectionGeneration) return;
    _setConnection(online);
  }

  void _setConnection(bool online) {
    if (!mounted) return;
    setState(() {
      _connected = online;
      _checkingConnection = false;
    });
    if (!online) {
      unawaited(_stopAudio());
      Tooltip.dismissAllToolTips();
      final sheetContext = _sheetContext;
      if (sheetContext != null &&
          sheetContext.mounted &&
          ModalRoute.of(sheetContext)?.isCurrent == true) {
        Navigator.of(sheetContext).pop();
      }
    }
  }

  Future<void> _retryData() async {
    if (widget.onRetry == null || _retryingData) return;
    setState(() => _retryingData = true);
    try {
      await widget.onRetry!();
    } catch (_) {
      // The parent keeps the failed snapshot until a successful reload.
    } finally {
      if (mounted) setState(() => _retryingData = false);
    }
  }

  void _changeQuery(String value) {
    setState(() {
      _query = value.trim();
      _visibleCount = _pageSize;
    });
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    unawaited(_stopAudio());
  }

  void _clearSearch() {
    _queryController.clear();
    _changeQuery('');
  }

  void _selectDestination(MainDestination destination) {
    if (destination != MainDestination.words) {
      Tooltip.dismissAllToolTips();
      unawaited(_stopAudio());
    }
    widget.onDestinationSelected(destination);
  }

  Future<void> _openStreak() async {
    Tooltip.dismissAllToolTips();
    await _stopAudio();
    if (mounted) widget.onStreakPressed();
  }

  List<LessonVocabulary> get _learnedWords => [
    for (final id in widget.learnedWordIds.toList(growable: false).reversed)
      ?_catalog[id],
  ];

  String _normalize(String value) =>
      value.toLowerCase().trim().replaceAll('ß', 'ss');

  bool _matches(LessonVocabulary word, String query) {
    final q = _normalize(query);
    return _normalize(word.displayWord).contains(q) ||
        _normalize(word.english).contains(q);
  }

  String _displayWord(LessonVocabulary word) => word.article == null
      ? word.german
      : '${word.article}\u00a0${word.german}';

  String _meaning(LessonVocabulary word, AppLocalizations l10n) {
    final gender = switch (word.article) {
      'der' => l10n.wordsMasculine,
      'die' => l10n.wordsFeminine,
      'das' => l10n.wordsNeuter,
      _ => null,
    };
    return gender == null ? word.english : '${word.english} · $gender';
  }

  String? _illustration(LessonVocabulary word) => switch (word.id) {
    'kaffee' || 'tee' => 'assets/illustrations/openmoji/hot-beverage-2615.svg',
    _ => null,
  };

  Future<void> _playWord(LessonVocabulary word, String audioId) {
    if (_connected != true || !widget.active) return Future.value();
    // Resolve the previous button's visual future even if the device's TTS
    // engine reports cancellation late. Only the latest request owns audio.
    _finishAudioVisual();
    final generation = ++_audioGeneration;
    _currentAudioId = audioId;
    final completion = Completer<void>();
    _audioCompletion = completion;
    unawaited(_speak(word.displayWord, generation, completion));
    return completion.future;
  }

  Future<void> _speak(
    String text,
    int generation,
    Completer<void> completion,
  ) async {
    var played = false;
    try {
      played = await _audio.speak(text);
    } catch (_) {
      // Do not leave the shared speaker stuck in its playing state.
    } finally {
      if (!completion.isCompleted) completion.complete();
    }
    if (!mounted || generation != _audioGeneration) return;
    _currentAudioId = null;
    _audioCompletion = null;
    if (!played && _connected == true && widget.active) {
      final messenger = ScaffoldMessenger.maybeOf(context);
      messenger?.hideCurrentSnackBar();
      messenger?.showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.wordsAudioUnavailable),
        ),
      );
    }
  }

  void _finishAudioVisual() {
    final completion = _audioCompletion;
    if (completion != null && !completion.isCompleted) completion.complete();
    _audioCompletion = null;
    _currentAudioId = null;
  }

  Future<void> _stopAudio([String? audioId]) async {
    if (_currentAudioId == null ||
        (audioId != null && _currentAudioId != audioId)) {
      return;
    }
    _audioGeneration++;
    _finishAudioVisual();
    await _audio.stop();
  }

  Future<void> _openWord(LessonVocabulary word) async {
    if (_sheetOpening) return;
    _sheetOpening = true;
    try {
      await _stopAudio();
      if (!mounted || _connected != true || !widget.active) return;
      FocusScope.of(context).unfocus();
      final l10n = AppLocalizations.of(context)!;
      final audioId = 'sheet:${word.id}';
      await showWordTranslationSheet(
        context: context,
        builder: (sheetContext) {
          _sheetContext = sheetContext;
          return TranslationSheet(
            word: _displayWord(word),
            meaning: _meaning(word, l10n),
            illustrationAsset: _illustration(word),
            onPlay: () => _playWord(word, audioId),
            onStop: () => _stopAudio(audioId),
          );
        },
      );
    } finally {
      _sheetContext = null;
      _sheetOpening = false;
      await _stopAudio();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_connected == false) {
      return PageRecoveryView(
        title: l10n.homeOfflineTitle,
        description: l10n.homeOfflineDescription,
        icon: const IconData(0xe4f2, fontFamily: 'PhosphorRegular'),
        iconColor: AppTheme.feedbackWarningEdge,
        retryLabel: l10n.homeRetry,
        onRetry: _checkConnection,
        isRetrying: _checkingConnection,
      );
    }

    final learned = _learnedWords;
    final matches = _query.isEmpty
        ? learned
        : learned.where((word) => _matches(word, _query)).toList();
    final loading = widget.isLoading || _connected == null;
    final showSearch = loading || (!widget.loadFailed && learned.isNotEmpty);

    return Scaffold(
      appBar: LearnerTopBar(
        displayName: widget.displayName,
        streakCount: widget.streakCount,
        experiencePoints: widget.experiencePoints,
        onStreakPressed: _openStreak,
      ),
      bottomNavigationBar: MainBottomNavigation(
        selectedDestination: MainDestination.words,
        onDestinationSelected: _selectDestination,
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Tooltip(
                message: l10n.navigationWordsTooltip,
                child: Text(
                  l10n.navigationWords,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
              ),
              if (showSearch) ...[
                const SizedBox(height: 12),
                WordsSearchField(
                  controller: _queryController,
                  hint: l10n.wordsSearchHint,
                  enabled: !loading,
                  onChanged: _changeQuery,
                ),
              ],
              const SizedBox(height: 12),
              if (loading || (!widget.loadFailed && matches.isNotEmpty)) ...[
                Text(
                  _query.isEmpty
                      ? l10n.wordsRecentlyLearned
                      : l10n.wordsMatchCount(matches.length),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppTheme.textSecondary,
                    fontSize: 14,
                    height: 20 / 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Expanded(
                child: loading
                    ? _loadingRows(l10n)
                    : widget.loadFailed
                    ? _centered(
                        ScreenStateCard(
                          icon: const IconData(
                            0xe4e2,
                            fontFamily: 'PhosphorRegular',
                          ),
                          title: l10n.wordsErrorTitle,
                          description: l10n.wordsErrorDescription,
                          actionLabel: l10n.homeRetry,
                          actionVariant: AppButtonVariant.critical,
                          onAction: widget.onRetry == null ? null : _retryData,
                          isLoading: _retryingData,
                        ),
                      )
                    : learned.isEmpty
                    ? _centered(
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SvgPicture.asset(
                              'assets/illustrations/openmoji/open-book-1f4d6.svg',
                              width: 72,
                              height: 72,
                              excludeFromSemantics: true,
                            ),
                            const SizedBox(height: 16),
                            ScreenStateCard(
                              iconAsset:
                                  'assets/illustrations/navigation/books.svg',
                              title: l10n.wordsFirstTitle,
                              description: l10n.wordsFirstDescription,
                              actionLabel: l10n.wordsStartLesson,
                              onAction: () =>
                                  _selectDestination(MainDestination.home),
                            ),
                          ],
                        ),
                      )
                    : matches.isEmpty
                    ? _centered(
                        ScreenStateCard(
                          icon: const IconData(
                            0xe30c,
                            fontFamily: 'PhosphorRegular',
                          ),
                          title: l10n.wordsNoMatchesTitle,
                          description: l10n.wordsNoMatchesDescription,
                          actionLabel: l10n.wordsClearSearch,
                          actionVariant: AppButtonVariant.secondary,
                          onAction: _clearSearch,
                        ),
                      )
                    : _wordList(matches, l10n),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _centered(Widget child) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 20),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: (constraints.maxHeight - 20)
              .clamp(0, double.infinity)
              .toDouble(),
        ),
        child: Center(child: child),
      ),
    ),
  );

  Widget _loadingRows(AppLocalizations l10n) => Semantics(
    label: l10n.wordsLoading,
    liveRegion: true,
    child: ListView.separated(
      padding: const EdgeInsets.only(bottom: 20),
      itemCount: _pageSize,
      itemBuilder: (_, _) => const VocabularyRowSkeleton(),
      separatorBuilder: (_, _) => const SizedBox(height: 8),
    ),
  );

  Widget _wordList(List<LessonVocabulary> words, AppLocalizations l10n) {
    final visible = words.take(_visibleCount).toList();
    final hasMore = visible.length < words.length;
    final isSearching = _query.isNotEmpty;
    return ListView.separated(
      key: const PageStorageKey<String>('learned-words'),
      controller: _scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.only(bottom: 20),
      itemCount: visible.length + (hasMore ? 1 : 0) + (isSearching ? 1 : 0),
      separatorBuilder: (_, index) =>
          SizedBox(height: index == visible.length - 1 ? 12 : 8),
      itemBuilder: (context, index) {
        if (index < visible.length) {
          final word = visible[index];
          return VocabularyRow(
            key: ValueKey(word.id),
            word: _displayWord(word),
            meaning: _meaning(word, l10n),
            gloss: word.english,
            onLookup: () => _openWord(word),
            audioLabel: l10n.lessonReplayAudio,
            onAudio: () => _playWord(word, word.id),
            onStop: () => _stopAudio(word.id),
          );
        }
        if (hasMore && index == visible.length) {
          // The complete learned ID set is already in memory. Append the next
          // slice immediately rather than manufacturing a loading delay.
          return AppButton(
            buttonText: l10n.wordsLoadMore,
            variant: AppButtonVariant.ghost,
            onPressed: () => setState(() => _visibleCount += _pageSize),
          );
        }
        return AppButton(
          buttonText: l10n.wordsClearSearch,
          variant: AppButtonVariant.ghost,
          onPressed: _clearSearch,
        );
      },
      findItemIndexCallback: (key) {
        if (key is! ValueKey<String>) return null;
        final index = visible.indexWhere((word) => word.id == key.value);
        return index < 0 ? null : index;
      },
    );
  }
}

@Preview(name: 'Words · latest · English', group: 'Pages', size: Size(390, 844))
Widget wordsLatestEnglishPreview() => _previewWords(locale: 'en');

@Preview(name: 'Words · latest · German', group: 'Pages', size: Size(320, 844))
Widget wordsLatestGermanPreview() => _previewWords(locale: 'de');

@Preview(name: 'Words · first use', group: 'Pages', size: Size(320, 844))
Widget wordsFirstUsePreview() => _previewWords(locale: 'en', empty: true);

@Preview(name: 'Words · loading', group: 'Pages', size: Size(390, 844))
Widget wordsLoadingPreview() => _previewWords(locale: 'en', loading: true);

@Preview(name: 'Words · load error', group: 'Pages', size: Size(320, 844))
Widget wordsErrorPreview() => _previewWords(locale: 'de', failed: true);

@Preview(name: 'Words · offline', group: 'Pages', size: Size(320, 844))
Widget wordsOfflinePreview() => _previewWords(locale: 'en', online: false);

Widget _previewWords({
  required String locale,
  bool empty = false,
  bool loading = false,
  bool failed = false,
  bool online = true,
}) => wrapAppPreview(
  WordsScreen(
    displayName: 'Arslan',
    streakCount: empty ? 0 : 3,
    experiencePoints: empty ? 0 : 60,
    learnedWordIds: empty
        ? const {}
        : {
            for (final lesson in LessonCatalog.lessons.take(3))
              for (final word in lesson.vocabulary) word.id,
          },
    onDestinationSelected: (_) {},
    onStreakPressed: () {},
    isLoading: loading,
    loadFailed: failed,
    onRetry: () async {},
    initialConnection: online,
    audioService: _PreviewAudio(),
  ),
  locale: Locale(locale),
);

/// Keeps previews interactive without pretending to access native TTS.
class _PreviewAudio extends LessonAudioService {
  @override
  Future<bool> speak(String utterance, {void Function()? onStart}) async {
    onStart?.call();
    await Future<void>.delayed(const Duration(seconds: 1));
    return true;
  }

  @override
  Future<void> stop() async {}
}

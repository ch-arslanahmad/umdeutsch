import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/app_button.dart';
import 'package:umdeutsch/data/learner_streak.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';
import 'package:umdeutsch/preview_app.dart';

class StreakScreen extends StatefulWidget {
  const StreakScreen({
    super.key,
    required this.onDone,
    this.streak,
    this.activityDatesOverride,
  });

  final VoidCallback onDone;
  final LearnerStreak? streak;
  final Set<String>? activityDatesOverride;

  @override
  State<StreakScreen> createState() => _StreakScreenState();
}

class _StreakScreenState extends State<StreakScreen> {
  late final LearnerStreak _streak = widget.streak ?? LearnerStreak();
  Set<String> _dates = const {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final dates = widget.activityDatesOverride ?? await _streak.activityDates();
    if (!mounted) return;
    setState(() {
      _dates = dates;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final weekRange =
        '${DateFormat('d', locale).format(monday)}–${DateFormat('d MMM', locale).format(monday.add(const Duration(days: 6)))}';
    final run = _countFrom(today);
    final strings = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.surfaceBase,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - 88,
                      ),
                      child: Column(
                        children: [
                          SizedBox(
                            height: constraints.maxHeight < 720 ? 48 : 216,
                          ),
                          SvgPicture.asset(
                            'assets/illustrations/navigation/streak-fill.svg',
                            width: 64,
                            height: 64,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _loading
                                ? '…'
                                : run == 0
                                ? strings.streakStart
                                : strings.streakTitle(run),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineLarge
                                ?.copyWith(fontSize: 32, height: 40 / 32),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _loading
                                ? strings.streakLoading
                                : run == 0
                                ? strings.streakStartDescription
                                : run == 1
                                ? strings.streakFirstDescription
                                : strings.streakDescription(run),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: AppTheme.textSecondary),
                          ),
                          const SizedBox(height: 44),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  strings.streakThisWeek,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(
                                        fontFamily: 'Manrope',
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ),
                              Text(
                                weekRange,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: AppTheme.textSecondary),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(7, (index) {
                              final date = monday.add(Duration(days: index));
                              final key = _dateKey(date);
                              final isToday = date == today;
                              final complete = _dates.contains(key);
                              final missed = date.isBefore(today) && !complete;
                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 1,
                                  ),
                                  child: _StreakDay(
                                    weekday: DateFormat(
                                      'E',
                                      locale,
                                    ).format(date),
                                    dayNumber: DateFormat(
                                      'd',
                                      locale,
                                    ).format(date),
                                    status: complete
                                        ? (isToday
                                              ? strings.streakToday
                                              : strings.streakDone)
                                        : missed && _dates.isNotEmpty
                                        ? strings.streakMissed
                                        : isToday
                                        ? strings.streakToday
                                        : strings.streakLater,
                                    complete: complete,
                                    missed: missed && _dates.isNotEmpty,
                                    today: isToday,
                                  ),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 28),
                        ],
                      ),
                    ),
                  ),
                ),
                AppButton(
                  buttonText: strings.lessonDone,
                  onPressed: widget.onDone,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  int _countFrom(DateTime today) {
    var date = _dates.contains(_dateKey(today))
        ? today
        : today.subtract(const Duration(days: 1));
    var count = 0;
    while (_dates.contains(_dateKey(date))) {
      count++;
      date = date.subtract(const Duration(days: 1));
    }
    return count;
  }
}

String _dateKey(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

class _StreakDay extends StatelessWidget {
  const _StreakDay({
    required this.weekday,
    required this.dayNumber,
    required this.status,
    required this.complete,
    required this.missed,
    required this.today,
  });
  final String weekday;
  final String dayNumber;
  final String status;
  final bool complete;
  final bool missed;
  final bool today;

  @override
  Widget build(BuildContext context) {
    final mark = complete ? const Color(0xFF0E6D4D) : AppTheme.surfaceBase;
    const errorColor = Color(0xFFB8382F);
    final ring = missed
        ? errorColor
        : today
        ? const Color(0xFF0E6D4D)
        : AppTheme.borderSubtle;
    final semanticLabel = '$weekday $dayNumber, $status';
    return Semantics(
      label: semanticLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            weekday,
            maxLines: 1,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(fontSize: 11, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            dayNumber,
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: mark,
              shape: BoxShape.circle,
              border: Border.all(
                color: complete ? mark : ring,
                width: today ? 2 : 1,
              ),
            ),
            child: complete
                ? const Icon(Icons.check, size: 18, color: Colors.white)
                : missed
                ? const Icon(Icons.close, size: 18, color: errorColor)
                : null,
          ),
          const SizedBox(height: 4),
          Text(
            status,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 11,
              color: missed ? errorColor : AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

@Preview(name: 'Streak · English', group: 'Streak', size: Size(390, 844))
Widget streakEnglishPreview() => wrapAppPreview(
  StreakScreen(
    onDone: _dismiss,
    activityDatesOverride: _previewActivityDates(),
  ),
  locale: const Locale('en'),
);

@Preview(
  name: 'Streak · Deutsch compact',
  group: 'Streak',
  size: Size(320, 844),
)
Widget streakGermanPreview() => wrapAppPreview(
  StreakScreen(
    onDone: _dismiss,
    activityDatesOverride: _previewActivityDates(),
  ),
  locale: const Locale('de'),
);

Set<String> _previewActivityDates() => {_dateKey(DateTime.now())};

void _dismiss() {}

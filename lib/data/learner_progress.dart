import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../lesson/lesson_catalog.dart';

/// One snapshot per transaction. All writers, including separate route
/// instances, share the queue so a draft cannot overwrite a later award.
class LearnerProgress {
  LearnerProgress({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;
  static const _key = 'learner.progress.v2';
  static Future<void> _tail = Future.value();

  Future<T> _serial<T>(Future<T> Function() operation) {
    final next = _tail.then((_) => operation());
    _tail = next.then<void>((_) {}, onError: (Object _) {});
    return next;
  }

  Future<LearnerRecord> read() => _serial(_load);

  Future<T> update<T>(T Function(LearnerRecord) change) => _serial(() async {
    final record = await _load();
    final result = change(record);
    await _preferences.setString(_key, jsonEncode(record.toJson()));
    return result;
  });

  Future<LearnerRecord> _load() async {
    final raw = await _preferences.getString(_key);
    if (raw != null) return LearnerRecord(jsonDecode(raw));
    Future<List<String>> list(String key) async =>
        await _preferences.getStringList(key) ?? [];
    Future<Map<String, dynamic>> map(String key) async =>
        jsonDecode(await _preferences.getString(key) ?? '{}');
    final awards = await map('lesson.xpAwards');
    final completed = {
      ...await list('lesson.completedLessonIds'),
      ...await list('learner.completedLessonIds'),
      ...awards.keys,
    };
    final record = LearnerRecord({
      'completed': completed.toList(),
      'awards': awards,
      'vocabulary': {
        ...await list('learner.learnedVocabularyIds'),
        for (final id in completed)
          ...?LessonCatalog.find(id)?.vocabulary.map((word) => word.id),
      }.toList(),
      'dates': await list('learner.qualifyingActivityDates'),
      'sessions': await map('lesson.sessions'),
      'locale': await _preferences.getString('learner.locale') ?? 'en',
      'switched': completed.length >= 3,
    });
    final legacyTotal = await _preferences.getInt('lesson.xpTotal') ?? 0;
    if (legacyTotal > record.totalXp) {
      record.legacyXp = legacyTotal - record.totalXp;
    }
    await _preferences.setString(_key, jsonEncode(record.toJson()));
    return record;
  }
}

class LearnerRecord {
  LearnerRecord(Map<String, dynamic> json)
    : completed = Set<String>.from(json['completed']),
      awards = Map<String, int>.from(json['awards']),
      legacyXp = json['legacyXp'] ?? 0,
      vocabulary = Set<String>.from(json['vocabulary']),
      missedQuestionIds = Set<String>.from(
        json['missedQuestionIds'] ?? const [],
      ),
      dates = Set<String>.from(json['dates']),
      sessions = Map<String, dynamic>.from(json['sessions']),
      locale = json['locale'],
      switched = json['switched'],
      notice = json['notice'] ?? false,
      confirmationVariant = json['confirmationVariant'] == 1 ? 1 : 0,
      pendingDate = json['pendingDate'],
      celebration = json['celebration'],
      receipt = json['receipt'];

  final Set<String> missedQuestionIds;
  final Set<String> completed, vocabulary, dates;
  final Map<String, int> awards;
  final Map<String, dynamic> sessions;
  int legacyXp;
  String locale;
  bool switched, notice;
  int confirmationVariant;
  String? pendingDate, celebration;
  Map<String, dynamic>? receipt;

  int get totalXp => awards.values.fold(legacyXp, (sum, award) => sum + award);

  Map<String, dynamic> toJson() => {
    'completed': completed.toList(),
    'awards': awards,
    'legacyXp': legacyXp,
    'vocabulary': vocabulary.toList(),
    'missedQuestionIds': missedQuestionIds.toList(),
    'dates': dates.toList(),
    'sessions': sessions,
    'locale': locale,
    'switched': switched,
    'notice': notice,
    'confirmationVariant': confirmationVariant,
    'pendingDate': pendingDate,
    'celebration': celebration,
    'receipt': receipt,
  };
}

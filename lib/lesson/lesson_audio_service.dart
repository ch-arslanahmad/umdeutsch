import 'package:flutter_tts/flutter_tts.dart';

class LessonAudioService {
  LessonAudioService({FlutterTts? tts}) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;
  Future<void>? _initialization;
  bool _ready = false;
  bool _available = false;

  bool get ready => _ready;
  bool get available => _available;

  Future<bool> initialize() async {
    final pending = _initialization;
    if (pending != null) {
      await pending;
      return _available;
    }

    final initialization = _initialize();
    _initialization = initialization;
    await initialization;
    return _available;
  }

  Future<void> _initialize() async {
    _ready = false;
    _available = false;
    try {
      _available = await _tts.isLanguageAvailable('de-DE') == true;
      if (_available) {
        await _tts.setLanguage('de-DE');
      }
    } catch (_) {
      _available = false;
    } finally {
      _ready = true;
    }
  }

  Future<bool> speak(String utterance) async {
    if (!await initialize() || utterance.trim().isEmpty) {
      return false;
    }

    try {
      await _tts.setLanguage('de-DE');
      final result = await _tts.speak(utterance.trim());
      return result == 1 || result == true;
    } catch (_) {
      return false;
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}

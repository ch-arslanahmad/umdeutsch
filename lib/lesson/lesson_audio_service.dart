import 'package:flutter_tts/flutter_tts.dart';

class LessonAudioService {
  LessonAudioService({FlutterTts? tts}) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;
  Future<bool>? _initialization;
  int _generation = 0;
  Future<void>? _stopping;

  Future<bool> initialize() => _initialization ??= _initialize();

  Future<bool> _initialize() async {
    try {
      if (await _tts.isLanguageAvailable('de-DE') != true) return false;
      await _tts.setLanguage('de-DE');
      await _tts.awaitSpeakCompletion(true);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> speak(String utterance, {void Function()? onStart}) async {
    final stopping = stop();
    final token = ++_generation;
    if (utterance.trim().isEmpty || !await initialize()) return false;
    await stopping;
    await _stopping;
    if (token != _generation) return false;
    try {
      _tts.setStartHandler(() {
        if (token == _generation) onStart?.call();
      });
      final result = await _tts.speak(utterance.trim());
      return token == _generation && (result == 1 || result == true);
    } catch (_) {
      return false;
    }
  }

  Future<void> stop() {
    _generation++;
    return _stopping = _stop();
  }

  Future<void> _stop() async {
    if (_initialization == null) return;
    try {
      await _tts.stop();
    } catch (_) {
      // A missing voice or a detached platform channel has nothing to stop.
    }
  }
}

import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';

class Level3AudioService {
  final FlutterTts _tts = FlutterTts();
  Future<void>? _configuration;
  Completer<bool>? _speech;

  Future<void> _configure() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.42);
    await _tts.setPitch(1.05);
    await _tts.setVolume(1);
    await _tts.awaitSpeakCompletion(true);
  }

  Future<bool> speak(String text, {void Function()? onStart}) {
    _cancelSpeech();
    final speech = Completer<bool>();
    _speech = speech;
    unawaited(_speak(text, speech, onStart));
    return speech.future;
  }

  Future<void> _speak(
    String text,
    Completer<bool> speech,
    void Function()? onStart,
  ) async {
    try {
      final configuration = _configuration ??= _configure();
      try {
        await configuration;
      } catch (_) {
        if (identical(_configuration, configuration)) _configuration = null;
        rethrow;
      }
      if (speech.isCompleted) return;
      await _tts.stop();
      if (speech.isCompleted) return;

      var started = false;
      _tts.setStartHandler(() {
        if (speech.isCompleted) return;
        started = true;
        onStart?.call();
      });
      _tts.setCompletionHandler(() {
        if (started) _finish(speech, true);
      });
      _tts.setCancelHandler(() {
        if (started) _finish(speech, false);
      });
      _tts.setErrorHandler((_) => _finish(speech, false));
      final result = await _tts.speak(text);
      _finish(speech, result == 1 || (result == null && started));
    } catch (_) {
      _finish(speech, false);
    }
  }

  void _finish(Completer<bool> speech, bool success) {
    if (speech.isCompleted) return;
    _speech = null;
    _tts.setStartHandler(() {});
    _tts.setCompletionHandler(() {});
    _tts.setCancelHandler(() {});
    _tts.setErrorHandler((_) {});
    speech.complete(success);
  }

  void _cancelSpeech() {
    final speech = _speech;
    if (speech != null) {
      _finish(speech, false);
    }
  }

  Future<void> stop() async {
    _cancelSpeech();
    try {
      await _tts.stop();
    } catch (_) {}
  }
}

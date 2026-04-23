import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:shieldher/services/app_state_service.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:speech_to_text/speech_to_text.dart';

class MlService {
  MlService._();
  static final MlService instance = MlService._();

  Interpreter? _interpreter;
  List<String> _labels = <String>[];
  bool _yamnetReady = false;
  bool _attemptedLoad = false;
  int _consecutiveDistressDetections = 0;

  final SpeechToText _speechToText = SpeechToText();
  bool _sttReady = false;

  static const int _requiredSamples = 15600;
  static const List<String> _yamnetDistressKeywords = <String>[
    'scream',
    'yell',
    'crying',
    'sobbing',
    'shout',
  ];
  
  static const List<String> _nlpTriggerPhrases = <String>[
    'help me',
    'call police',
    'call the police',
    'save me',
    'stop it',
    'sos',
  ];

  Future<void> init() async {
    if (_attemptedLoad) return;
    _attemptedLoad = true;
    
    // 1. Init YAMNet Deep Learning Model
    try {
      _interpreter = await Interpreter.fromAsset('assets/models/yamnet.tflite');
      final labelsRaw = await rootBundle.loadString('assets/models/yamnet_labels.txt');
      _labels = labelsRaw.split('\n').where((e) => e.trim().isNotEmpty).toList();
      _yamnetReady = true;
      AppStateService.instance.addLog('YAMNet Deep Learning model loaded');
    } catch (e) {
      _yamnetReady = false;
      AppStateService.instance.addLog('YAMNet unavailable: $e');
    }

    // 2. Init NLP Speech-to-Text
    try {
      _sttReady = await _speechToText.initialize(
        onError: (e) => AppStateService.instance.addLog('NLP Error: ${e.errorMsg}'),
        onStatus: (s) => AppStateService.instance.addLog('NLP Status: $s'),
      );
      if (_sttReady) {
        AppStateService.instance.addLog('NLP Speech Engine initialized');
      }
    } catch (e) {
      _sttReady = false;
      AppStateService.instance.addLog('NLP unavailable: $e');
    }
  }

  bool inferDistressFromPcm(List<double> monoPcmSamples) {
    if (!_yamnetReady || _interpreter == null || monoPcmSamples.length < _requiredSamples) {
      return false;
    }
    try {
      final input = List<List<double>>.generate(
        1,
        (_) => monoPcmSamples.sublist(monoPcmSamples.length - _requiredSamples),
      );
      final output = List<List<double>>.filled(1, List<double>.filled(521, 0));
      _interpreter!.run(input, output);
      final scores = output.first;
      
      double highestScore = 0;
      String highestLabel = '';
      
      for (var i = 0; i < scores.length && i < _labels.length; i++) {
        final score = scores[i];
        if (score > highestScore) {
          highestScore = score;
          highestLabel = _labels[i].toLowerCase();
        }
      }
      
      AppStateService.instance.addLog('AI hears: $highestLabel (${(highestScore*100).toStringAsFixed(1)}%)');

      if (highestScore >= 0.25 && _yamnetDistressKeywords.any(highestLabel.contains)) {
        _consecutiveDistressDetections++;
        if (_consecutiveDistressDetections >= 2) {
          _consecutiveDistressDetections = 0;
          return true;
        }
      } else {
        _consecutiveDistressDetections = 0;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  bool isTriggerPhrase(String text) {
    final lowerText = text.toLowerCase();
    for (final phrase in _nlpTriggerPhrases) {
      if (lowerText.contains(phrase)) return true;
    }
    return false;
  }

  SpeechToText get speechToText => _speechToText;
  bool get isModelReady => _yamnetReady || _sttReady;

  List<double> pcm16BytesToFloat(Uint8List bytes) {
    final output = <double>[];
    for (var i = 0; i + 1 < bytes.length; i += 2) {
      final sample = bytes[i] | (bytes[i + 1] << 8);
      final signed = sample > 32767 ? sample - 65536 : sample;
      output.add(signed / 32768.0);
    }
    return output;
  }
}

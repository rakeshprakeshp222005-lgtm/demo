import 'dart:async';
import 'dart:math';

import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:record/record.dart';
import 'package:shieldher/services/app_state_service.dart';
import 'package:shieldher/services/ml_service.dart';
import 'package:shieldher/services/sos_service.dart';

@pragma('vm:entry-point')
class AudioService {
  AudioService._();
  @pragma('vm:entry-point')
  static final AudioService instance = AudioService._();

  final _audioRecorder = AudioRecorder();
  final _dbController = StreamController<double>.broadcast();
  final _statusController = StreamController<String>.broadcast();
  
  StreamSubscription<List<int>>? _audioSub;
  Timer? _mlTimer;
  final List<double> _pcmRingBuffer = <double>[];

  bool _isMonitoring = false;
  bool _isNlpMode = true; // true: Speech, false: YAMNet

  Stream<double> get dbStream => _dbController.stream;
  Stream<String> get statusStream => _statusController.stream;

  Future<void> configureBackgroundService() async {
    // Stable hackathon mode: keep setup minimal and use foreground monitor fallback.
  }

  Future<void> startMonitoring() async {
    if (_isMonitoring) return;
    _isMonitoring = true;
    _statusController.add('Starting Smart AI Engine...');
    AppStateService.instance.monitoringActive.value = true;
    AppStateService.instance.monitoringStatus.value = 'AI Smart Dual-Mode Active';
    AppStateService.instance.addLog('Initializing deep learning & NLP...');
    
    await MlService.instance.init();
    AppStateService.instance.setAiStatus('Dual AI Active (NLP + YAMNet)');
    
    _smartAlternateLoop();
  }

  Future<void> stopMonitoring() async {
    _isMonitoring = false;
    await _stopYamnet();
    await _stopNlp();
    FlutterBackgroundService().invoke('stopService');
    
    _statusController.add('Stopped');
    AppStateService.instance.monitoringActive.value = false;
    AppStateService.instance.monitoringStatus.value = 'AI Monitoring Inactive';
    AppStateService.instance.setAiStatus('AI stopped');
    AppStateService.instance.addLog('Smart listening stopped');
  }

  Future<void> _smartAlternateLoop() async {
    while (_isMonitoring) {
      if (_isNlpMode) {
        AppStateService.instance.monitoringStatus.value = '[Mode: NLP Speech Recognition] Listening for trigger words...';
        await _startNlp();
        // Run NLP for 10 seconds
        await Future.delayed(const Duration(seconds: 10));
        await _stopNlp();
      } else {
        AppStateService.instance.monitoringStatus.value = '[Mode: Deep Learning] Analyzing raw audio for screams...';
        await _startYamnet();
        // Run YAMNet for 10 seconds
        await Future.delayed(const Duration(seconds: 10));
        await _stopYamnet();
      }
      
      // Toggle mode for next iteration
      _isNlpMode = !_isNlpMode;
      // Brief pause to allow OS microphone resources to release
      await Future.delayed(const Duration(milliseconds: 500));
    }
  }

  // --- NLP MODE (Speech to Text) ---
  Future<void> _startNlp() async {
    final stt = MlService.instance.speechToText;
    if (!stt.isAvailable) {
      AppStateService.instance.addLog('NLP unavailable, skipping...');
      return;
    }
    
    await stt.listen(
      onResult: (result) {
        final words = result.recognizedWords;
        AppStateService.instance.addLog('NLP Transcription: "$words"');
        
        if (MlService.instance.isTriggerPhrase(words)) {
          AppStateService.instance.setAiStatus('NLP Trigger Word Detected!');
          AppStateService.instance.addLog('SOS Triggered via Voice Command!');
          SosService.instance.triggerSos(reason: 'nlp_trigger_phrase');
        }
      },
      listenFor: const Duration(seconds: 10),
      cancelOnError: true,
      partialResults: true,
      onSoundLevelChange: (level) {
        // Feed the db level back to UI so they see activity
        AppStateService.instance.lastAmplitudeDb.value = level;
      }
    );
  }

  Future<void> _stopNlp() async {
    if (MlService.instance.speechToText.isListening) {
      await MlService.instance.speechToText.stop();
    }
  }

  // --- YAMNET MODE (Deep Learning) ---
  Future<void> _startYamnet() async {
    if (!await _audioRecorder.hasPermission()) {
      AppStateService.instance.addLog('Mic permission denied for Deep Learning');
      return;
    }
    
    final stream = await _audioRecorder.startStream(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: 16000,
        numChannels: 1,
      ),
    );

    _pcmRingBuffer.clear();
    _audioSub = stream.listen((chunk) async {
      final samples = MlService.instance.pcm16BytesToFloat(chunk);
      _pcmRingBuffer.addAll(samples);
      if (_pcmRingBuffer.length > 32000) {
        _pcmRingBuffer.removeRange(0, _pcmRingBuffer.length - 32000);
      }

      final rms = _calculateRms(samples);
      final db = 20 * log(max(rms, 1e-9)) / ln10;
      AppStateService.instance.lastAmplitudeDb.value = db;
    });

    _mlTimer = Timer.periodic(const Duration(seconds: 2), (_) async {
      if (_pcmRingBuffer.length < 15600) return;
      final distressDetected = MlService.instance.inferDistressFromPcm(_pcmRingBuffer);
      if (distressDetected) {
        AppStateService.instance.setAiStatus('Deep Learning Threat Detected!');
        AppStateService.instance.addLog('SOS Triggered via Scream Detection!');
        await SosService.instance.triggerSos(reason: 'ai_distress_audio');
      }
    });
  }

  Future<void> _stopYamnet() async {
    await _audioRecorder.stop();
    await _audioSub?.cancel();
    _audioSub = null;
    _mlTimer?.cancel();
    _mlTimer = null;
  }

  double _calculateRms(List<double> samples) {
    if (samples.isEmpty) return 0;
    var sum = 0.0;
    for (final s in samples) {
      sum += s * s;
    }
    return sqrt(sum / samples.length);
  }
}

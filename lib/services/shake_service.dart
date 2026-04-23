import 'dart:async';
import 'dart:math';

import 'package:sensors_plus/sensors_plus.dart';
import 'package:shieldher/services/app_state_service.dart';
import 'package:shieldher/services/sos_service.dart';

class ShakeService {
  ShakeService._();
  static final ShakeService instance = ShakeService._();

  StreamSubscription<AccelerometerEvent>? _sub;
  final List<DateTime> _strongHits = <DateTime>[];

  Future<void> start() async {
    _sub?.cancel();
    _sub = accelerometerEventStream().listen((event) async {
      final magnitude = sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
      final now = DateTime.now();
      if (magnitude > 25) {
        _strongHits.add(now);
      }
      _strongHits.removeWhere((t) => now.difference(t).inSeconds > 3);
      // Intentional pattern: 4+ strong shakes in 3s.
      if (_strongHits.length >= 4) {
        _strongHits.clear();
        AppStateService.instance.addLog('Intentional shake pattern detected');
        await SosService.instance.triggerSos(reason: 'shake_pattern');
      }
    });
  }

  Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
  }
}

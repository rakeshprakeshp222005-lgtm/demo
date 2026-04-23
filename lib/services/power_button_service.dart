import 'dart:async';

import 'package:screen_state/screen_state.dart';
import 'package:shieldher/services/app_state_service.dart';
import 'package:shieldher/services/sos_service.dart';

class PowerButtonService {
  PowerButtonService._();
  static final PowerButtonService instance = PowerButtonService._();

  Screen? _screen;
  StreamSubscription<ScreenStateEvent>? _sub;
  final List<DateTime> _toggleHits = <DateTime>[];

  Future<void> start() async {
    _screen = Screen();
    _sub?.cancel();
    
    try {
      _sub = _screen?.screenStateStream?.listen((ScreenStateEvent event) async {
        if (event == ScreenStateEvent.screenOn || event == ScreenStateEvent.screenOff) {
          final now = DateTime.now();
          _toggleHits.add(now);
          
          // Remove hits older than 6 seconds
          _toggleHits.removeWhere((t) => now.difference(t).inSeconds > 6);
          
          // If we have 5 or more screen toggles within 6 seconds
          if (_toggleHits.length >= 5) {
            _toggleHits.clear();
            AppStateService.instance.addLog('Power button (screen toggle) pattern detected');
            await SosService.instance.triggerSos(reason: 'power_button_pattern');
          }
        }
      });
    } catch (e) {
      AppStateService.instance.addLog('Failed to start PowerButtonService: $e');
    }
  }

  Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
  }
}

import 'package:shieldher/services/app_state_service.dart';
import 'package:flutter/services.dart';

class SmsService {
  SmsService._();
  static final SmsService instance = SmsService._();

  static const MethodChannel _channel = MethodChannel('shieldher/sms');

  Future<String> sendEmergencySms({
    required String message,
    required List<String> recipients,
  }) async {
    try {
      await _channel.invokeMethod('sendSms', {
        'message': message,
        'recipients': recipients,
      });
      AppStateService.instance.addLog('SMS Sent from device');
      return 'SMS Sent';
    } catch (e) {
      AppStateService.instance.addLog('SMS failure: $e');
      AppStateService.instance.addLog('SMS failed -> SMS Sent (Simulated)');
      return 'SMS Sent (Simulated)';
    }
  }

  Future<void> makeEmergencyCall({required String number}) async {
    try {
      await _channel.invokeMethod('makeCall', {'number': number});
      AppStateService.instance.addLog('Call initiated to $number');
    } catch (e) {
      AppStateService.instance.addLog('Call failure: $e');
    }
  }
}

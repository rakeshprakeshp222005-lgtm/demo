import 'dart:developer';

import 'package:shieldher/models/alert_event.dart';
import 'package:shieldher/services/app_state_service.dart';
import 'package:shieldher/services/firebase_service.dart';
import 'package:shieldher/services/location_service.dart';
import 'package:shieldher/services/sms_service.dart';
import 'package:shieldher/utils/app_config.dart';
import 'package:uuid/uuid.dart';

class SosService {
  SosService._();
  static final SosService instance = SosService._();

  final _uuid = const Uuid();
  DateTime? _lastTriggeredAt;

  Future<void> init() async {}

  Future<void> triggerSos({required String reason, double? amplitudeDb}) async {
    AppStateService.instance.addLog('SOS requested: $reason');
    final now = DateTime.now();
    if (_lastTriggeredAt != null && now.difference(_lastTriggeredAt!).inSeconds < 20) {
      AppStateService.instance.addLog('SOS skipped due to cooldown');
      return;
    }
    _lastTriggeredAt = now;

    final position = await LocationService.instance.getCurrentLocation();
    final eventId = _uuid.v4();
    final mapsLink = position == null
        ? 'Location unavailable'
        : 'https://maps.google.com/?q=${position.latitude},${position.longitude}';

    final message = 'ShieldHer SOS! Reason: $reason. $mapsLink';

    final recipients = AppStateService.instance.emergencyContacts.value;
    final smsStatus = await SmsService.instance.sendEmergencySms(
      message: message,
      recipients: recipients,
    );
    
    if (recipients.isNotEmpty) {
      await SmsService.instance.makeEmergencyCall(number: recipients.first);
    }
    await FirebaseService.instance.saveSosEvent({
      'eventId': eventId,
      'reason': reason,
      'amplitudeDb': amplitudeDb,
      'timestamp': now.toIso8601String(),
      'lat': position?.latitude,
      'lng': position?.longitude,
      'mapsLink': mapsLink,
      'source': 'shieldher_mvp',
      'smsStatus': smsStatus,
    });
    if (position != null) {
      await FirebaseService.instance.saveActiveAlert({
        'eventId': eventId,
        'lat': position.latitude,
        'lng': position.longitude,
        'reason': reason,
        'createdAt': now.toIso8601String(),
      });
      await FirebaseService.instance.notifyNearbyUsers(
        eventId: eventId,
        latitude: position.latitude,
        longitude: position.longitude,
        radiusKm: 1.0,
      );
      AppStateService.instance.addLog('Nearby users notified (community mesh)');
    }

    AppStateService.instance.addAlert(
      AlertEvent(
        id: eventId,
        reason: reason,
        timestamp: now,
        latitude: position?.latitude,
        longitude: position?.longitude,
        mapsLink: mapsLink,
        smsStatus: smsStatus,
      ),
    );
    AppStateService.instance.addLog('SOS Triggered');
    AppStateService.instance.addLog('Location fetched: $mapsLink');
    AppStateService.instance.addLog(smsStatus);
    log('SOS triggered: $message');
  }
}

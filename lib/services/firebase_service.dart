import 'dart:developer';
import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  FirebaseDatabase get _db => FirebaseDatabase.instance;

  Future<void> init() async {
    try {
      if (FirebaseAuth.instance.currentUser == null) {
        await FirebaseAuth.instance.signInAnonymously();
      }
      await FirebaseMessaging.instance.requestPermission();
    } catch (e) {
      log('Firebase init fallback: $e');
    }
  }

  Future<void> saveSosEvent(Map<String, dynamic> payload) async {
    try {
      await _db.ref('alerts').push().set(payload);
    } catch (e) {
      log('Firebase save fallback: $e');
    }
  }

  Future<void> saveActiveAlert(Map<String, dynamic> payload) async {
    try {
      await _db.ref('active_alerts/${payload['eventId']}').set(payload);
    } catch (e) {
      log('Firebase active alert fallback: $e');
    }
  }

  Future<void> notifyNearbyUsers({
    required String eventId,
    required double latitude,
    required double longitude,
    required double radiusKm,
  }) async {
    try {
      final snap = await _db.ref('users').get();
      if (!snap.exists) return;
      final users = Map<String, dynamic>.from(snap.value as Map);
      for (final entry in users.entries) {
        final user = Map<String, dynamic>.from(entry.value as Map);
        final lat = (user['lat'] as num?)?.toDouble();
        final lng = (user['lng'] as num?)?.toDouble();
        if (lat == null || lng == null) continue;
        final d = _distanceKm(latitude, longitude, lat, lng);
        if (d <= radiusKm) {
          await _db.ref('user_notifications/${entry.key}/$eventId').set({
            'eventId': eventId,
            'type': 'nearby_alert',
            'lat': latitude,
            'lng': longitude,
            'createdAt': DateTime.now().toIso8601String(),
          });
        }
      }
    } catch (e) {
      log('Nearby notify fallback: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchActiveAlerts() async {
    try {
      final snap = await _db.ref('active_alerts').get();
      if (!snap.exists) return <Map<String, dynamic>>[];
      final data = Map<String, dynamic>.from(snap.value as Map);
      return data.entries
          .map((e) => <String, dynamic>{'id': e.key, ...Map<String, dynamic>.from(e.value as Map)})
          .toList();
    } catch (_) {
      return <Map<String, dynamic>>[];
    }
  }

  double _distanceKm(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371.0;
    final dLat = _degToRad(lat2 - lat1);
    final dLon = _degToRad(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degToRad(lat1)) * math.cos(_degToRad(lat2)) * math.sin(dLon / 2) * math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return r * c;
  }

  double _degToRad(double deg) => deg * (math.pi / 180.0);
}

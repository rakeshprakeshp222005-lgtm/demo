import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:math' as math;

import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:shieldher/services/app_state_service.dart';
import 'package:shieldher/services/sos_service.dart';
import 'package:shieldher/utils/app_config.dart';

class RouteService {
  RouteService._();
  static final RouteService instance = RouteService._();

  static const double deviationThresholdMeters = 100;

  final _statusController = StreamController<String>.broadcast();
  Stream<String> get statusStream => _statusController.stream;
  List<PointLatLng> get routePoints => _routePoints;

  List<PointLatLng> _routePoints = [];
  StreamSubscription<Position>? _positionSub;
  bool _hasTriggeredForCurrentRoute = false;
  int _persistentDeviationHits = 0;
  int _wrongTurnHits = 0;
  bool _cabMode = false;

  Future<void> startRouteMonitoring({
    required double sourceLat,
    required double sourceLng,
    required double destinationLat,
    required double destinationLng,
    bool cabMode = false,
  }) async {
    _hasTriggeredForCurrentRoute = false;
    _persistentDeviationHits = 0;
    _wrongTurnHits = 0;
    _cabMode = cabMode;
    _statusController.add('Preparing route...');
    AppStateService.instance.routeStatus.value = 'Preparing route...';
    _routePoints = await _fetchRoutePoints(
      sourceLat: sourceLat,
      sourceLng: sourceLng,
      destinationLat: destinationLat,
      destinationLng: destinationLng,
    );

    if (_routePoints.isEmpty) {
      _statusController.add('Route unavailable');
      AppStateService.instance.routeStatus.value = 'Route unavailable';
      return;
    }

    await _positionSub?.cancel();
    _positionSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 10),
    ).listen((position) async {
      final deviation = _distanceToNearestRoutePointMeters(position.latitude, position.longitude);
      _statusController.add('Route active. Deviation: ${deviation.toStringAsFixed(1)}m');
      AppStateService.instance.routeStatus.value = 'Deviation: ${deviation.toStringAsFixed(1)}m';

      if (deviation > deviationThresholdMeters) {
        _persistentDeviationHits++;
      } else {
        _persistentDeviationHits = 0;
      }
      if (deviation > 150) {
        _wrongTurnHits++;
      }
      final persistenceThreshold = _cabMode ? 3 : 4;
      final wrongTurnThreshold = _cabMode ? 2 : 3;
      final shouldAlert = _persistentDeviationHits >= persistenceThreshold || _wrongTurnHits >= wrongTurnThreshold;

      if (shouldAlert && !_hasTriggeredForCurrentRoute) {
        _hasTriggeredForCurrentRoute = true;
        _statusController.add('Persistent route mismatch -> SOS');
        await SosService.instance.triggerSos(
          reason: 'route_mismatch_dev_${deviation.toStringAsFixed(0)}m_turns_$_wrongTurnHits',
        );
      }
    });
  }

  Future<void> stopRouteMonitoring() async {
    await _positionSub?.cancel();
    _positionSub = null;
    _statusController.add('Route monitoring stopped');
    AppStateService.instance.routeStatus.value = 'Route monitoring stopped';
  }

  Future<List<PointLatLng>> _fetchRoutePoints({
    required double sourceLat,
    required double sourceLng,
    required double destinationLat,
    required double destinationLng,
  }) async {
    // Using OSRM for free real-world road routing without requiring an API key.
    // Note: OSRM expects coordinates in (longitude, latitude) order.
    final url = Uri.parse(
      'http://router.project-osrm.org/route/v1/driving/$sourceLng,$sourceLat;$destinationLng,$destinationLat?overview=full&geometries=polyline'
    );

    try {
      final response = await http.get(url);
      final map = jsonDecode(response.body) as Map<String, dynamic>;
      final routes = (map['routes'] as List<dynamic>? ?? []);
      if (routes.isEmpty) {
        return _mockRoute(sourceLat, sourceLng, destinationLat, destinationLng);
      }

      final geometry = routes.first['geometry'];
      final encoded = geometry is String ? geometry : '';
      if (encoded.isEmpty) {
        return _mockRoute(sourceLat, sourceLng, destinationLat, destinationLng);
      }

      final decoded = PolylinePoints().decodePolyline(encoded);
      if (decoded.isEmpty) {
        return _mockRoute(sourceLat, sourceLng, destinationLat, destinationLng);
      }
      return decoded;
    } catch (e) {
      log('Directions API fallback: $e');
      return _mockRoute(sourceLat, sourceLng, destinationLat, destinationLng);
    }
  }

  List<PointLatLng> _mockRoute(double sourceLat, double sourceLng, double destinationLat, double destinationLng) {
    const steps = 20;
    return List<PointLatLng>.generate(steps + 1, (i) {
      final t = i / steps;
      final lat = sourceLat + (destinationLat - sourceLat) * t;
      final lng = sourceLng + (destinationLng - sourceLng) * t;
      return PointLatLng(lat, lng);
    });
  }

  double _distanceToNearestRoutePointMeters(double lat, double lng) {
    var best = double.infinity;
    for (final point in _routePoints) {
      final d = Geolocator.distanceBetween(lat, lng, point.latitude, point.longitude);
      if (d < best) best = d;
    }
    return math.min(best, 999999);
  }
}

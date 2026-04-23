import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shieldher/services/app_state_service.dart';
import 'package:shieldher/services/firebase_service.dart';
import 'package:shieldher/services/route_service.dart';

class BangaloreLocation {
  final String name;
  final double lat;
  final double lng;
  const BangaloreLocation(this.name, this.lat, this.lng);
}

const List<BangaloreLocation> bangaloreLocations = [
  BangaloreLocation('Majestic', 12.9766, 77.5713),
  BangaloreLocation('MG Road', 12.9719, 77.6066),
  BangaloreLocation('Koramangala', 12.9279, 77.6271),
  BangaloreLocation('Indiranagar', 12.9784, 77.6408),
  BangaloreLocation('Whitefield', 12.9698, 77.7499),
  BangaloreLocation('Electronic City', 12.8452, 77.6602),
  BangaloreLocation('HSR Layout', 12.9121, 77.6446),
  BangaloreLocation('Jayanagar', 12.9299, 77.5826),
  BangaloreLocation('Marathahalli', 12.9569, 77.7011),
  BangaloreLocation('Malleshwaram', 13.0031, 77.5701),
];

class MapRouteScreen extends StatefulWidget {
  const MapRouteScreen({super.key});

  static const String routeName = '/map';

  @override
  State<MapRouteScreen> createState() => _MapRouteScreenState();
}

class _MapRouteScreenState extends State<MapRouteScreen> {
  BangaloreLocation? _selectedSource = bangaloreLocations[0];
  BangaloreLocation? _selectedDestination = bangaloreLocations[2];

  bool _monitoring = false;
  bool _cabMode = true;
  Set<Polyline> _polylines = <Polyline>{};
  Set<Marker> _markers = <Marker>{};
  late final StreamSubscription _routeSub;

  @override
  void initState() {
    super.initState();
    _routeSub = RouteService.instance.statusStream.listen((_) => _refreshPolyline());
    _loadCommunityAlerts();
  }

  @override
  void dispose() {
    _routeSub.cancel();
    super.dispose();
  }

  Future<void> _refreshPolyline() async {
    final points = RouteService.instance.routePoints;
    if (points.isEmpty || !mounted) return;
    final polylinePoints = points.map((p) => LatLng(p.latitude, p.longitude)).toList();
    setState(() {
      _polylines = {
        Polyline(
          polylineId: const PolylineId('main'),
          points: polylinePoints,
          color: const Color(0xFF6C4AB6),
          width: 5,
        ),
      };
    });
  }

  Future<void> _loadCommunityAlerts() async {
    final alerts = await FirebaseService.instance.fetchActiveAlerts();
    if (!mounted) return;
    setState(() {
      _markers = alerts
          .where((a) => a['lat'] != null && a['lng'] != null)
          .map(
            (a) => Marker(
              markerId: MarkerId('alert_${a['id']}'),
              position: LatLng((a['lat'] as num).toDouble(), (a['lng'] as num).toDouble()),
              icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
              infoWindow: const InfoWindow(title: 'Nearby alert'),
            ),
          )
          .toSet();
    });
  }

  Future<void> _toggleRouteMonitoring() async {
    if (_monitoring) {
      await RouteService.instance.stopRouteMonitoring();
      setState(() => _monitoring = false);
      return;
    }

    if (_selectedSource == null || _selectedDestination == null) return;

    await RouteService.instance.startRouteMonitoring(
      sourceLat: _selectedSource!.lat,
      sourceLng: _selectedSource!.lng,
      destinationLat: _selectedDestination!.lat,
      destinationLng: _selectedDestination!.lng,
      cabMode: _cabMode,
    );
    await _refreshPolyline();
    setState(() => _monitoring = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7), // Apple light gray
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white.withOpacity(0.8),
        iconTheme: const IconThemeData(color: Colors.black87),
        title: const Text('Live Navigation', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
      ),
      body: Stack(
        children: [
          // The Map
          GoogleMap(
            initialCameraPosition: const CameraPosition(target: LatLng(12.9716, 77.5946), zoom: 12),
            polylines: _polylines,
            markers: _markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            padding: const EdgeInsets.only(top: 100, bottom: 250),
          ),
          
          // Floating Controls Card at Bottom
          Positioned(
            left: 16,
            right: 16,
            bottom: 30,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.my_location_rounded, color: Colors.blueAccent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<BangaloreLocation>(
                            isExpanded: true,
                            value: _selectedSource,
                            icon: const Icon(Icons.expand_more_rounded),
                            items: bangaloreLocations.map((loc) {
                              return DropdownMenuItem(value: loc, child: Text(loc.name, style: const TextStyle(fontWeight: FontWeight.w500)));
                            }).toList(),
                            onChanged: (val) => setState(() => _selectedSource = val),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded, color: Colors.redAccent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<BangaloreLocation>(
                            isExpanded: true,
                            value: _selectedDestination,
                            icon: const Icon(Icons.expand_more_rounded),
                            items: bangaloreLocations.map((loc) {
                              return DropdownMenuItem(value: loc, child: Text(loc.name, style: const TextStyle(fontWeight: FontWeight.w500)));
                            }).toList(),
                            onChanged: (val) => setState(() => _selectedDestination = val),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Cab Mode Protection', style: TextStyle(fontWeight: FontWeight.w600)),
                      Switch.adaptive(
                        value: _cabMode,
                        activeColor: const Color(0xFF6C4AB6),
                        onChanged: (v) => setState(() => _cabMode = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _toggleRouteMonitoring,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _monitoring ? Colors.redAccent : const Color(0xFF6C4AB6),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      child: Text(
                        _monitoring ? 'Stop Monitoring' : 'Start Secure Navigation',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ValueListenableBuilder<String>(
                    valueListenable: AppStateService.instance.routeStatus,
                    builder: (_, status, __) => Text(
                      status,
                      style: const TextStyle(color: Colors.black54, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

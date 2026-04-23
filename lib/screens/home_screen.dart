import 'package:flutter/material.dart';
import 'package:flutter_callkit_incoming/entities/android_params.dart';
import 'package:flutter_callkit_incoming/entities/call_kit_params.dart';
import 'package:flutter_callkit_incoming/entities/ios_params.dart';
import 'package:flutter_callkit_incoming/entities/notification_params.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:uuid/uuid.dart';
import 'package:shieldher/screens/history_screen.dart';
import 'package:shieldher/screens/live_monitor_screen.dart';
import 'package:shieldher/screens/map_route_screen.dart';
import 'package:shieldher/screens/settings_screen.dart';
import 'package:shieldher/services/app_state_service.dart';
import 'package:shieldher/services/audio_service.dart';
import 'package:shieldher/services/sos_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const String routeName = '/home';

  Future<void> _triggerFakeCall() async {
    const uuid = Uuid();
    final params = CallKitParams(
      id: uuid.v4(),
      nameCaller: 'Mom',
      appName: 'ShieldHer',
      handle: '+91 98765 43210',
      type: 0,
      duration: 30000,
      textAccept: 'Accept',
      textDecline: 'Decline',
      missedCallNotification: NotificationParams(
        showNotification: true,
        isShowCallback: true,
        subtitle: 'Missed call',
        callbackText: 'Call back',
      ),
      extra: <String, dynamic>{'userId': '1a2b3c4d'},
      headers: <String, dynamic>{'apiKey': '1a2b3c4d'},
      android: AndroidParams(
        isCustomNotification: true,
        isShowLogo: false,
        ringtonePath: 'system_ringtone_default',
        backgroundColor: '#0955fa',
        actionColor: '#4CAF50',
      ),
      ios: IOSParams(
        iconName: 'CallKitLogo',
        handleType: 'generic',
        supportsVideo: true,
        maximumCallGroups: 2,
        maximumCallsPerCallGroup: 1,
        audioSessionMode: 'default',
        audioSessionActive: true,
        audioSessionPreferredSampleRate: 44100.0,
        audioSessionPreferredIOBufferDuration: 0.005,
        supportsDTMF: true,
        supportsHolding: true,
        supportsGrouping: false,
        supportsUngrouping: false,
        ringtonePath: 'system_ringtone_default',
      ),
    );
    await FlutterCallkitIncoming.showCallkitIncoming(params);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateService.instance;
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7), // Apple light gray
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text('ShieldHer', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 28)),
        actions: [
          ValueListenableBuilder<bool>(
            valueListenable: state.monitoringActive,
            builder: (_, active, __) => Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: active ? Colors.green.withOpacity(0.15) : Colors.red.withOpacity(0.15),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8, height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: active ? Colors.green : Colors.red,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        active ? 'Protected' : 'Unprotected',
                        style: TextStyle(
                          color: active ? Colors.green.shade700 : Colors.red.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              
              // Massive SOS Button
              GestureDetector(
                onTap: () => SosService.instance.triggerSos(reason: 'manual_demo'),
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF4B4B), Color(0xFFFF2A2A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.warning_rounded, color: Colors.white, size: 64),
                        SizedBox(height: 8),
                        Text(
                          'SOS',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                        ),
                        Text(
                          'Tap to trigger emergency alert',
                          style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // Action Grid
              Row(
                children: [
                  Expanded(
                    child: _ActionCard(
                      icon: Icons.call_rounded,
                      iconColor: Colors.blueAccent,
                      title: 'Fake Call',
                      subtitle: 'Simulate call',
                      onTap: _triggerFakeCall,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ValueListenableBuilder<bool>(
                      valueListenable: state.monitoringActive,
                      builder: (_, active, __) => _ActionCard(
                        icon: active ? Icons.stop_circle_rounded : Icons.play_circle_fill_rounded,
                        iconColor: active ? Colors.redAccent : Colors.green,
                        title: active ? 'Stop AI' : 'Start AI',
                        subtitle: 'Audio protection',
                        onTap: active 
                            ? () => AudioService.instance.stopMonitoring() 
                            : () => AudioService.instance.startMonitoring(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              // Status Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Safety Status', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('AI Analysis', style: TextStyle(color: Colors.black54)),
                        ValueListenableBuilder<String>(
                          valueListenable: state.aiStatus,
                          builder: (_, value, __) => Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Safety Score', style: TextStyle(color: Colors.black54)),
                        ValueListenableBuilder<int>(
                          valueListenable: state.safetyScore,
                          builder: (_, score, __) => Text(
                            '$score/100',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: score > 70 ? Colors.green : (score > 40 ? Colors.orange : Colors.red),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              const Spacer(),
              
              // Clean Bottom Nav Replacement
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _NavIcon(icon: Icons.online_prediction_rounded, onTap: () => Navigator.pushNamed(context, LiveMonitorScreen.routeName)),
                    _NavIcon(icon: Icons.map_rounded, onTap: () => Navigator.pushNamed(context, MapRouteScreen.routeName)),
                    _NavIcon(icon: Icons.history_rounded, onTap: () => Navigator.pushNamed(context, HistoryScreen.routeName)),
                    _NavIcon(icon: Icons.settings_rounded, onTap: () => Navigator.pushNamed(context, SettingsScreen.routeName)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 32),
            ),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: Colors.black54, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  const _NavIcon({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon, color: Colors.black87, size: 28),
      onPressed: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.black12,
    );
  }
}

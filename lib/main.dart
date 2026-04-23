import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shieldher/screens/fake_call_screen.dart';
import 'package:shieldher/screens/history_screen.dart';
import 'package:shieldher/screens/home_screen.dart';
import 'package:shieldher/screens/live_monitor_screen.dart';
import 'package:shieldher/screens/map_route_screen.dart';
import 'package:shieldher/screens/settings_screen.dart';
import 'package:shieldher/screens/splash_screen.dart';
import 'package:shieldher/services/audio_service.dart';
import 'package:shieldher/services/firebase_service.dart';
import 'package:shieldher/services/location_service.dart';
import 'package:shieldher/services/app_state_service.dart';
import 'package:shieldher/services/power_button_service.dart';
import 'package:shieldher/services/shake_service.dart';
import 'package:shieldher/services/sos_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase init is optional for first run; app still works in fallback mode.
  try {
    await Firebase.initializeApp();
  } catch (_) {}

  await _requestCriticalPermissions();
  await FirebaseService.instance.init();
  await LocationService.instance.init();
  await AppStateService.instance.init();
  await SosService.instance.init();
  await AudioService.instance.configureBackgroundService();
  await ShakeService.instance.start();
  await PowerButtonService.instance.start();

  runApp(const ShieldHerApp());
}

Future<void> _requestCriticalPermissions() async {
  await [
    Permission.microphone,
    Permission.location,
    Permission.notification,
    Permission.phone,
    Permission.sms,
  ].request();
}

class ShieldHerApp extends StatelessWidget {
  const ShieldHerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ShieldHer',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF6C4AB6),
          secondary: Color(0xFFFFD166),
          surface: Colors.white,
          error: Color(0xFFFF4D4D),
        ),
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      initialRoute: SplashScreen.routeName,
      routes: {
        SplashScreen.routeName: (_) => const SplashScreen(),
        HomeScreen.routeName: (_) => const HomeScreen(),
        LiveMonitorScreen.routeName: (_) => const LiveMonitorScreen(),
        MapRouteScreen.routeName: (_) => const MapRouteScreen(),
        HistoryScreen.routeName: (_) => const HistoryScreen(),
        SettingsScreen.routeName: (_) => const SettingsScreen(),
        FakeCallScreen.routeName: (_) => const FakeCallScreen(),
      },
    );
  }
}

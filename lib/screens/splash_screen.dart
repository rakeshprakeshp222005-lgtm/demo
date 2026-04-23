import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shieldher/screens/home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const String routeName = '/';

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, HomeScreen.routeName);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xFF6C4AB6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.shield, color: Colors.white, size: 56),
            ),
            const SizedBox(height: 20),
            const Text(
              'ShieldHer',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: Color(0xFF6C4AB6)),
            ),
            const SizedBox(height: 8),
            const Text('Smart protection, always on'),
          ],
        ),
      ),
    );
  }
}

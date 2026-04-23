import 'package:flutter/material.dart';
import 'package:shieldher/services/app_state_service.dart';

class FakeCallScreen extends StatelessWidget {
  const FakeCallScreen({super.key});

  static const String routeName = '/fake-call';

  @override
  Widget build(BuildContext context) {
    final state = AppStateService.instance;
    return Scaffold(
      body: ValueListenableBuilder<String>(
        valueListenable: state.fakeCallTheme,
        builder: (_, theme, __) {
          final isAndroidStyle = theme == 'android';
          return Container(
            color: isAndroidStyle ? Colors.black : const Color(0xFF1E1E2E),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Text('Style'),
                        const SizedBox(width: 8),
                        DropdownButton<String>(
                          value: theme,
                          items: const [
                            DropdownMenuItem(value: 'android', child: Text('Android')),
                            DropdownMenuItem(value: 'ios', child: Text('iOS')),
                          ],
                          onChanged: (v) => state.fakeCallTheme.value = v ?? 'android',
                        ),
                      ],
                    ),
                    const Spacer(),
                    CircleAvatar(
                      radius: isAndroidStyle ? 48 : 58,
                      backgroundColor: const Color(0xFF6C4AB6),
                      child: const Icon(Icons.person, color: Colors.white, size: 48),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Mom Calling...',
                      style: TextStyle(color: Colors.white, fontSize: isAndroidStyle ? 28 : 32),
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _CallButton(color: Colors.red, icon: Icons.call_end, onTap: () => Navigator.pop(context)),
                        _CallButton(color: Colors.green, icon: Icons.call, onTap: () => Navigator.pop(context)),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CallButton extends StatelessWidget {
  const _CallButton({required this.color, required this.icon, required this.onTap});
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: '${icon.codePoint}_${color.value}',
      backgroundColor: color,
      onPressed: onTap,
      child: Icon(icon, color: Colors.white),
    );
  }
}

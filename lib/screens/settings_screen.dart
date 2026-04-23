import 'package:flutter/material.dart';
import 'package:flutter_callkit_incoming/entities/call_kit_params.dart';
import 'package:flutter_callkit_incoming/entities/android_params.dart';
import 'package:flutter_callkit_incoming/entities/ios_params.dart';
import 'package:flutter_callkit_incoming/entities/notification_params.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:shieldher/services/app_state_service.dart';
import 'package:uuid/uuid.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const String routeName = '/settings';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7), // Apple light gray
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: const Text('Settings', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          const Text('EMERGENCY CONTACTS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black45, letterSpacing: 1.2)),
          const SizedBox(height: 8),
          ValueListenableBuilder<List<String>>(
            valueListenable: AppStateService.instance.emergencyContacts,
            builder: (context, contacts, _) {
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 8)),
                  ],
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(color: Color(0xFF6C4AB6), shape: BoxShape.circle),
                        child: const Icon(Icons.add_call, color: Colors.white, size: 20),
                      ),
                      title: const Text('Add Contact', style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF6C4AB6))),
                      trailing: const Icon(Icons.chevron_right_rounded, color: Colors.black26),
                      onTap: () => _showAddContactDialog(context),
                    ),
                    if (contacts.isNotEmpty) const Divider(height: 1, indent: 56),
                    ...contacts.asMap().entries.map((entry) {
                      final index = entry.key;
                      final contact = entry.value;
                      return Column(
                        children: [
                          ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: Color(0xFFF2F2F7),
                              child: Icon(Icons.person, color: Colors.black54),
                            ),
                            title: Text(contact, style: const TextStyle(fontWeight: FontWeight.w500)),
                            trailing: IconButton(
                              icon: const Icon(Icons.remove_circle_outline_rounded, color: Colors.redAccent),
                              onPressed: () => AppStateService.instance.removeContact(contact),
                            ),
                          ),
                          if (index < contacts.length - 1) const Divider(height: 1, indent: 56),
                        ],
                      );
                    }),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 32),
          
          const Text('PREFERENCES', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black45, letterSpacing: 1.2)),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 8)),
              ],
            ),
            child: Column(
              children: [
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(color: Colors.blueAccent, shape: BoxShape.circle),
                    child: const Icon(Icons.message_rounded, color: Colors.white, size: 20),
                  ),
                  title: const Text('SMS Mode', style: TextStyle(fontWeight: FontWeight.w500)),
                  subtitle: const Text('Native SMS (fallback to log)', style: TextStyle(fontSize: 12)),
                  trailing: const Icon(Icons.check_circle_rounded, color: Colors.blueAccent),
                ),
                const Divider(height: 1, indent: 56),
                ValueListenableBuilder<bool>(
                  valueListenable: AppStateService.instance.demoMode,
                  builder: (_, enabled, __) => SwitchListTile(
                    secondary: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(color: Colors.orange, shape: BoxShape.circle),
                      child: const Icon(Icons.science_rounded, color: Colors.white, size: 20),
                    ),
                    title: const Text('Demo Mode', style: TextStyle(fontWeight: FontWeight.w500)),
                    subtitle: const Text('Mock AI alerts for testing', style: TextStyle(fontSize: 12)),
                    value: enabled,
                    activeColor: const Color(0xFF6C4AB6),
                    onChanged: (v) => AppStateService.instance.demoMode.value = v,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          
          const Text('SIMULATION', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black45, letterSpacing: 1.2)),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 8)),
              ],
            ),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                child: const Icon(Icons.phone_in_talk_rounded, color: Colors.white, size: 20),
              ),
              title: const Text('Trigger Fake Call', style: TextStyle(fontWeight: FontWeight.w500)),
              subtitle: const Text('Test the native CallKit UI', style: TextStyle(fontSize: 12)),
              trailing: const Icon(Icons.chevron_right_rounded, color: Colors.black26),
              onTap: () async {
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
              },
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _showAddContactDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Add Emergency Contact', style: TextStyle(fontWeight: FontWeight.bold)),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              hintText: 'e.g. +919876543210',
              prefixIcon: const Icon(Icons.phone),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: const Color(0xFFF2F2F7),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.black54)),
            ),
            ElevatedButton(
              onPressed: () {
                final number = controller.text.trim();
                if (number.isNotEmpty) {
                  AppStateService.instance.addContact(number);
                }
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C4AB6),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }
}

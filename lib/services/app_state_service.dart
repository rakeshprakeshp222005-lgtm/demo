import 'package:flutter/foundation.dart';
import 'package:shieldher/models/alert_event.dart';
import 'package:shieldher/utils/app_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppStateService {
  AppStateService._();
  static final AppStateService instance = AppStateService._();

  final ValueNotifier<bool> monitoringActive = ValueNotifier<bool>(false);
  final ValueNotifier<String> monitoringStatus = ValueNotifier<String>('AI Monitoring Inactive');
  final ValueNotifier<String> aiStatus = ValueNotifier<String>('AI model not active');
  final ValueNotifier<int> safetyScore = ValueNotifier<int>(100);
  final ValueNotifier<double> lastAmplitudeDb = ValueNotifier<double>(0);
  final ValueNotifier<String> routeStatus = ValueNotifier<String>('Route monitoring off');
  final ValueNotifier<bool> demoMode = ValueNotifier<bool>(false);
  final ValueNotifier<String> fakeCallTheme = ValueNotifier<String>('android');
  final ValueNotifier<List<String>> liveLogs = ValueNotifier<List<String>>(<String>[]);
  final ValueNotifier<List<AlertEvent>> alertHistory = ValueNotifier<List<AlertEvent>>(<AlertEvent>[]);
  final ValueNotifier<List<String>> emergencyContacts = ValueNotifier<List<String>>(AppConfig.emergencyContacts);

  Future<void> init() async {
    await _loadContacts();
  }

  Future<void> _loadContacts() async {
    final prefs = await SharedPreferences.getInstance();
    final contacts = prefs.getStringList('emergency_contacts');
    if (contacts != null && contacts.isNotEmpty) {
      emergencyContacts.value = contacts;
    } else {
      emergencyContacts.value = List.from(AppConfig.emergencyContacts);
    }
  }

  Future<void> addContact(String contact) async {
    final next = List<String>.from(emergencyContacts.value);
    if (!next.contains(contact)) {
      next.add(contact);
      emergencyContacts.value = next;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('emergency_contacts', next);
    }
  }

  Future<void> removeContact(String contact) async {
    final next = List<String>.from(emergencyContacts.value);
    if (next.remove(contact)) {
      emergencyContacts.value = next;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('emergency_contacts', next);
    }
  }

  void addLog(String log) {
    final timestamp = DateTime.now();
    final line = '[${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}:${timestamp.second.toString().padLeft(2, '0')}] $log';
    final next = List<String>.from(liveLogs.value);
    next.insert(0, line);
    if (next.length > 30) next.removeLast();
    liveLogs.value = next;
  }

  void addAlert(AlertEvent event) {
    final next = List<AlertEvent>.from(alertHistory.value);
    next.insert(0, event);
    alertHistory.value = next;
    safetyScore.value = (safetyScore.value - 20).clamp(0, 100);
  }

  void setAiStatus(String status) {
    aiStatus.value = status;
  }
}

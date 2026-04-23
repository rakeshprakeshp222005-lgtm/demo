class AlertEvent {
  AlertEvent({
    required this.id,
    required this.reason,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
    required this.mapsLink,
    required this.smsStatus,
  });

  final String id;
  final String reason;
  final DateTime timestamp;
  final double? latitude;
  final double? longitude;
  final String mapsLink;
  final String smsStatus;

  String get prettyTime => '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
}

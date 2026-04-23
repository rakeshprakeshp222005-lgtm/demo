class AppConfig {
  static const String googleMapsApiKey = String.fromEnvironment(
    'MAPS_API_KEY',
    defaultValue: 'AIzaSyAdMSePuSPNMw3aD4EbQL8S0YqE4vjTCA0',
  );

  // Add your own emergency contacts for real device testing.
  static const List<String> emergencyContacts = <String>[
    '+911234567890', // Replace with Friend 1
    '+919876543210', // Replace with Friend 2
    '1091',          // Women Helpline India
  ];
}

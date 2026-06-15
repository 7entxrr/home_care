// Backend API URL for the Flutter app.
//
// - Physical phone on same Wi-Fi: use your Mac LAN IP (run scripts/detect_lan_ip.sh).
// - Android emulator: use http://10.0.2.2:8080
const String kBackendHost = '192.168.1.9';
const int kBackendPort = 8080;

String get backendBaseUrl => 'http://$kBackendHost:$kBackendPort';

/// Set to true when running on the Android emulator.
const bool kUseAndroidEmulator = false;

String get apiBaseUrl {
  if (kUseAndroidEmulator) {
    return 'http://10.0.2.2:$kBackendPort';
  }
  return backendBaseUrl;
}

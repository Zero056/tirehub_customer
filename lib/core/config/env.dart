// Build-time configuration.
//   flutter run --dart-define=API_BASE_URL=https://erp.tirehub.example
import 'package:flutter/foundation.dart' show kIsWeb;

import 'server_address.dart';

class Env {
  static const _configured = String.fromEnvironment('API_BASE_URL');

  /// Address the app starts with. Web build served by ERPNext itself -> same server.
  /// Android emulator -> 10.0.2.2 (the PC).
  static String get builtInServer =>
      _configured.isNotEmpty ? _configured : (kIsWeb ? Uri.base.origin : 'http://10.0.2.2:8002');

  /// Address in use now; see [ServerAddress] for how it changes without a new build.
  static String get apiBaseUrl => ServerAddress.current.value;

  /// Build with --dart-define=MAPS_ENABLED=true once the Google Maps key is in the Android/iOS project.
  /// Without a key the native map crashes the app, so tracking then shows a plain view instead.
  static const mapsEnabled = bool.fromEnvironment('MAPS_ENABLED');

  /// Versioned TireHub API package on the Frappe server.
  static const apiPrefix = '/api/method/tirehub.api.v1';

  /// Value sent as `app` on login.
  static const appName = 'Customer';

  /// Server image path ("/files/x.jpg") or full URL -> loadable URL.
  static String imageUrl(String path) => path.startsWith('http') ? path : '$apiBaseUrl$path';
}

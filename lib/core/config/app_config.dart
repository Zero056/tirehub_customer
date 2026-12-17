import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';

/// Remote configuration controlled from the desk "Customer App Control" page.
class AppConfig {
  AppConfig(this.raw);
  final Map<String, dynamic> raw;

  static final fallback = AppConfig({
    'home_sections': [
      for (final s in ['Announcement', 'Banners', 'Services', 'Promotions', 'Brands', 'Featured']) {'section': s}
    ],
    'payment_methods': ['cod'],
    'services': ['Installation', 'Repair', 'Replacement', 'Return'],
    'checkout': {'coupons': true, 'installation': true, 'pickup': true},
    'chat': {'driver': true, 'support': true},
  });

  bool get maintenance => (raw['maintenance'] as Map?)?['enabled'] == true;
  String? get maintenanceMessage => (raw['maintenance'] as Map?)?['message'] as String?;
  String? announcement(String lang) {
    final a = (raw['announcement'] as Map?) ?? const {};
    final arabic = lang == 'ar' ? a['ar'] : null;
    final v = arabic ?? a['en'];
    return (v is String && v.trim().isNotEmpty) ? v : null;
  }

  List<Map<String, dynamic>> get sections => List<Map<String, dynamic>>.from(raw['home_sections'] ?? const []);
  List<Map<String, dynamic>> get banners => List<Map<String, dynamic>>.from(raw['banners'] ?? const []);
  List<String> get paymentMethods => List<String>.from(raw['payment_methods'] ?? const ['cod']);
  List<String> get services => List<String>.from(raw['services'] ?? const []);
  bool checkout(String key) => (raw['checkout'] as Map?)?[key] == true;
  bool get driverChat => (raw['chat'] as Map?)?['driver'] == true;
  bool get supportTickets => (raw['chat'] as Map?)?['support'] == true;
  Map<String, dynamic> get support => Map<String, dynamic>.from(raw['support'] ?? const {});
}

final appConfigProvider = FutureProvider<AppConfig>((ref) async {
  try {
    return AppConfig(await ref.read(apiClientProvider).get<Map<String, dynamic>>('app.customer_config'));
  } catch (_) {
    return AppConfig.fallback; // offline: keep the app usable with safe defaults
  }
});

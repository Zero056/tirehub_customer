import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';

class ProfileRepository {
  ProfileRepository(this._api);
  final ApiClient _api;

  Future<Map<String, dynamic>> profile() => _api.get('customers.profile');
  Future<Map<String, dynamic>> update(Map<String, dynamic> body) => _api.post('customers.update_profile', body: body);

  Future<List<Map<String, dynamic>>> addresses() async =>
      List<Map<String, dynamic>>.from(await _api.get<List>('customers.addresses'));
  Future<void> saveAddress(Map<String, dynamic> body) => _api.post('customers.save_address', body: body);
  Future<void> deleteAddress(String name) => _api.post('customers.delete_address', body: {'name': name});

  Future<List<Map<String, dynamic>>> notifications() async {
    final data = await _api.get<Map<String, dynamic>>('services.list_notifications');
    return List<Map<String, dynamic>>.from(data['items'] as List);
  }

  Future<void> markAllRead() => _api.post('services.mark_read', body: {'all': 1});

  Future<void> registerDevice(String token, String platform, String language) => _api.post(
      'services.register_device',
      body: {'fcm_token': token, 'platform': platform, 'app': 'Customer', 'language': language});
}

final profileRepositoryProvider = Provider((ref) => ProfileRepository(ref.read(apiClientProvider)));
final profileProvider = FutureProvider((ref) => ref.read(profileRepositoryProvider).profile());
final addressesProvider = FutureProvider((ref) => ref.read(profileRepositoryProvider).addresses());
final notificationsProvider = FutureProvider((ref) => ref.read(profileRepositoryProvider).notifications());

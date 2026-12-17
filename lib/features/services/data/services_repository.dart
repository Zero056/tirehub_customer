import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';

class ServicesRepository {
  ServicesRepository(this._api);
  final ApiClient _api;

  Future<Map<String, dynamic>> request(Map<String, dynamic> body) => _api.post('services.request_service', body: body);

  Future<List<Map<String, dynamic>>> list() async {
    final data = await _api.get<Map<String, dynamic>>('services.list_services');
    return List<Map<String, dynamic>>.from(data['items'] as List);
  }

  Future<void> cancel(String name) => _api.post('services.cancel_service', body: {'name': name});

  Future<Map<String, dynamic>> requestReturn(Map<String, dynamic> body) =>
      _api.post('services.request_return', body: body);
}

final servicesRepositoryProvider = Provider((ref) => ServicesRepository(ref.read(apiClientProvider)));
final servicesListProvider = FutureProvider((ref) => ref.read(servicesRepositoryProvider).list());

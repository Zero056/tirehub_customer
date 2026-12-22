import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';

/// Cart pricing, checkout, orders, promotions and tracking.
class OrdersRepository {
  OrdersRepository(this._api);
  final ApiClient _api;

  Future<Map<String, dynamic>> quote(List<Map<String, dynamic>> items,
          {String deliveryMethod = 'Delivery', bool withInstallation = false, String? coupon}) =>
      _api.post('orders.quote', body: {
        'items': items,
        'delivery_method': deliveryMethod,
        'with_installation': withInstallation ? 1 : 0,
        'coupon_code': (coupon?.isEmpty ?? true) ? null : coupon,
      }, readOnly: true);

  Future<Map<String, dynamic>> placeOrder({
    required List<Map<String, dynamic>> items,
    required String idempotencyKey,
    required String paymentMethod,
    required String deliveryMethod,
    String? address,
    bool withInstallation = false,
    String? coupon,
    double? expectedTotal,
  }) =>
      _api.post('orders.place_order', body: {
        'items': items,
        'idempotency_key': idempotencyKey,
        'payment_method': paymentMethod,
        'delivery_method': deliveryMethod,
        'delivery_address': address,
        'with_installation': withInstallation ? 1 : 0,
        'coupon_code': (coupon?.isEmpty ?? true) ? null : coupon,
        'expected_total': expectedTotal,
      });

  Future<List<Map<String, dynamic>>> list(String status) async {
    final data = await _api.get<Map<String, dynamic>>('orders.list_orders', query: {'status': status});
    return List<Map<String, dynamic>>.from(data['items'] as List);
  }

  Future<Map<String, dynamic>> detail(String name) => _api.get('orders.order_detail', query: {'name': name});

  Future<void> cancel(String name, String reason) =>
      _api.post('orders.cancel_order', body: {'name': name, 'reason': reason});

  Future<Map<String, dynamic>> invoice(String name) => _api.get('orders.invoice_pdf', query: {'name': name});

  Future<Map<String, dynamic>> retryPayment(String name) => _api.post('orders.retry_payment', body: {'name': name});

  Future<List<Map<String, dynamic>>> promotions() async =>
      List<Map<String, dynamic>>.from(await _api.get<List>('orders.promotions_list'));

  Future<Map<String, dynamic>> deliveryLocation(String order) =>
      _api.get('tracking.delivery_location', query: {'order': order});
}

final ordersRepositoryProvider = Provider((ref) => OrdersRepository(ref.read(apiClientProvider)));
final ordersProvider = FutureProvider.family<List<Map<String, dynamic>>, String>(
    (ref, status) => ref.read(ordersRepositoryProvider).list(status));
final orderDetailProvider = FutureProvider.family<Map<String, dynamic>, String>(
    (ref, name) => ref.read(ordersRepositoryProvider).detail(name));
final promotionsProvider = FutureProvider((ref) => ref.read(ordersRepositoryProvider).promotions());

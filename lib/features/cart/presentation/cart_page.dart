import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/common.dart';
import '../../orders/data/orders_repository.dart';
import '../application/cart_controller.dart';

/// Server quote for the current cart (re-fetched whenever the cart changes).
final cartQuoteProvider = FutureProvider.autoDispose<Map<String, dynamic>?>((ref) async {
  final cart = ref.watch(cartProvider);
  if (cart.isEmpty) return null;
  return ref.read(ordersRepositoryProvider).quote(ref.read(cartProvider.notifier).apiItems);
});

class CartPage extends ConsumerWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final cart = ref.watch(cartProvider);
    final quote = ref.watch(cartQuoteProvider);
    if (cart.isEmpty) {
      return Scaffold(appBar: AppBar(title: Text(t.cart)), body: EmptyView(message: t.emptyCart, icon: Icons.shopping_cart_outlined));
    }
    return Scaffold(
      appBar: AppBar(title: Text(t.cart)),
      body: ListView(children: [
        for (final line in cart)
          ListTile(
            title: Text(line.title),
            subtitle: quote.maybeWhen(
              data: (q) {
                final priced = (q?['lines'] as List? ?? []).cast<Map>().where((l) => l['item'] == line.sku).firstOrNull;
                return priced == null ? null : Text(money(priced['amount'] as num?, q!['currency'], context));
              },
              orElse: () => null,
            ),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(icon: const Icon(Icons.remove), onPressed: () => ref.read(cartProvider.notifier).setQty(line.sku, line.qty - 1)),
              Text('${line.qty}'),
              IconButton(icon: const Icon(Icons.add), onPressed: () => ref.read(cartProvider.notifier).setQty(line.sku, line.qty + 1)),
            ]),
          ),
        const Divider(),
        AsyncView(
          value: quote,
          onRetry: () => ref.invalidate(cartQuoteProvider),
          builder: (q) => q == null ? const SizedBox() : QuoteSummary(q),
        ),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: FilledButton(
            onPressed: quote.hasValue && quote.value != null ? () => context.push('/checkout') : null,
            child: Text(t.checkout),
          ),
        ),
      ),
    );
  }
}

class QuoteSummary extends StatelessWidget {
  const QuoteSummary(this.q, {super.key});
  final Map<String, dynamic> q;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final cur = q['currency'] as String?;
    Widget row(String label, num? value, {bool bold = false, bool negative = false}) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(children: [
            Expanded(child: Text(label, style: bold ? const TextStyle(fontWeight: FontWeight.bold) : null)),
            Text('${negative ? '- ' : ''}${money(value, cur, context)}', style: bold ? const TextStyle(fontWeight: FontWeight.bold) : null),
          ]),
        );
    final promo = q['promotion'] as Map?;
    return Column(children: [
      row(t.subtotal, q['subtotal'] as num?),
      if ((q['delivery_charge'] as num? ?? 0) > 0) row(t.deliveryCharge, q['delivery_charge'] as num?),
      if ((q['service_charge'] as num? ?? 0) > 0) row(t.serviceCharge, q['service_charge'] as num?),
      if ((q['discount_amount'] as num? ?? 0) > 0) row('${t.discount}${promo != null ? ' (${promo['title']})' : ''}', q['discount_amount'] as num?, negative: true),
      if ((q['tax_amount'] as num? ?? 0) > 0) row(t.tax, q['tax_amount'] as num?),
      row(t.total, q['grand_total'] as num?, bold: true),
    ]);
  }
}

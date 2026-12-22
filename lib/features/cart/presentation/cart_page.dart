import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/common.dart';
import '../../../core/widgets/tire_art.dart';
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
      return Scaffold(
        appBar: AppBar(title: Text(t.cart)),
        body: EmptyView(
          message: t.emptyCart,
          icon: Icons.shopping_cart_outlined,
          action: FilledButton(onPressed: () => context.go('/search'), child: Text(t.browseTires)),
        ),
      );
    }
    final q = quote.value;
    final priced = {for (final l in (q?['lines'] as List? ?? const []).cast<Map>()) l['item']: l['amount'] as num?};

    void setQty(CartLine line, int qty) {
      final controller = ref.read(cartProvider.notifier);
      controller.setQty(line.sku, qty);
      if (qty == 0) {
        showSnack(context, t.removedFromCart, actionLabel: t.undo, onAction: () => controller.add(line.sku, line.title, qty: line.qty));
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(t.cart)),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
        for (final line in cart)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: InkWell(
                onTap: () => context.push('/product/${Uri.encodeComponent(line.sku)}'),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(children: [
                    const TireArt(size: 60),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(line.title, style: context.text.titleSmall),
                        const SizedBox(height: 10),
                        Row(children: [
                          Expanded(child: Text(money(priced[line.sku], q?['currency'] as String?, context), style: context.text.titleMedium)),
                          QtyStepper(value: line.qty, min: 0, removeAtZero: true, onChanged: (v) => setQty(line, v)),
                        ]),
                      ]),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        const SizedBox(height: 6),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: AsyncView(
              value: quote,
              onRetry: () => ref.invalidate(cartQuoteProvider),
              builder: (q) => q == null ? const SizedBox() : QuoteSummary(q),
            ),
          ),
        ),
      ]),
      bottomNavigationBar: BottomBar(
        child: FilledButton(onPressed: q != null ? () => context.push('/checkout') : null, child: Text(t.checkout)),
      ),
    );
  }
}

/// Price breakdown. Works for a quote and for a placed order (same field names).
class QuoteSummary extends StatelessWidget {
  const QuoteSummary(this.q, {super.key});
  final Map<String, dynamic> q;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final cur = q['currency'] as String?;
    Widget row(String label, num? value, {bool bold = false, bool negative = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(children: [
            Expanded(child: Text(label, style: bold ? context.text.titleMedium : context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant))),
            Text(
              '${negative ? '- ' : ''}${money(value, cur, context)}',
              style: bold
                  ? context.text.titleLarge
                  : context.text.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: negative ? context.colors.tertiary : null),
            ),
          ]),
        );
    final promo = q['promotion'] as Map?;
    return Column(children: [
      row(t.subtotal, q['subtotal'] as num?),
      if ((q['delivery_charge'] as num? ?? 0) > 0) row(t.deliveryCharge, q['delivery_charge'] as num?),
      if ((q['service_charge'] as num? ?? 0) > 0) row(t.serviceCharge, q['service_charge'] as num?),
      if ((q['discount_amount'] as num? ?? 0) > 0) row('${t.discount}${promo != null ? ' (${promo['title']})' : ''}', q['discount_amount'] as num?, negative: true),
      if ((q['tax_amount'] as num? ?? 0) > 0) row(t.tax, q['tax_amount'] as num?),
      const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider()),
      row(t.total, q['grand_total'] as num?, bold: true),
    ]);
  }
}

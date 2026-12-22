import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/env.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/tire_art.dart';
import '../../cart/application/cart_controller.dart';
import '../../orders/data/orders_repository.dart';
import '../data/catalog_repository.dart';
import '../domain/tire.dart';
import 'tire_card.dart';

class ProductPage extends ConsumerStatefulWidget {
  const ProductPage({super.key, required this.sku});
  final String sku;

  @override
  ConsumerState<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends ConsumerState<ProductPage> {
  int _qty = 4;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final c = context.colors;
    final product = ref.watch(productProvider(widget.sku));
    final promos = ref.watch(promotionsProvider).value ?? const [];
    final cartCount = ref.watch(cartProvider).length;
    final router = GoRouter.of(context); // the snackbar can outlive this page
    return Scaffold(
      backgroundColor: c.surface,
      appBar: AppBar(backgroundColor: c.surface, actions: [
        IconButton(
          tooltip: t.cart,
          icon: Badge(isLabelVisible: cartCount > 0, label: Text('$cartCount'), child: const Icon(Icons.shopping_cart_outlined)),
          onPressed: () => context.go('/cart'),
        ),
        const SizedBox(width: 8),
      ]),
      body: AsyncView(
        value: product,
        onRetry: () => ref.invalidate(productProvider(widget.sku)),
        builder: (tire) {
          final spec = <(String, String?)>[
            (t.size, tire.size),
            (t.season, context.label(tire.season)),
            (t.loadIndex, tire.loadIndex?.toString()),
            (t.speedRating, tire.speedRating),
            (t.origin, tire.origin),
            (t.productCode, tire.sku),
            if (tire.raw['dot_code'] != null) ('DOT', '${tire.raw['dot_code']}'),
          ];
          return ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 24), children: [
            _Gallery(tire: tire),
            const SizedBox(height: 20),
            Text(tire.brand, style: context.text.titleSmall?.copyWith(color: c.onSurfaceVariant)),
            Text(tire.model, style: context.text.headlineMedium),
            const SizedBox(height: 4),
            Text(tire.marking, textDirection: TextDirection.ltr, textAlign: TextAlign.start, style: context.text.titleMedium?.copyWith(color: c.onSurfaceVariant)),
            const SizedBox(height: 16),
            Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
              Text(money(tire.price, tire.currency, context), style: context.text.headlineSmall),
              const SizedBox(width: 6),
              Expanded(child: Text(t.perTire, style: context.text.bodyMedium?.copyWith(color: c.onSurfaceVariant))),
              StockLabel(available: tire.available, label: tire.available ? t.available : t.unavailable),
            ]),
            const SizedBox(height: 16),
            if (tire.deliveryDays != null) _Fact(Icons.local_shipping_outlined, t.deliveryEstimate(tire.deliveryDays!)),
            if (tire.warranty != null)
              _Fact(Icons.verified_outlined, '${t.warranty}: ${t.warrantyMonths((tire.warranty!['warranty_months'] as num).toInt())}'),
            for (final p in promos.take(2)) _Fact(Icons.local_offer_outlined, '${p['title']}'),
            SectionTitle(t.specifications, padding: const EdgeInsets.only(top: 20, bottom: 4)),
            for (final (k, v) in spec)
              if (v != null && v.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(children: [
                    Expanded(child: Text(k, style: context.text.bodyMedium?.copyWith(color: c.onSurfaceVariant))),
                    Expanded(child: Text(v, textAlign: TextAlign.end, style: context.text.bodyMedium?.copyWith(fontWeight: FontWeight.w700))),
                  ]),
                ),
                const Divider(),
              ],
          ]);
        },
      ),
      bottomNavigationBar: product.maybeWhen(
        data: (tire) => BottomBar(
          child: Row(children: [
            QtyStepper(value: _qty, onChanged: (v) => setState(() => _qty = v)),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8)),
                onPressed: tire.available
                    ? () {
                        ref.read(cartProvider.notifier).add(tire.sku, '${tire.title} ${tire.size}', qty: _qty);
                        showSnack(context, t.added, actionLabel: t.viewCart, onAction: () => router.go('/cart'));
                      }
                    : null,
                child: Text(
                  tire.available
                      ? '${t.addToCart}\n${money(tire.price == null ? null : tire.price! * _qty, tire.currency, context)}'
                      : t.unavailable,
                  textAlign: TextAlign.center,
                  style: const TextStyle(height: 1.2),
                ),
              ),
            ),
          ]),
        ),
        orElse: () => null,
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Icon(icon, size: 22, color: context.colors.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: context.text.bodyLarge)),
        ]),
      );
}

/// Swipeable product photos (Item / Tire Specification image + attached photos).
class _Gallery extends StatefulWidget {
  const _Gallery({required this.tire});
  final Tire tire;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final images = widget.tire.images.isNotEmpty ? widget.tire.images : [?widget.tire.image];
    final art = Center(child: TireArt(size: 250, marking: widget.tire.marking));
    return Column(children: [
      SizedBox(
        height: 260,
        child: images.isEmpty
            ? art
            : PageView(
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  for (final img in images)
                    Image.network(Env.imageUrl(img), fit: BoxFit.contain, errorBuilder: (_, _, _) => art),
                ],
              ),
      ),
      if (images.length > 1)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < images.length; i++)
              Container(
                margin: const EdgeInsets.all(3),
                width: i == _page ? 20 : 8,
                height: 8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: i == _page ? context.colors.primary : context.colors.outlineVariant,
                ),
              ),
          ]),
        ),
    ]);
  }
}

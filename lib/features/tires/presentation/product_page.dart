import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/env.dart';
import '../../../core/widgets/common.dart';
import '../../cart/application/cart_controller.dart';
import '../../orders/data/orders_repository.dart';
import '../data/catalog_repository.dart';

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
    final product = ref.watch(productProvider(widget.sku));
    final promos = ref.watch(promotionsProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(),
      body: AsyncView(
        value: product,
        onRetry: () => ref.invalidate(productProvider(widget.sku)),
        builder: (tire) {
          final spec = <(String, String?)>[
            (t.brand, tire.brand),
            ('Size', tire.size),
            (t.season, tire.season),
            (t.loadIndex, tire.loadIndex?.toString()),
            (t.speedRating, tire.speedRating),
            (t.origin, tire.origin),
            ('SKU', tire.sku),
            if (tire.raw['dot_code'] != null) ('DOT', '${tire.raw['dot_code']}'),
          ];
          return ListView(padding: const EdgeInsets.all(16), children: [
            _Gallery(images: tire.images.isNotEmpty ? tire.images : [?tire.image]),
            Text(tire.title, style: Theme.of(context).textTheme.headlineSmall),
            Text(tire.size, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(money(tire.price, tire.currency, context), style: Theme.of(context).textTheme.headlineMedium),
            Text(tire.available ? t.available : t.unavailable),
            if (tire.deliveryDays != null) Text(t.deliveryEstimate(tire.deliveryDays!)),
            if (tire.warranty != null)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.verified_outlined),
                title: Text(t.warranty),
                subtitle: Text(t.warrantyMonths((tire.warranty!['warranty_months'] as num).toInt())),
              ),
            for (final p in promos.take(2))
              Card(child: ListTile(leading: const Icon(Icons.local_offer_outlined), title: Text('${p['title']}'))),
            const SizedBox(height: 8),
            Text(t.specifications, style: Theme.of(context).textTheme.titleMedium),
            Table(children: [
              for (final (k, v) in spec)
                if (v != null) TableRow(children: [Padding(padding: const EdgeInsets.all(4), child: Text(k)), Padding(padding: const EdgeInsets.all(4), child: Text(v))]),
            ]),
          ]);
        },
      ),
      bottomNavigationBar: product.maybeWhen(
        data: (tire) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              IconButton(onPressed: _qty > 1 ? () => setState(() => _qty--) : null, icon: const Icon(Icons.remove)),
              Text('$_qty', style: Theme.of(context).textTheme.titleLarge),
              IconButton(onPressed: _qty < 20 ? () => setState(() => _qty++) : null, icon: const Icon(Icons.add)),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  icon: const Icon(Icons.add_shopping_cart),
                  label: Text(t.addToCart),
                  onPressed: tire.available
                      ? () {
                          ref.read(cartProvider.notifier).add(tire.sku, '${tire.title} ${tire.size}', qty: _qty);
                          showSnack(context, t.added);
                        }
                      : null,
                ),
              ),
            ]),
          ),
        ),
        orElse: () => null,
      ),
    );
  }
}


/// Swipeable product photos (Item / Tire Specification image + attached photos).
class _Gallery extends StatefulWidget {
  const _Gallery({required this.images});
  final List<String> images;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.images.isEmpty) {
      return const AspectRatio(aspectRatio: 1.6, child: Icon(Icons.tire_repair, size: 120));
    }
    return Column(children: [
      AspectRatio(
        aspectRatio: 1.3,
        child: PageView(
          onPageChanged: (i) => setState(() => _page = i),
          children: [
            for (final img in widget.images)
              Image.network(Env.imageUrl(img), fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined, size: 80)),
          ],
        ),
      ),
      if (widget.images.length > 1)
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 0; i < widget.images.length; i++)
            Container(
              margin: const EdgeInsets.all(3),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i == _page ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
        ]),
    ]);
  }
}

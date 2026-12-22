import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/env.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/tire_art.dart';
import '../domain/tire.dart';

/// Product photo, or a drawn tire lettered with its real size when there is no photo.
class TireImage extends StatelessWidget {
  const TireImage(this.tire, {super.key, this.size = 88});
  final Tire tire;
  final double size;

  @override
  Widget build(BuildContext context) {
    final art = TireArt(size: size, marking: tire.marking);
    return tire.image == null
        ? art
        : SizedBox.square(
            dimension: size,
            child: Image.network(Env.imageUrl(tire.image!), fit: BoxFit.contain, errorBuilder: (_, _, _) => art),
          );
  }
}

class TireCard extends StatelessWidget {
  const TireCard(this.tire, {super.key, this.onTap});
  final Tire tire;

  /// Defaults to opening the product page.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Card(
        child: InkWell(
          onTap: onTap ?? () => context.push('/product/${Uri.encodeComponent(tire.sku)}'),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              TireImage(tire, size: 92),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(tire.brand, style: context.text.bodySmall),
                  Text(tire.model, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.titleMedium),
                  Text('${tire.size}, ${context.label(tire.season)}', style: context.text.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
                  const SizedBox(height: 8),
                  Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Expanded(child: Text(money(tire.price, tire.currency, context), style: context.text.titleLarge)),
                    StockLabel(available: tire.available, label: tire.available ? t.available : t.unavailable),
                  ]),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class StockLabel extends StatelessWidget {
  const StockLabel({super.key, required this.available, required this.label});
  final bool available;
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = available ? context.colors.tertiary : context.colors.error;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(available ? Icons.check_circle : Icons.cancel, size: 16, color: color),
      const SizedBox(width: 4),
      Text(label, style: context.text.bodySmall?.copyWith(color: color, fontWeight: FontWeight.w700)),
    ]);
  }
}

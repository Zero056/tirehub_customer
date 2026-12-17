import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/env.dart';
import '../../../core/widgets/common.dart';
import '../domain/tire.dart';

class TireCard extends StatelessWidget {
  const TireCard(this.tire, {super.key});
  final Tire tire;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: SizedBox.square(
          dimension: 56,
          child: tire.image == null
              ? const Icon(Icons.tire_repair, size: 40)
              : Image.network(Env.imageUrl(tire.image!), errorBuilder: (_, _, _) => const Icon(Icons.tire_repair)),
        ),
        title: Text(tire.title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('${tire.size} • ${tire.season} • ${tire.loadIndex ?? ''}${tire.speedRating ?? ''}'),
        trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(money(tire.price, tire.currency, context), style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(tire.available ? t.available : t.unavailable,
              style: TextStyle(color: tire.available ? Colors.green.shade700 : Theme.of(context).colorScheme.error, fontSize: 12)),
        ]),
        onTap: () => context.push('/product/${Uri.encodeComponent(tire.sku)}'),
      ),
    );
  }
}

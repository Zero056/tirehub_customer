import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/common.dart';

/// Order status chip, number and road progress. Used on home, the order list and order details.
class OrderProgress extends StatelessWidget {
  const OrderProgress({super.key, required this.order, this.showHeader = true, this.showRoad = true});
  final Map<String, dynamic> order;
  final bool showHeader, showRoad;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final status = '${order['status']}';
    final pickup = order['delivery_method'] == 'Pickup';
    final steps = pickup
        ? [t.stepPlaced, t.stepConfirmed, t.stepPickedUp]
        : [t.stepPlaced, t.stepConfirmed, t.stepOnTheWay, t.stepDelivered];
    final current = switch (status) {
      'Confirmed' || 'Processing' => 1,
      'Out for Delivery' => pickup ? 1 : 2,
      'Delivered' || 'Completed' => steps.length - 1,
      _ => 0,
    };
    final stopped = status == 'Cancelled' || status == 'Returned';
    final count = (order['item_count'] as num?)?.toInt();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (showHeader) ...[
        Row(children: [
          Expanded(child: Text('${order['name']}', style: context.text.titleSmall)),
          StatusChip(status),
        ]),
        const SizedBox(height: 4),
        Row(children: [
          Expanded(
            child: Text([shortDate(order['created'], context), if (count != null) t.itemCount(count)].join(', '), style: context.text.bodySmall),
          ),
          Text(money(order['grand_total'] as num?, order['currency'] as String?, context), style: context.text.titleSmall),
        ]),
      ],
      if (showRoad && !stopped) ...[
        if (showHeader) const SizedBox(height: 14),
        RoadProgress(steps: steps, current: current),
      ],
    ]);
  }
}

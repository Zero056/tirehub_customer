import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/config/app_config.dart';
import '../../../core/widgets/common.dart';
import '../../chat/data/chat_repository.dart';
import '../data/orders_repository.dart';
import 'checkout_launcher.dart';

class OrdersPage extends ConsumerWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.orders),
          bottom: TabBar(tabs: [Tab(text: t.currentOrders), Tab(text: t.previousOrders)]),
        ),
        body: const TabBarView(children: [_OrderList('current'), _OrderList('previous')]),
      ),
    );
  }
}

class _OrderList extends ConsumerWidget {
  const _OrderList(this.status);
  final String status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider(status));
    return RefreshIndicator(
      onRefresh: () => ref.refresh(ordersProvider(status).future),
      child: AsyncView(
        value: orders,
        onRetry: () => ref.invalidate(ordersProvider(status)),
        builder: (list) => list.isEmpty
            ? ListView(children: [const SizedBox(height: 120), EmptyView(message: context.t.noOrders)])
            : ListView(children: [
                for (final o in list)
                  ListTile(
                    title: Text('${o['name']}'),
                    subtitle: Text(DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag())
                        .format(DateTime.parse('${o['created']}'))),
                    trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text(money(o['grand_total'] as num?, o['currency'], context)),
                      Text('${o['status']}', style: Theme.of(context).textTheme.labelSmall),
                    ]),
                    onTap: () => context.push('/orders/${o['name']}'),
                  ),
              ]),
      ),
    );
  }
}

class OrderDetailPage extends ConsumerWidget {
  const OrderDetailPage({super.key, required this.name});
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final order = ref.watch(orderDetailProvider(name));
    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: AsyncView(
        value: order,
        onRetry: () => ref.invalidate(orderDetailProvider(name)),
        builder: (o) {
          final delivery = o['delivery'] as Map?;
          final cur = o['currency'] as String?;
          return RefreshIndicator(
            onRefresh: () => ref.refresh(orderDetailProvider(name).future),
            child: ListView(padding: const EdgeInsets.all(16), children: [
              Row(children: [StatusChip('${o['status']}'), const SizedBox(width: 8), Text('${o['payment_status']}')]),
              if (o['awaiting_payment'] == true)
                Card(
                  color: Theme.of(context).colorScheme.tertiaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      if ((o['payment'] as Map?)?['type'] == 'instapay') ...[
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.account_balance),
                          title: Text((o['payment'] as Map)['status'] == 'Awaiting Confirmation' ? t.awaitingConfirmation : t.instapayTitle),
                        ),
                        if ((o['payment'] as Map)['status'] != 'Awaiting Confirmation')
                          FilledButton.icon(
                            icon: const Icon(Icons.account_balance),
                            label: Text(t.completeInstapay),
                            onPressed: () => context.push('/orders/$name/instapay'),
                          ),
                      ] else ...[
                        ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.credit_card), title: Text(t.awaitingPayment)),
                        FilledButton.icon(
                          icon: const Icon(Icons.lock_outline),
                          label: Text(t.payNow),
                          onPressed: () => guard(context, () async {
                            final pay = await ref.read(ordersRepositoryProvider).retryPayment(name);
                            await openCheckout('${pay['checkout_url']}', name);
                          }),
                        ),
                      ],
                      TextButton(onPressed: () => ref.invalidate(orderDetailProvider(name)), child: Text(t.paymentRefresh)),
                    ]),
                  ),
                ),
              if (delivery != null)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.local_shipping_outlined),
                    title: Text('${t.delivery}: ${delivery['status']}'),
                    subtitle: delivery['scheduled_date'] != null ? Text('${delivery['scheduled_date']}') : null,
                    trailing: delivery['tracking_enabled'] == 1
                        ? FilledButton(onPressed: () => context.push('/orders/$name/track'), child: Text(t.trackDelivery))
                        : null,
                  ),
                ),
              if (delivery != null &&
                  const ['Assigned', 'Accepted', 'In Transit', 'Arrived'].contains(delivery['status']) &&
                  (ref.watch(appConfigProvider).value?.driverChat ?? false))
                OutlinedButton.icon(
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: Text(t.chatWithDriver),
                  onPressed: () => guard(context, () async {
                    final conv = await ref.read(chatRepositoryProvider).openOrderChat(name);
                    if (context.mounted) context.push('/chat/$conv?title=${Uri.encodeComponent(t.chatWithDriver)}');
                  }),
                ),
              const SizedBox(height: 8),
              for (final i in (o['items'] as List).cast<Map>())
                ListTile(
                  dense: true,
                  title: Text('${i['item_name'] ?? i['item']}'),
                  subtitle: Text('${i['qty']} × ${money(i['rate'] as num?, cur, context)}'),
                  trailing: Text(money(i['amount'] as num?, cur, context)),
                ),
              const Divider(),
              _Line(t.subtotal, money(o['subtotal'] as num?, cur, context)),
              if ((o['delivery_charge'] as num? ?? 0) > 0) _Line(t.deliveryCharge, money(o['delivery_charge'] as num?, cur, context)),
              if ((o['service_charge'] as num? ?? 0) > 0) _Line(t.serviceCharge, money(o['service_charge'] as num?, cur, context)),
              if ((o['discount_amount'] as num? ?? 0) > 0) _Line(t.discount, '- ${money(o['discount_amount'] as num?, cur, context)}'),
              if ((o['tax_amount'] as num? ?? 0) > 0) _Line(t.tax, money(o['tax_amount'] as num?, cur, context)),
              _Line(t.total, money(o['grand_total'] as num?, cur, context), bold: true),
              const SizedBox(height: 16),
              if (o['has_invoice'] == true)
                OutlinedButton.icon(icon: const Icon(Icons.receipt_long), label: Text(t.invoice), onPressed: () => _openInvoice(context, ref)),
              if (o['status'] == 'Delivered' || o['status'] == 'Completed')
                OutlinedButton.icon(
                  icon: const Icon(Icons.assignment_return_outlined),
                  label: Text(t.requestReturn),
                  onPressed: () => context.push('/orders/$name/return', extra: o),
                ),
              TextButton.icon(
                icon: const Icon(Icons.support_agent),
                label: Text(t.helpWithOrder),
                onPressed: () => context.push('/support/new?order=$name'),
              ),
              if (o['can_cancel'] == true)
                TextButton.icon(
                  icon: const Icon(Icons.cancel_outlined),
                  label: Text(t.cancelOrder),
                  style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
                  onPressed: () => _cancel(context, ref),
                ),
            ]),
          );
        },
      ),
    );
  }

  Future<void> _openInvoice(BuildContext context, WidgetRef ref) => guard(context, () async {
        final data = await ref.read(ordersRepositoryProvider).invoice(name);
        if (kIsWeb) {
          // Browser preview cannot save files; the invoice PDF opens in the Android/iOS app.
          if (context.mounted) showSnack(context, '${data['invoice']} ✓ (PDF opens in the mobile app)');
          return;
        }
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/${data['filename']}');
        await file.writeAsBytes(base64Decode(data['content_base64'] as String));
        await OpenFilex.open(file.path);
      });

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final t = context.t;
    final reason = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(t.cancelOrder),
        content: TextField(controller: reason, decoration: InputDecoration(labelText: t.cancelReason)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(t.cancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(t.confirm)),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    if (await guard(context, () => ref.read(ordersRepositoryProvider).cancel(name, reason.text.trim()))) {
      ref.invalidate(orderDetailProvider(name));
      ref.invalidate(ordersProvider);
    }
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.bold = false});
  final String label, value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = bold ? const TextStyle(fontWeight: FontWeight.bold) : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(children: [Expanded(child: Text(label, style: style)), Text(value, style: style)]),
    );
  }
}

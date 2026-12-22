import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/config/app_config.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/tire_art.dart';
import '../../chat/data/chat_repository.dart';
import '../data/orders_repository.dart';
import '../../cart/presentation/cart_page.dart' show QuoteSummary;
import 'checkout_launcher.dart';
import 'order_progress.dart';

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
            ? ListView(children: [
                const SizedBox(height: 60),
                EmptyView(
                  message: context.t.noOrders,
                  icon: Icons.receipt_long_outlined,
                  action: FilledButton(onPressed: () => context.go('/search'), child: Text(context.t.browseTires)),
                ),
              ])
            : ListView(padding: const EdgeInsets.all(16), children: [
                for (final o in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: InkWell(
                        onTap: () => context.push('/orders/${o['name']}'),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: OrderProgress(order: o, showRoad: status == 'current'),
                        ),
                      ),
                    ),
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
          final canChat = delivery != null &&
              const ['Assigned', 'Accepted', 'In Transit', 'Arrived'].contains(delivery['status']) &&
              (ref.watch(appConfigProvider).value?.driverChat ?? false);
          return RefreshIndicator(
            onRefresh: () => ref.refresh(orderDetailProvider(name).future),
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      StatusChip('${o['status']}'),
                      if (o['status'] != 'Cancelled') StatusChip('${o['payment_status']}'),
                    ]),
                    if (o['status'] != 'Cancelled' && o['status'] != 'Returned') ...[
                      const SizedBox(height: 16),
                      OrderProgress(order: o, showHeader: false),
                    ],
                    if (delivery?['scheduled_date'] != null) ...[
                      const SizedBox(height: 14),
                      Row(children: [
                        Icon(Icons.event_outlined, size: 20, color: context.colors.primary),
                        const SizedBox(width: 8),
                        Text('${t.delivery}: ${shortDate(delivery!['scheduled_date'], context)}', style: context.text.bodyLarge),
                      ]),
                    ],
                    if (delivery?['tracking_enabled'] == 1) ...[
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        icon: const Icon(Icons.location_on_outlined),
                        label: Text(t.trackDelivery),
                        onPressed: () => context.push('/orders/$name/track'),
                      ),
                    ],
                    if (canChat) ...[
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.chat_bubble_outline),
                        label: Text(t.chatWithDriver),
                        onPressed: () => guard(context, () async {
                          final conv = await ref.read(chatRepositoryProvider).openOrderChat(name);
                          if (context.mounted) context.push('/chat/$conv?title=${Uri.encodeComponent(t.chatWithDriver)}');
                        }),
                      ),
                    ],
                  ]),
                ),
              ),
              if (o['awaiting_payment'] == true)
                Card(
                  margin: const EdgeInsets.only(top: 12),
                  color: context.colors.secondaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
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
              Panel(
                title: t.orderDetails,
                child: Column(children: [
                  for (final i in (o['items'] as List).cast<Map>())
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Row(children: [
                        const TireArt(size: 48),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('${i['item_name'] ?? i['item']}', style: context.text.titleSmall),
                            Text(isolate('${(i['qty'] as num).toInt()} × ${money(i['rate'] as num?, cur, context)}'), style: context.text.bodySmall),
                          ]),
                        ),
                        const SizedBox(width: 8),
                        Text(money(i['amount'] as num?, cur, context), style: context.text.titleSmall),
                      ]),
                    ),
                  const Divider(),
                  const SizedBox(height: 8),
                  QuoteSummary(o),
                ]),
              ),
              const SizedBox(height: 16),
              if (o['has_invoice'] == true)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: OutlinedButton.icon(
                      icon: const Icon(Icons.receipt_long), label: Text(t.invoice), onPressed: () => _openInvoice(context, ref)),
                ),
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

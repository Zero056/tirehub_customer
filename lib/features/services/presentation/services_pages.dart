import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../core/config/app_config.dart';
import '../../../core/widgets/common.dart';
import '../../orders/data/orders_repository.dart';
import '../../profile/data/profile_repository.dart';
import '../data/services_repository.dart';

class ServicesPage extends ConsumerWidget {
  const ServicesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final list = ref.watch(servicesListProvider);
    return Scaffold(
      appBar: AppBar(title: Text(t.myServices)),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: Text(t.requestService),
        onPressed: () => context.push('/services/new'),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(servicesListProvider.future),
        child: AsyncView(
          value: list,
          onRetry: () => ref.invalidate(servicesListProvider),
          builder: (rows) => rows.isEmpty
              ? ListView(children: [const SizedBox(height: 120), EmptyView(message: t.noServices)])
              : ListView(children: [
                  for (final s in rows)
                    ListTile(
                      leading: const Icon(Icons.build_outlined),
                      title: Text('${s['service_type']} • ${s['name']}'),
                      subtitle: Text('${s['scheduled_date'] ?? ''} ${s['scheduled_slot'] ?? ''}'),
                      trailing: StatusChip('${s['status']}'),
                      onLongPress: (s['status'] == 'Requested' || s['status'] == 'Scheduled')
                          ? () async {
                              if (await guard(context, () => ref.read(servicesRepositoryProvider).cancel('${s['name']}'))) {
                                ref.invalidate(servicesListProvider);
                              }
                            }
                          : null,
                    ),
                ]),
        ),
      ),
    );
  }
}

class ServiceRequestPage extends ConsumerStatefulWidget {
  const ServiceRequestPage({super.key, this.initialType});
  final String? initialType;

  @override
  ConsumerState<ServiceRequestPage> createState() => _ServiceRequestPageState();
}

class _ServiceRequestPageState extends ConsumerState<ServiceRequestPage> {
  final _key = const Uuid().v4();
  late String _type = widget.initialType ?? 'Installation';
  DateTime? _date;
  String _slot = '09:00-12:00';
  String? _address;
  final _vehicle = TextEditingController();
  final _notes = TextEditingController();
  final _sku = TextEditingController();
  int _qty = 4;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final addresses = ref.watch(addressesProvider);
    final enabled = (ref.watch(appConfigProvider).value ?? AppConfig.fallback).services;
    return Scaffold(
      appBar: AppBar(title: Text(t.requestService)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        DropdownButtonFormField<String>(
          initialValue: _type,
          decoration: InputDecoration(labelText: t.serviceType),
          items: [
            if (enabled.contains('Installation') || _type == 'Installation')
              DropdownMenuItem(value: 'Installation', child: Text(t.installation)),
            if (enabled.contains('Repair') || _type == 'Repair') DropdownMenuItem(value: 'Repair', child: Text(t.repair)),
            if (enabled.contains('Replacement') || _type == 'Replacement')
              DropdownMenuItem(value: 'Replacement', child: Text(t.replacement)),
          ],
          onChanged: (v) => setState(() => _type = v!),
        ),
        if (_type != 'Repair')
          TextField(controller: _sku, decoration: const InputDecoration(labelText: 'SKU')),
        Row(children: [
          Text(t.quantity),
          IconButton(onPressed: _qty > 1 ? () => setState(() => _qty--) : null, icon: const Icon(Icons.remove)),
          Text('$_qty'),
          IconButton(onPressed: () => setState(() => _qty++), icon: const Icon(Icons.add)),
        ]),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.event),
          title: Text(_date == null ? t.date : MaterialLocalizations.of(context).formatMediumDate(_date!)),
          onTap: () async {
            final d = await showDatePicker(
                context: context, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 60)));
            if (d != null) setState(() => _date = d);
          },
        ),
        DropdownButtonFormField<String>(
          initialValue: _slot,
          decoration: InputDecoration(labelText: t.timeSlot),
          items: const ['09:00-12:00', '12:00-15:00', '15:00-18:00', '18:00-21:00']
              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
              .toList(),
          onChanged: (v) => setState(() => _slot = v!),
        ),
        AsyncView(
          value: addresses,
          builder: (list) => DropdownButtonFormField<String>(
            initialValue: _address,
            decoration: InputDecoration(labelText: t.address),
            items: [for (final a in list) DropdownMenuItem(value: '${a['name']}', child: Text('${a['address_line1']}, ${a['city']}'))],
            onChanged: (v) => setState(() => _address = v),
          ),
        ),
        TextField(controller: _vehicle, decoration: InputDecoration(labelText: t.vehicle)),
        TextField(controller: _notes, decoration: InputDecoration(labelText: t.notes), maxLines: 3),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: Text(t.submit),
        ),
      ]),
    );
  }

  Future<void> _submit() async {
    if (_address == null || _date == null) return showSnack(context, context.t.selectAddress);
    setState(() => _busy = true);
    final vehicle = _vehicle.text.split('/').map((e) => e.trim()).toList();
    final ok = await guard(context, () => ref.read(servicesRepositoryProvider).request({
          'service_type': _type,
          'idempotency_key': _key,
          'scheduled_date': _date!.toIso8601String().substring(0, 10),
          'scheduled_slot': _slot,
          'tire_specification': _sku.text.trim().isEmpty ? null : _sku.text.trim(),
          'quantity': _qty,
          'service_address': _address,
          'vehicle_make': vehicle.isNotEmpty ? vehicle[0] : null,
          'vehicle_model': vehicle.length > 1 ? vehicle[1] : null,
          'plate_number': vehicle.length > 2 ? vehicle[2] : null,
          'customer_notes': _notes.text,
        }));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      ref.invalidate(servicesListProvider);
      context.go('/services');
    }
  }
}

class ReturnRequestPage extends ConsumerStatefulWidget {
  const ReturnRequestPage({super.key, required this.order});
  final Map<String, dynamic> order;

  @override
  ConsumerState<ReturnRequestPage> createState() => _ReturnRequestPageState();
}

class _ReturnRequestPageState extends ConsumerState<ReturnRequestPage> {
  final _key = const Uuid().v4();
  String _reason = 'Defective';
  final _details = TextEditingController();
  late final Map<String, int> _qty = {
    for (final i in (widget.order['items'] as List).cast<Map>()) '${i['item']}': 0,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final items = (widget.order['items'] as List).cast<Map>();
    return Scaffold(
      appBar: AppBar(title: Text(t.requestReturn)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        for (final i in items)
          ListTile(
            title: Text('${i['item_name'] ?? i['item']}'),
            trailing: DropdownButton<int>(
              value: _qty['${i['item']}'],
              items: [for (var n = 0; n <= (i['qty'] as num).toInt(); n++) DropdownMenuItem(value: n, child: Text('$n'))],
              onChanged: (v) => setState(() => _qty['${i['item']}'] = v ?? 0),
            ),
          ),
        DropdownButtonFormField<String>(
          initialValue: _reason,
          decoration: InputDecoration(labelText: t.returnReason),
          items: const ['Defective', 'Wrong Item', 'Wrong Size', 'Damaged in Transit', 'Changed Mind', 'Other']
              .map((r) => DropdownMenuItem(value: r, child: Text(r)))
              .toList(),
          onChanged: (v) => setState(() => _reason = v!),
        ),
        TextField(controller: _details, decoration: InputDecoration(labelText: t.notes), maxLines: 3),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () async {
            final lines = [for (final e in _qty.entries) if (e.value > 0) {'item': e.key, 'qty': e.value}];
            if (lines.isEmpty) return;
            final ok = await guard(context, () => ref.read(servicesRepositoryProvider).requestReturn({
                  'tirehub_order': widget.order['name'],
                  'items': lines,
                  'return_reason': _reason,
                  'reason_details': _details.text,
                  'collection_address': widget.order['delivery_address'],
                  'idempotency_key': _key,
                }));
            if (ok && context.mounted) {
              ref.invalidate(orderDetailProvider('${widget.order['name']}'));
              context.pop();
            }
          },
          child: Text(t.submit),
        ),
      ]),
    );
  }
}

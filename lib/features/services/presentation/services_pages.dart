import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/tire_art.dart';
import '../../orders/data/orders_repository.dart';
import '../../profile/data/profile_repository.dart';
import '../../tires/data/catalog_repository.dart';
import '../../tires/domain/tire.dart';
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
              ? ListView(children: [const SizedBox(height: 60), EmptyView(message: t.noServices, icon: Icons.build_outlined)])
              : ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 96), children: [
                  for (final s in rows)
                    Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Icon(_serviceIcon('${s['service_type']}'), color: context.colors.primary),
                            const SizedBox(width: 10),
                            Expanded(child: Text(context.label(s['service_type']), style: context.text.titleMedium)),
                            StatusChip('${s['status']}'),
                          ]),
                          const SizedBox(height: 8),
                          Text('${shortDate(s['scheduled_date'], context)}  ${s['scheduled_slot'] ?? ''}'.trim(), style: context.text.bodyLarge),
                          Text('${s['name']}', style: context.text.bodySmall),
                          if (s['status'] == 'Requested' || s['status'] == 'Scheduled')
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: TextButton(
                                style: TextButton.styleFrom(foregroundColor: context.colors.error),
                                onPressed: () async {
                                  final sure = await confirmDialog(context,
                                      title: t.cancelServiceQuestion, confirm: t.cancelService, cancel: t.keepIt, danger: true);
                                  if (!sure || !context.mounted) return;
                                  if (await guard(context, () => ref.read(servicesRepositoryProvider).cancel('${s['name']}'))) {
                                    ref.invalidate(servicesListProvider);
                                  }
                                },
                                child: Text(t.cancelService),
                              ),
                            ),
                        ]),
                      ),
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
  final _make = TextEditingController();
  final _model = TextEditingController();
  final _plate = TextEditingController();
  final _notes = TextEditingController();
  Tire? _tire;
  int _qty = 4;
  bool _busy = false;

  String? get _selectedAddress {
    final list = ref.read(addressesProvider).value ?? const [];
    if (list.any((a) => a['name'] == _address)) return _address;
    final main = list.where((a) => a['is_primary_address'] == 1).firstOrNull ?? list.firstOrNull;
    return main?['name'] as String?;
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
        context: context, initialDate: _date, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 60)));
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTire() async {
    final tire = await showModalBottomSheet<Tire>(
        context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => const _TirePicker());
    if (tire != null) setState(() => _tire = tire);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final addresses = ref.watch(addressesProvider);
    final enabled = (ref.watch(appConfigProvider).value ?? AppConfig.fallback).services;
    return Scaffold(
      appBar: AppBar(title: Text(t.requestService)),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final type in const ['Installation', 'Repair', 'Replacement'])
            if (enabled.contains(type) || _type == type)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Semantics(
                    selected: _type == type,
                    child: Material(
                      color: _type == type ? Road.lane : context.colors.surface,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => setState(() => _type = type),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
                          child: Column(children: [
                            Icon(_serviceIcon(type), size: 30, color: _type == type ? Road.ink : context.colors.onSurfaceVariant),
                            const SizedBox(height: 8),
                            Text(
                              switch (type) { 'Repair' => t.repair, 'Replacement' => t.replacement, _ => t.installation },
                              textAlign: TextAlign.center,
                              style: context.text.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: _type == type ? Road.ink : null),
                            ),
                          ]),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
        ]),
        const SizedBox(height: 16),
        Card(
          child: Column(children: [
            if (_type != 'Repair') ...[
              ListTile(
                leading: _tire == null ? const Icon(Icons.tire_repair) : const TireArt(size: 40),
                title: Text(_tire?.title ?? t.chooseTire),
                subtitle: _tire == null ? null : Text(_tire!.size),
                trailing: _tire == null
                    ? const Icon(Icons.chevron_right)
                    : IconButton(
                        tooltip: MaterialLocalizations.of(context).clearButtonTooltip,
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _tire = null),
                      ),
                onTap: _pickTire,
              ),
              const Divider(),
            ],
            ListTile(
              title: Text(t.quantity),
              trailing: QtyStepper(value: _qty, onChanged: (v) => setState(() => _qty = v)),
            ),
          ]),
        ),
        SectionTitle(t.date),
        OutlinedButton.icon(
          icon: const Icon(Icons.event),
          label: Text(_date == null ? t.selectDate : MaterialLocalizations.of(context).formatMediumDate(_date!)),
          onPressed: _pickDate,
        ),
        SectionTitle(t.timeSlot),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final s in const ['09:00-12:00', '12:00-15:00', '15:00-18:00', '18:00-21:00'])
            ChoiceChip(
              label: Text(s, textDirection: TextDirection.ltr),
              showCheckmark: false,
              selected: _slot == s,
              onSelected: (_) => setState(() => _slot = s),
            ),
        ]),
        SectionTitle(t.address),
        Card(
          child: AsyncView(
            value: addresses,
            onRetry: () => ref.invalidate(addressesProvider),
            builder: (list) => Column(children: [
              RadioGroup<String>(
                groupValue: _selectedAddress,
                onChanged: (v) => setState(() => _address = v),
                child: Column(children: [
                  for (final a in list)
                    RadioListTile<String>(value: '${a['name']}', title: Text(isolate(a['address_line1'])), subtitle: Text('${a['city']}')),
                ]),
              ),
              ListTile(
                leading: Icon(Icons.add_location_alt_outlined, color: context.colors.primary),
                title: Text(t.addAddress, style: TextStyle(color: context.colors.primary)),
                onTap: () async {
                  await context.push('/addresses/new');
                  ref.invalidate(addressesProvider);
                },
              ),
            ]),
          ),
        ),
        SectionTitle(t.yourVehicle),
        Row(children: [
          Expanded(child: TextField(controller: _make, textInputAction: TextInputAction.next, decoration: InputDecoration(labelText: t.vehicleMake))),
          const SizedBox(width: 12),
          Expanded(child: TextField(controller: _model, textInputAction: TextInputAction.next, decoration: InputDecoration(labelText: t.vehicleModel))),
        ]),
        const SizedBox(height: 12),
        TextField(controller: _plate, decoration: InputDecoration(labelText: t.plateNumber)),
        const SizedBox(height: 12),
        TextField(controller: _notes, decoration: InputDecoration(labelText: t.notes, alignLabelWithHint: true), maxLines: 3),
      ]),
      bottomNavigationBar: BottomBar(child: BusyButton(busy: _busy, onPressed: _submit, label: t.requestService)),
    );
  }

  Future<void> _submit() async {
    // Missing date: open the calendar instead of only complaining about it.
    if (_date == null) await _pickDate();
    if (_date == null || !mounted) return;
    final address = _selectedAddress;
    if (address == null) return showSnack(context, context.t.selectAddress);
    String? filled(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    setState(() => _busy = true);
    final ok = await guard(context, () => ref.read(servicesRepositoryProvider).request({
          'service_type': _type,
          'idempotency_key': _key,
          'scheduled_date': _date!.toIso8601String().substring(0, 10),
          'scheduled_slot': _slot,
          'tire_specification': _type == 'Repair' ? null : _tire?.sku,
          'quantity': _qty,
          'service_address': address,
          'vehicle_make': filled(_make),
          'vehicle_model': filled(_model),
          'plate_number': filled(_plate),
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

IconData _serviceIcon(String type) => switch (type) {
      'Repair' => Icons.handyman_outlined,
      'Replacement' => Icons.swap_horiz,
      _ => Icons.build_circle_outlined,
    };

/// Search the catalog and tap a tire, instead of typing a product code.
class _TirePicker extends ConsumerStatefulWidget {
  const _TirePicker();

  @override
  ConsumerState<_TirePicker> createState() => _TirePickerState();
}

class _TirePickerState extends ConsumerState<_TirePicker> {
  SearchQuery _q = const SearchQuery();

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .75,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(hintText: t.searchTires, prefixIcon: const Icon(Icons.search)),
              onSubmitted: (v) => setState(() => _q = SearchQuery(text: v.trim().isEmpty ? null : v.trim())),
            ),
          ),
          Expanded(
            child: AsyncView(
              value: ref.watch(searchProvider(_q)),
              onRetry: () => ref.invalidate(searchProvider(_q)),
              builder: (list) => list.isEmpty
                  ? EmptyView(message: t.noResults, icon: Icons.search_off)
                  : ListView(children: [
                      for (final tire in list)
                        ListTile(
                          leading: const TireArt(size: 40),
                          title: Text(tire.title),
                          subtitle: Text(tire.marking),
                          onTap: () => Navigator.pop(context, tire),
                        ),
                    ]),
            ),
          ),
        ]),
      ),
    );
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
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
        SectionTitle(t.returnHowMany, padding: const EdgeInsets.fromLTRB(4, 8, 4, 10)),
        Card(
          child: Column(children: [
            for (final i in items)
              ListTile(
                title: Text('${i['item_name'] ?? i['item']}'),
                trailing: QtyStepper(
                  value: _qty['${i['item']}']!,
                  min: 0,
                  max: (i['qty'] as num).toInt(),
                  onChanged: (v) => setState(() => _qty['${i['item']}'] = v),
                ),
              ),
          ]),
        ),
        SectionTitle(t.returnReason),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final r in const ['Defective', 'Wrong Item', 'Wrong Size', 'Damaged in Transit', 'Changed Mind', 'Other'])
            ChoiceChip(
              label: Text(context.label(r)),
              showCheckmark: false,
              selected: _reason == r,
              onSelected: (_) => setState(() => _reason = r),
            ),
        ]),
        const SizedBox(height: 16),
        TextField(controller: _details, decoration: InputDecoration(labelText: t.notes, alignLabelWithHint: true), maxLines: 3),
      ]),
      bottomNavigationBar: BottomBar(child: BusyButton(busy: _busy, onPressed: _submit, label: t.requestReturn)),
    );
  }

  bool _busy = false;

  Future<void> _submit() async {
    final lines = [for (final e in _qty.entries) if (e.value > 0) {'item': e.key, 'qty': e.value}];
    if (lines.isEmpty) return showSnack(context, context.t.returnPickOne);
    setState(() => _busy = true);
    final ok = await guard(context, () => ref.read(servicesRepositoryProvider).requestReturn({
          'tirehub_order': widget.order['name'],
          'items': lines,
          'return_reason': _reason,
          'reason_details': _details.text,
          'collection_address': widget.order['delivery_address'],
          'idempotency_key': _key,
        }));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      ref.invalidate(orderDetailProvider('${widget.order['name']}'));
      context.pop();
    }
  }
}

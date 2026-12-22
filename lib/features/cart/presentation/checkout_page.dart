import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../core/auth/session.dart';
import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/widgets/common.dart';
import '../../orders/data/orders_repository.dart';
import '../../profile/data/profile_repository.dart';
import '../application/cart_controller.dart';
import '../../orders/presentation/checkout_launcher.dart';
import 'cart_page.dart';

class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({super.key});

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  // One key per checkout attempt: retries/double taps can never create two orders.
  final _idempotencyKey = const Uuid().v4();
  final _coupon = TextEditingController();
  String _delivery = 'Delivery';
  String _payment = 'cod';
  String? _address;
  bool _install = false;
  bool _busy = false;
  Map<String, dynamic>? _quote;
  Object? _quoteError;

  @override
  void initState() {
    super.initState();
    // Always use the latest payment options switched on in ERPNext.
    Future.microtask(() => ref.invalidate(appConfigProvider));
    _refreshQuote();
  }

  @override
  void dispose() {
    _coupon.dispose();
    super.dispose();
  }

  /// The chosen address, or the customer's main one until they choose.
  String? get _selectedAddress {
    final list = ref.read(addressesProvider).value ?? const [];
    if (list.any((a) => a['name'] == _address)) return _address;
    final main = list.where((a) => a['is_primary_address'] == 1).firstOrNull ?? list.firstOrNull;
    return main?['name'] as String?;
  }

  Future<void> _refreshQuote() async {
    try {
      final q = await ref.read(ordersRepositoryProvider).quote(
            ref.read(cartProvider.notifier).apiItems,
            deliveryMethod: _delivery,
            withInstallation: _install,
            coupon: _coupon.text.trim(),
          );
      if (mounted) setState(() => (_quote = q, _quoteError = null));
    } catch (e) {
      if (mounted) setState(() => _quoteError = e);
    }
  }

  Future<void> _place() async {
    final t = context.t;
    final address = _delivery == 'Delivery' ? _selectedAddress : null;
    if (_delivery == 'Delivery' && address == null) return showSnack(context, t.selectAddress);
    setState(() => _busy = true);
    try {
      final res = await ref.read(ordersRepositoryProvider).placeOrder(
            items: ref.read(cartProvider.notifier).apiItems,
            idempotencyKey: _idempotencyKey,
            paymentMethod: _payment,
            deliveryMethod: _delivery,
            address: address,
            withInstallation: _install,
            coupon: _coupon.text.trim(),
            expectedTotal: (_quote?['grand_total'] as num?)?.toDouble(),
          );
      ref.read(cartProvider.notifier).clear();
      ref.invalidate(ordersProvider);
      final payment = res['payment'] as Map?;
      if (!mounted) return;
      showSnack(context, t.orderPlaced('${res['order']}'));
      context.go('/orders/${res['order']}');
      if (payment?['type'] == 'instapay') {
        context.push('/orders/${res['order']}/instapay');
      } else if (payment?['checkout_url'] != null) {
        await openCheckout('${payment!['checkout_url']}', '${res['order']}');
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.code == 'PRICE_CHANGED') {
        setState(() => _quote = Map<String, dynamic>.from((e.details as Map)['quote'] as Map));
        showSnack(context, t.priceChanged);
      } else {
        showSnack(context, e.message);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final addresses = ref.watch(addressesProvider);
    final session = ref.watch(sessionProvider).value;
    final isCompany = session?.customer?['customer_type'] == 'Company';
    final config = ref.watch(appConfigProvider).value ?? AppConfig.fallback;
    final methods = config.paymentMethods.where((m) => m != 'credit' || isCompany).toList();
    if (!methods.contains(_payment) && methods.isNotEmpty) _payment = methods.first;
    final address = _selectedAddress;
    final total = _quote?['grand_total'] as num?;
    return Scaffold(
      appBar: AppBar(title: Text(t.checkout)),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
        if (session != null && !session.mobileVerified)
          Card(
            color: context.colors.errorContainer,
            child: ListTile(leading: const Icon(Icons.phonelink_lock), title: Text(t.verifyMobileFirst)),
          ),
        SectionTitle(t.deliveryMethod, padding: const EdgeInsets.fromLTRB(4, 8, 4, 10)),
        if (config.checkout('pickup'))
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: 'Delivery', label: Text(t.delivery), icon: const Icon(Icons.local_shipping_outlined)),
              ButtonSegment(value: 'Pickup', label: Text(t.pickup), icon: const Icon(Icons.storefront_outlined)),
            ],
            selected: {_delivery},
            onSelectionChanged: (s) {
              setState(() => _delivery = s.first);
              _refreshQuote();
            },
          ),
        if (_delivery == 'Delivery') ...[
          const SizedBox(height: 12),
          Card(
            child: AsyncView(
              value: addresses,
              onRetry: () => ref.invalidate(addressesProvider),
              builder: (list) => Column(children: [
                RadioGroup<String>(
                  groupValue: address,
                  onChanged: (v) => setState(() => _address = v),
                  child: Column(children: [
                    for (final a in list)
                      RadioListTile<String>(value: '${a['name']}', title: Text(isolate(a['address_line1'])), subtitle: Text('${a['city']}')),
                  ]),
                ),
                if (list.isNotEmpty) const Divider(),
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
        ],
        if (config.checkout('installation')) ...[
          const SizedBox(height: 12),
          Card(
            child: SwitchListTile(
              value: _install,
              secondary: const Icon(Icons.build_circle_outlined),
              title: Text(t.withInstallation),
              onChanged: (v) {
                setState(() => _install = v);
                _refreshQuote();
              },
            ),
          ),
        ],
        SectionTitle(t.paymentMethod),
        Card(
          child: RadioGroup<String>(
            groupValue: _payment,
            onChanged: (v) => setState(() => _payment = v ?? 'cod'),
            child: Column(children: [
              for (final (i, m) in methods.indexed) ...[
                if (i > 0) const Divider(),
                RadioListTile(
                  value: m,
                  secondary: Icon(switch (m) {
                    'card' => Icons.credit_card,
                    'instapay' => Icons.account_balance,
                    'credit' => Icons.business_center_outlined,
                    _ => Icons.payments_outlined,
                  }),
                  title: Text(switch (m) { 'card' => t.card, 'instapay' => t.instapay, 'credit' => t.credit, _ => t.cod }),
                ),
              ],
            ]),
          ),
        ),
        const SizedBox(height: 24),
        if (config.checkout('coupons'))
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _coupon,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _refreshQuote(),
                  decoration: InputDecoration(labelText: t.coupon, prefixIcon: const Icon(Icons.local_offer_outlined)),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(onPressed: _refreshQuote, child: Text(t.apply)),
            ]),
          ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              if (_quoteError != null)
                ErrorView(message: errorText(_quoteError!, context), onRetry: _refreshQuote)
              else if (_quote == null)
                const Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()),
              if (_quote != null) QuoteSummary(_quote!),
            ]),
          ),
        ),
      ]),
      bottomNavigationBar: BottomBar(
        child: BusyButton(
          busy: _busy,
          onPressed: _quote == null ? null : _place,
          label: total == null ? t.placeOrder : '${t.placeOrder}, ${money(total, _quote?['currency'] as String?, context)}',
        ),
      ),
    );
  }
}

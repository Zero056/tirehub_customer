import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/session.dart';
import '../../../core/l10n_ext/locale_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../orders/data/orders_repository.dart';
import '../data/profile_repository.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final profile = ref.watch(profileProvider);
    return Scaffold(
      appBar: AppBar(title: Text(t.profile)),
      body: AsyncView(
        value: profile,
        onRetry: () => ref.invalidate(profileProvider),
        builder: (p) {
          final company = p['company'] as Map?;
          Widget link(IconData icon, String label, VoidCallback onTap) => ListTile(
                leading: Icon(icon),
                title: Text(label),
                trailing: const Icon(Icons.chevron_right),
                onTap: onTap,
              );
          Widget group(List<Widget> rows) => Card(
                child: Column(children: [
                  for (final (i, r) in rows.indexed) ...[if (i > 0) const Divider(indent: 56), r],
                ]),
              );
          return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
            Card(
              color: Road.asphalt,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Road.lane,
                    foregroundColor: Road.ink,
                    child: Icon(p['customer_type'] == 'Company' ? Icons.business : Icons.person, size: 30),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${p['customer_name']}', style: context.text.titleLarge?.copyWith(color: Colors.white)),
                      const SizedBox(height: 2),
                      for (final line in [p['mobile_no'], p['email']])
                        if ('${line ?? ''}'.isNotEmpty)
                          Text('$line', style: context.text.bodyMedium?.copyWith(color: const Color(0xFFD3DCE2))),
                    ]),
                  ),
                ]),
              ),
            ),
            if (company != null) ...[
              SectionTitle(t.companyInfo),
              group([
                ListTile(
                  leading: const Icon(Icons.badge_outlined),
                  title: Text(t.commercialReg),
                  subtitle: Text('${company['commercial_registration_no'] ?? '—'}'),
                ),
                ListTile(
                  leading: const Icon(Icons.credit_score_outlined),
                  title: Text(t.creditStatus),
                  subtitle: Text(context.label(company['credit_status'] ?? 'None')),
                  trailing: (company['credit_status'] ?? 'None') == 'None'
                      ? TextButton(
                          onPressed: () async {
                            if (await guard(context, () => ref.read(profileRepositoryProvider).update({'request_credit_terms': 1}))) {
                              ref.invalidate(profileProvider);
                            }
                          },
                          child: Text(t.requestCredit),
                        )
                      : null,
                ),
              ]),
            ],
            SectionTitle(t.yourAccount),
            group([
              link(Icons.receipt_long_outlined, t.orders, () => context.go('/orders')),
              link(Icons.build_outlined, t.myServices, () => context.push('/services')),
              link(Icons.location_on_outlined, t.addresses, () => context.push('/addresses')),
              link(Icons.notifications_outlined, t.notifications, () => context.push('/notifications')),
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(t.language),
                trailing: SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: const [ButtonSegment(value: 'en', label: Text('English')), ButtonSegment(value: 'ar', label: Text('العربية'))],
                  selected: {Localizations.localeOf(context).languageCode},
                  onSelectionChanged: (s) {
                    ref.read(localeProvider.notifier).set(s.first);
                    guard(context, () => ref.read(profileRepositoryProvider).update({'preferred_language': s.first}));
                  },
                ),
              ),
            ]),
            SectionTitle(t.helpAndOffers),
            group([
              link(Icons.support_agent, t.support, () => context.push('/support')),
              link(Icons.local_offer_outlined, t.promotions, () => context.push('/promotions')),
            ]),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              icon: const Icon(Icons.logout),
              label: Text(t.logout),
              onPressed: () => ref.read(sessionProvider.notifier).logout(),
            ),
            const ZeroZoomMark(),
          ]);
        },
      ),
    );
  }
}

class AddressesPage extends ConsumerWidget {
  const AddressesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final list = ref.watch(addressesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(t.addresses)),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: Text(t.addAddress),
        onPressed: () async {
          await context.push('/addresses/new');
          ref.invalidate(addressesProvider);
        },
      ),
      body: AsyncView(
        value: list,
        onRetry: () => ref.invalidate(addressesProvider),
        builder: (rows) => rows.isEmpty
            ? EmptyView(message: t.noAddresses, icon: Icons.location_on_outlined)
            : ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 96), children: [
          for (final a in rows)
            Card(margin: const EdgeInsets.only(bottom: 10), child: ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: Text(isolate(a['address_line1'])),
              subtitle: Text('${a['city']}'),
              trailing: IconButton(
                tooltip: t.delete,
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final sure = await confirmDialog(context,
                      title: t.deleteAddressQuestion, body: '${a['address_line1']}', confirm: t.delete, cancel: t.keepIt, danger: true);
                  if (!sure || !context.mounted) return;
                  if (await guard(context, () => ref.read(profileRepositoryProvider).deleteAddress('${a['name']}'))) {
                    ref.invalidate(addressesProvider);
                  }
                },
              ),
            )),
        ]),
      ),
    );
  }
}

class AddressFormPage extends ConsumerStatefulWidget {
  const AddressFormPage({super.key});

  @override
  ConsumerState<AddressFormPage> createState() => _AddressFormPageState();
}

class _AddressFormPageState extends ConsumerState<AddressFormPage> {
  final _line1 = TextEditingController();
  final _city = TextEditingController();
  final _phone = TextEditingController();
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.addAddress)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        for (final (c, label, icon, type, hint) in [
          (_line1, t.line1, Icons.signpost_outlined, TextInputType.streetAddress, AutofillHints.streetAddressLine1),
          (_city, t.city, Icons.location_city_outlined, TextInputType.text, AutofillHints.addressCity),
          (_phone, t.mobile, Icons.phone_outlined, TextInputType.phone, AutofillHints.telephoneNumberNational),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: TextField(
              controller: c,
              keyboardType: type,
              autofillHints: [hint],
              textInputAction: TextInputAction.next,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
            ),
          ),
      ]),
      bottomNavigationBar: BottomBar(
        child: BusyButton(
          busy: _busy,
          label: t.save,
          onPressed: _line1.text.trim().isEmpty || _city.text.trim().isEmpty ? null : _save,
        ),
      ),
    );
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final ok = await guard(context, () => ref.read(profileRepositoryProvider).saveAddress({
          'address_line1': _line1.text.trim(),
          'city': _city.text.trim(),
          'phone': _phone.text.trim(),
        }));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) context.pop();
  }
}

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final list = ref.watch(notificationsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(t.notifications), actions: [
        IconButton(
          tooltip: t.markAllRead,
          icon: const Icon(Icons.done_all),
          onPressed: () async {
            if (await guard(context, () => ref.read(profileRepositoryProvider).markAllRead())) {
              ref.invalidate(notificationsProvider);
            }
          },
        ),
      ]),
      body: AsyncView(
        value: list,
        onRetry: () => ref.invalidate(notificationsProvider),
        builder: (rows) => rows.isEmpty
            ? EmptyView(message: t.noNotifications, icon: Icons.notifications_none)
            : ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
                for (final n in rows)
                  Card(margin: const EdgeInsets.only(bottom: 8), child: ListTile(
                    leading: Badge(
                      isLabelVisible: n['is_read'] != 1,
                      child: Icon(n['is_read'] == 1 ? Icons.notifications_none : Icons.notifications_active_outlined),
                    ),
                    title: Text('${n['title']}'),
                    subtitle: Text('${n['body'] ?? ''}'),
                    onTap: n['reference_doctype'] == 'TireHub Order' ? () => context.push('/orders/${n['reference_name']}') : null,
                  )),
              ]),
      ),
    );
  }
}

class PromotionsPage extends ConsumerWidget {
  const PromotionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final list = ref.watch(promotionsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(t.promotions)),
      body: AsyncView(
        value: list,
        onRetry: () => ref.invalidate(promotionsProvider),
        builder: (rows) => rows.isEmpty
            ? EmptyView(message: t.noPromotions, icon: Icons.local_offer_outlined)
            : ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
          for (final p in rows)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: Icon(Icons.local_offer, color: context.colors.tertiary),
                title: Text('${p['title']}'),
                subtitle: Text([
                  if (p['description'] != null) '${p['description']}',
                  if (p['requires_coupon'] == 1) t.coupon,
                  '→ ${shortDate(p['end_date'], context)}',
                ].join('\n')),
                isThreeLine: true,
              ),
            ),
        ]),
      ),
    );
  }
}

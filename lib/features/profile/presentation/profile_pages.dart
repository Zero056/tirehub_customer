import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/session.dart';
import '../../../core/l10n_ext/locale_controller.dart';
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
          return ListView(children: [
            ListTile(
              leading: CircleAvatar(child: Icon(p['customer_type'] == 'Company' ? Icons.business : Icons.person)),
              title: Text('${p['customer_name']}'),
              subtitle: Text('${p['mobile_no']}\n${p['email'] ?? ''}'),
              isThreeLine: true,
            ),
            if (company != null) ...[
              ListTile(title: Text(t.companyInfo), subtitle: Text('CR: ${company['commercial_registration_no'] ?? '—'}')),
              ListTile(
                title: Text(t.creditStatus),
                subtitle: Text('${company['credit_status'] ?? 'None'}'),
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
            ],
            const Divider(),
            ListTile(leading: const Icon(Icons.location_on_outlined), title: Text(t.addresses), onTap: () => context.push('/addresses')),
            ListTile(leading: const Icon(Icons.receipt_long_outlined), title: Text(t.orders), onTap: () => context.go('/orders')),
            ListTile(leading: const Icon(Icons.build_outlined), title: Text(t.myServices), onTap: () => context.push('/services')),
            ListTile(leading: const Icon(Icons.local_offer_outlined), title: Text(t.promotions), onTap: () => context.push('/promotions')),
            ListTile(leading: const Icon(Icons.notifications_outlined), title: Text(t.notifications), onTap: () => context.push('/notifications')),
            ListTile(leading: const Icon(Icons.support_agent), title: Text(t.support), onTap: () => context.push('/support')),
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(t.language),
              trailing: SegmentedButton<String>(
                segments: const [ButtonSegment(value: 'en', label: Text('EN')), ButtonSegment(value: 'ar', label: Text('ع'))],
                selected: {Localizations.localeOf(context).languageCode},
                onSelectionChanged: (s) {
                  ref.read(localeProvider.notifier).set(s.first);
                  guard(context, () => ref.read(profileRepositoryProvider).update({'preferred_language': s.first}));
                },
              ),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: Text(t.logout),
              onTap: () => ref.read(sessionProvider.notifier).logout(),
            ),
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
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          await context.push('/addresses/new');
          ref.invalidate(addressesProvider);
        },
      ),
      body: AsyncView(
        value: list,
        onRetry: () => ref.invalidate(addressesProvider),
        builder: (rows) => ListView(children: [
          for (final a in rows)
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: Text('${a['address_line1']}'),
              subtitle: Text('${a['city']}'),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  if (await guard(context, () => ref.read(profileRepositoryProvider).deleteAddress('${a['name']}'))) {
                    ref.invalidate(addressesProvider);
                  }
                },
              ),
            ),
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

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.addAddress)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(controller: _line1, decoration: InputDecoration(labelText: t.line1)),
        TextField(controller: _city, decoration: InputDecoration(labelText: t.city)),
        TextField(controller: _phone, decoration: InputDecoration(labelText: t.mobile), keyboardType: TextInputType.phone),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () async {
            final ok = await guard(context, () => ref.read(profileRepositoryProvider).saveAddress({
                  'address_line1': _line1.text.trim(),
                  'city': _city.text.trim(),
                  'phone': _phone.text.trim(),
                }));
            if (ok && context.mounted) context.pop();
          },
          child: Text(t.save),
        ),
      ]),
    );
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
          icon: const Icon(Icons.done_all),
          onPressed: () async {
            await ref.read(profileRepositoryProvider).markAllRead();
            ref.invalidate(notificationsProvider);
          },
        ),
      ]),
      body: AsyncView(
        value: list,
        onRetry: () => ref.invalidate(notificationsProvider),
        builder: (rows) => rows.isEmpty
            ? EmptyView(message: t.noNotifications)
            : ListView(children: [
                for (final n in rows)
                  ListTile(
                    leading: Icon(n['is_read'] == 1 ? Icons.notifications_none : Icons.notifications_active),
                    title: Text('${n['title']}'),
                    subtitle: Text('${n['body'] ?? ''}'),
                    onTap: n['reference_doctype'] == 'TireHub Order' ? () => context.push('/orders/${n['reference_name']}') : null,
                  ),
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
        builder: (rows) => ListView(children: [
          for (final p in rows)
            Card(
              margin: const EdgeInsets.all(12),
              child: ListTile(
                leading: const Icon(Icons.local_offer),
                title: Text('${p['title']}'),
                subtitle: Text([
                  if (p['description'] != null) '${p['description']}',
                  if (p['requires_coupon'] == 1) t.coupon,
                  '→ ${p['end_date']}',
                ].join('\n')),
                isThreeLine: true,
              ),
            ),
        ]),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/app_config.dart';
import '../../../core/widgets/common.dart';
import '../../chat/data/chat_repository.dart';

final ticketsProvider = FutureProvider.autoDispose((ref) => ref.read(chatRepositoryProvider).myTickets());

/// Support: contact options + the customer's tickets (standard ERPNext Issues on the server).
class SupportPage extends ConsumerWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final config = ref.watch(appConfigProvider).value ?? AppConfig.fallback;
    final support = config.support;
    final tickets = ref.watch(ticketsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(t.support)),
      floatingActionButton: config.supportTickets
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add_comment_outlined),
              label: Text(t.newTicket),
              onPressed: () async {
                await context.push('/support/new');
                ref.invalidate(ticketsProvider);
              },
            )
          : null,
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(ticketsProvider.future),
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 0), children: [
          Card(child: Column(children: [
          if (support['hours'] != null) ListTile(leading: const Icon(Icons.schedule), title: Text('${support['hours']}')),
          if (support['phone'] != null)
            ListTile(
              leading: const Icon(Icons.call),
              title: Text(t.callSupport),
              subtitle: Text('${support['phone']}'),
              onTap: () => launchUrl(Uri(scheme: 'tel', path: '${support['phone']}')),
            ),
          if (support['whatsapp'] != null)
            ListTile(
              leading: const Icon(Icons.chat_outlined),
              title: const Text('WhatsApp'),
              subtitle: Text('${support['whatsapp']}'),
              onTap: () => launchUrl(Uri.parse('https://wa.me/${'${support['whatsapp']}'.replaceAll(RegExp(r'[^0-9]'), '')}'),
                  mode: LaunchMode.externalApplication),
            ),
          if (support['email'] != null)
            ListTile(
              leading: const Icon(Icons.email_outlined),
              title: Text(t.emailSupport),
              subtitle: Text('${support['email']}'),
              onTap: () => launchUrl(Uri(scheme: 'mailto', path: '${support['email']}')),
            ),
          ])),
          if (config.supportTickets) ...[
            SectionTitle(t.tickets, padding: const EdgeInsets.fromLTRB(4, 16, 4, 10)),
            AsyncView(
              value: tickets,
              onRetry: () => ref.invalidate(ticketsProvider),
              builder: (rows) => rows.isEmpty
                  ? Padding(padding: const EdgeInsets.all(24), child: EmptyView(message: t.noTickets, icon: Icons.support_agent))
                  : Column(children: [
                      for (final c in rows)
                        Card(margin: const EdgeInsets.only(bottom: 8), child: ListTile(
                          leading: Badge(
                            isLabelVisible: (c['unread'] ?? 0) > 0,
                            label: Text('${c['unread']}'),
                            child: const Icon(Icons.support_agent),
                          ),
                          title: Text('${c['subject']}'),
                          subtitle: Text('${c['last_message'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis),
                          trailing: StatusChip('${c['status']}'),
                          onTap: () async {
                            await context.push('/chat/${c['name']}');
                            ref.invalidate(ticketsProvider);
                          },
                        )),
                    ]),
            ),
          ],
          const SizedBox(height: 80),
        ]),
      ),
    );
  }
}

class NewTicketPage extends ConsumerStatefulWidget {
  const NewTicketPage({super.key, this.order});
  final String? order;

  @override
  ConsumerState<NewTicketPage> createState() => _NewTicketPageState();
}

class _NewTicketPageState extends ConsumerState<NewTicketPage> {
  final _subject = TextEditingController();
  final _description = TextEditingController();
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.newTicket)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (widget.order != null) ListTile(leading: const Icon(Icons.receipt_long), title: Text(widget.order!)),
        TextField(controller: _subject, maxLength: 140, onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: t.subject, counterText: '')),
        const SizedBox(height: 14),
        TextField(controller: _description, maxLines: 6, maxLength: 2000, onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: t.description, alignLabelWithHint: true)),
      ]),
      bottomNavigationBar: BottomBar(
        child: BusyButton(
          busy: _busy,
          label: t.submit,
          onPressed: _subject.text.trim().isEmpty || _description.text.trim().isEmpty
              ? null
              : () async {
                  setState(() => _busy = true);
                  Map<String, dynamic>? res;
                  await guard(context, () async {
                    res = await ref.read(chatRepositoryProvider).createTicket(
                        _subject.text.trim(), _description.text.trim(), order: widget.order);
                  });
                  if (!context.mounted) return;
                  setState(() => _busy = false);
                  if (res != null) context.pushReplacement('/chat/${res!['conversation']}');
                },
        ),
      ),
    );
  }
}

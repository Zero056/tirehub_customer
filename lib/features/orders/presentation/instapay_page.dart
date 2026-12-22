import 'dart:convert';

import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/env.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../data/orders_repository.dart';

/// InstaPay (Egypt): show where to transfer, then send the transfer reference for confirmation.
class InstaPayPage extends ConsumerStatefulWidget {
  const InstaPayPage({super.key, required this.order});
  final String order;

  @override
  ConsumerState<InstaPayPage> createState() => _InstaPayPageState();
}

class _InstaPayPageState extends ConsumerState<InstaPayPage> {
  final _reference = TextEditingController();
  final _note = TextEditingController();
  String? _receipt;
  bool _busy = false;

  Future<void> _pickReceipt() async {
    final img = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 75);
    if (img == null) return;
    final b64 = base64Encode(await img.readAsBytes());
    if (mounted) setState(() => _receipt = b64);
  }

  Future<void> _submit() async {
    if (_reference.text.trim().length < 4) return showSnack(context, context.t.referenceTooShort);
    setState(() => _busy = true);
    final ok = await guard(context, () => ref.read(apiClientProvider).post('orders.submit_instapay', body: {
          'name': widget.order,
          'reference': _reference.text.trim(),
          'note': _note.text.trim().isEmpty ? null : _note.text.trim(),
          'proof': _receipt,
        }));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) ref.invalidate(orderDetailProvider(widget.order));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final detail = ref.watch(orderDetailProvider(widget.order));
    final payment = detail.value?['payment'] as Map?;
    final canSubmit = payment?['type'] == 'instapay' && payment?['status'] != 'Awaiting Confirmation';
    return Scaffold(
      appBar: AppBar(title: Text(t.instapayTitle)),
      body: AsyncView(
        value: detail,
        onRetry: () => ref.invalidate(orderDetailProvider(widget.order)),
        builder: (o) {
          final p = o['payment'] as Map?;
          if (p == null || p['type'] != 'instapay') {
            return EmptyView(message: context.label(o['status']), icon: Icons.check_circle_outline);
          }
          if (p['status'] == 'Awaiting Confirmation') {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: EmptyView(message: t.awaitingConfirmation, icon: Icons.hourglass_top),
            );
          }
          Widget copyRow(String label, String? value) => value == null || value.isEmpty
              ? const SizedBox.shrink()
              : ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(label),
                  subtitle: SelectableText(value, style: Theme.of(context).textTheme.titleMedium),
                  trailing: IconButton(
                    icon: const Icon(Icons.copy),
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: value));
                      if (context.mounted) showSnack(context, t.copied);
                    },
                  ),
                );
          return ListView(padding: const EdgeInsets.all(16), children: [
            Card(
              color: context.colors.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(children: [
                  Text(t.instapayAmount),
                  Text(money(p['amount'] as num?, p['currency'] as String?, context),
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                ]),
              ),
            ),
            const SizedBox(height: 8),
            for (final (i, step) in [t.instapayStep1, t.instapayStep2, t.instapayStep3, t.instapayStep4].indexed)
              ListTile(dense: true, contentPadding: EdgeInsets.zero, leading: CircleAvatar(radius: 14, backgroundColor: Road.asphalt, foregroundColor: Colors.white, child: Text('${i + 1}')), title: Text(step)),
            copyRow(t.instapayAddress, p['instapay_address'] as String?),
            copyRow(t.instapayMobile, p['instapay_mobile'] as String?),
            if ((p['account_name'] ?? '').toString().isNotEmpty)
              ListTile(contentPadding: EdgeInsets.zero, title: Text(t.instapayName), subtitle: Text('${p['account_name']}')),
            copyRow(t.orderNumber, '${p['reference']}'),
            if (p['qr_image'] != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Center(child: Image.network(Env.imageUrl('${p['qr_image']}'), height: 200)),
              ),
            Text(t.instapayDeadline((p['timeout_hours'] as num? ?? 24).toInt()), style: Theme.of(context).textTheme.bodySmall),
            const Divider(height: 32),
            TextField(controller: _reference, decoration: InputDecoration(labelText: t.transferReference)),
            const SizedBox(height: 12),
            TextField(controller: _note, decoration: InputDecoration(labelText: t.transferNote)),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: Icon(_receipt == null ? Icons.receipt_long_outlined : Icons.check_circle),
              label: Text(_receipt == null ? t.addReceipt : t.receiptAdded),
              onPressed: _pickReceipt,
            ),
          ]);
        },
      ),
      bottomNavigationBar: canSubmit ? BottomBar(child: BusyButton(busy: _busy, onPressed: _submit, label: t.iHaveTransferred)) : null,
    );
  }
}

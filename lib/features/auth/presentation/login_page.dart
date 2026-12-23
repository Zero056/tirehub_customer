import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/session.dart';
import '../../../core/widgets/auth_header.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/server_sheet.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _pw = TextEditingController();
  bool _busy = false;

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() => _busy = true);
    await guard(context, () => ref.read(sessionProvider.notifier).login(_id.text.trim(), _pw.text));
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      body: ListView(padding: EdgeInsets.zero, children: [
        AuthHeader(title: t.appTitle, subtitle: t.welcome),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
          child: Form(
            key: _form,
            child: AutofillGroup(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                TextFormField(
                  controller: _id,
                  decoration: InputDecoration(labelText: t.identifier, prefixIcon: const Icon(Icons.person_outline)),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.username],
                  validator: (v) => (v ?? '').trim().isEmpty ? t.required : null,
                ),
                const SizedBox(height: 14),
                PasswordField(
                  controller: _pw,
                  label: t.password,
                  autofillHints: const [AutofillHints.password],
                  validator: (v) => (v ?? '').isEmpty ? t.required : null,
                  onSubmitted: _submit,
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(onPressed: () => context.push('/forgot'), child: Text(t.forgotPassword)),
                ),
                const SizedBox(height: 4),
                BusyButton(busy: _busy, onPressed: _submit, label: t.login),
                const SizedBox(height: 28),
                Text(t.newHere, textAlign: TextAlign.center, style: context.text.bodyMedium),
                const SizedBox(height: 8),
                OutlinedButton(onPressed: () => context.push('/register'), child: Text(t.register)),
                const ServerLink(),
                const ZeroZoomMark(),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/session.dart';
import '../../../core/widgets/common.dart';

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
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    await guard(context, () => ref.read(sessionProvider.notifier).login(_id.text.trim(), _pw.text));
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _form,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Icon(Icons.tire_repair, size: 64, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 8),
                Text(t.appTitle, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
                Text(t.welcome, textAlign: TextAlign.center),
                const SizedBox(height: 32),
                TextFormField(
                  controller: _id,
                  decoration: InputDecoration(labelText: t.identifier, prefixIcon: const Icon(Icons.person)),
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => (v ?? '').trim().isEmpty ? t.identifier : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _pw,
                  obscureText: true,
                  decoration: InputDecoration(labelText: t.password, prefixIcon: const Icon(Icons.lock)),
                  validator: (v) => (v ?? '').isEmpty ? t.password : null,
                  onFieldSubmitted: (_) => _submit(),
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(onPressed: () => context.push('/forgot'), child: Text(t.forgotPassword)),
                ),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  child: _busy ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Text(t.login),
                ),
                const SizedBox(height: 8),
                OutlinedButton(onPressed: () => context.push('/register'), child: Text(t.register)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

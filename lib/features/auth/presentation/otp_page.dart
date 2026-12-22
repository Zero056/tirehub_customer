import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/session.dart';
import '../../../core/widgets/common.dart';
import '../data/auth_repository.dart';

/// OTP entry for registration, passwordless login, or password reset.
class OtpPage extends ConsumerStatefulWidget {
  const OtpPage({super.key, required this.identifier, required this.purpose});
  final String identifier;
  final String purpose;

  @override
  ConsumerState<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends ConsumerState<OtpPage> {
  final _code = TextEditingController();
  final _newPw = TextEditingController();
  bool _busy = false;

  Future<void> _verify() async {
    if (_busy || _code.text.trim().length < 6) return;
    setState(() => _busy = true);
    await guard(context, () async {
      final repo = ref.read(authRepositoryProvider);
      final data = await repo.verifyOtp(widget.identifier, _code.text.trim(), widget.purpose);
      if (widget.purpose == 'reset_password') {
        await repo.resetPassword(data['reset_token'] as String, _newPw.text);
        if (mounted) context.go('/login');
      } else {
        await ref.read(sessionProvider.notifier).acceptOtpLogin(data);
      }
    });
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.otpTitle)),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        Text(t.otpSent(widget.identifier), style: context.text.bodyLarge),
        const SizedBox(height: 24),
        TextField(
          controller: _code,
          autofocus: true,
          // Signing in needs nothing but the code, so the sixth digit submits it.
          onChanged: (v) {
            setState(() {});
            if (v.trim().length == 6 && widget.purpose != 'reset_password') _verify();
          },
          decoration: const InputDecoration(counterText: ''),
          keyboardType: TextInputType.number,
          maxLength: 6,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 32, letterSpacing: 14, fontWeight: FontWeight.w800),
          autofillHints: const [AutofillHints.oneTimeCode],
        ),
        if (widget.purpose == 'reset_password')
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: PasswordField(controller: _newPw, label: t.newPassword, onSubmitted: _verify),
          ),
        const SizedBox(height: 24),
        BusyButton(busy: _busy, onPressed: _code.text.trim().length < 6 ? null : _verify, label: t.verify),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => guard(context, () => ref.read(authRepositoryProvider).requestOtp(widget.identifier, widget.purpose)),
          child: Text(t.resend),
        ),
      ]),
    );
  }
}

class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _id = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.resetPassword)),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        TextField(
          controller: _id,
          autofocus: true,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(labelText: t.identifier, prefixIcon: const Icon(Icons.person_outline)),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () async {
            final id = _id.text.trim();
            if (id.isEmpty) return;
            final ok = await guard(context, () => ref.read(authRepositoryProvider).requestOtp(id, 'reset_password'));
            if (ok && context.mounted) context.push('/otp', extra: {'identifier': id, 'purpose': 'reset_password'});
          },
          child: Text(t.sendCode),
        ),
      ]),
    );
  }
}

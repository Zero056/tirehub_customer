import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/common.dart';
import '../data/auth_repository.dart';

/// Launch country; configurable per build for future markets.
const kCountry = String.fromEnvironment('COUNTRY', defaultValue: 'Egypt');

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _form = GlobalKey<FormState>();
  final _c = {for (final k in ['name', 'mobile', 'email', 'pw', 'company', 'cr', 'tax']) k: TextEditingController()};
  String _type = 'Individual';
  bool _busy = false;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final mobile = _c['mobile']!.text.trim();
    final ok = await guard(context, () async {
      await ref.read(authRepositoryProvider).register(
            fullName: _c['name']!.text.trim(),
            mobile: mobile,
            password: _c['pw']!.text,
            country: kCountry,
            customerType: _type,
            email: _c['email']!.text.trim().isEmpty ? null : _c['email']!.text.trim(),
            companyName: _type == 'Company' ? _c['company']!.text.trim() : null,
            commercialRegistrationNo: _type == 'Company' ? _c['cr']!.text.trim() : null,
            taxRegistrationNo: _type == 'Company' ? _c['tax']!.text.trim() : null,
            language: Localizations.localeOf(context).languageCode,
          );
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) context.push('/otp', extra: {'identifier': mobile, 'purpose': 'register'});
  }

  String? _required(String? v) => (v ?? '').trim().isEmpty ? context.t.required : null;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    Widget field(String key, String label, {TextInputType? type, IconData? icon, Iterable<String>? hints, String? Function(String?)? validator}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: TextFormField(
            controller: _c[key],
            textInputAction: TextInputAction.next,
            autofillHints: hints,
            keyboardType: type,
            decoration: InputDecoration(labelText: label, prefixIcon: icon == null ? null : Icon(icon)),
            validator: validator,
          ),
        );
    return Scaffold(
      appBar: AppBar(title: Text(t.register)),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(20), children: [
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'Individual', label: Text(t.individual), icon: const Icon(Icons.person)),
              ButtonSegment(value: 'Company', label: Text(t.company), icon: const Icon(Icons.business)),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
          const SizedBox(height: 16),
          field('name', t.fullName, icon: Icons.person_outline, hints: const [AutofillHints.name], validator: _required),
          field('mobile', t.mobile, icon: Icons.phone_outlined, hints: const [AutofillHints.telephoneNumberNational], type: TextInputType.phone, validator: _required),
          field('email', t.email, icon: Icons.mail_outline, hints: const [AutofillHints.email], type: TextInputType.emailAddress),
          PasswordField(
            controller: _c['pw']!,
            label: t.password,
            autofillHints: const [AutofillHints.newPassword],
            validator: (v) => (v ?? '').length < 8 ? t.passwordHint : null,
          ),
          const SizedBox(height: 14),
          if (_type == 'Company') ...[
            field('company', t.companyName, validator: _required),
            field('cr', t.commercialReg, validator: _required),
            field('tax', t.taxReg),
          ],
          const SizedBox(height: 8),
          BusyButton(busy: _busy, onPressed: _submit, label: t.register),
        ]),
      ),
    );
  }
}

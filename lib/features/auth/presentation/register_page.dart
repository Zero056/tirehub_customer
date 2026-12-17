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

  String? _required(String? v) => (v ?? '').trim().isEmpty ? '•' : null;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    Widget field(String key, String label, {bool obscure = false, TextInputType? type, String? Function(String?)? validator}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TextFormField(
            controller: _c[key],
            obscureText: obscure,
            keyboardType: type,
            decoration: InputDecoration(labelText: label),
            validator: validator,
          ),
        );
    return Scaffold(
      appBar: AppBar(title: Text(t.register)),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'Individual', label: Text(t.individual), icon: const Icon(Icons.person)),
              ButtonSegment(value: 'Company', label: Text(t.company), icon: const Icon(Icons.business)),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
          const SizedBox(height: 16),
          field('name', t.fullName, validator: _required),
          field('mobile', t.mobile, type: TextInputType.phone, validator: _required),
          field('email', t.email, type: TextInputType.emailAddress),
          field('pw', t.password, obscure: true, validator: (v) => (v ?? '').length < 8 ? '≥ 8' : null),
          if (_type == 'Company') ...[
            field('company', t.companyName, validator: _required),
            field('cr', t.commercialReg, validator: _required),
            field('tax', t.taxReg),
          ],
          FilledButton(onPressed: _busy ? null : _submit, child: Text(t.register)),
        ]),
      ),
    );
  }
}

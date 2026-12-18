import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../heritage/core/theme.dart' as h;
import '../heritage/shared/common.dart' as hc;
import '../heritage/shared/motifs.dart' as hm;
import 'auth_view_model.dart';

final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? _validateEmail(String? v) {
  final s = v?.trim() ?? '';
  if (s.isEmpty) return 'Email wajib diisi';
  if (!_emailRe.hasMatch(s)) return 'Format email tidak valid';
  return null;
}

String? _validatePassword(String? v) {
  if (v == null || v.isEmpty) return 'Kata sandi wajib diisi';
  if (v.length < 6) return 'Minimal 6 karakter';
  return null;
}

void _afterAuth(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go('/');
  }
}

InputDecoration _dec(String label, {Widget? prefix, Widget? suffix}) {
  return InputDecoration(
    labelText: label,
    labelStyle: h.AppTheme.sans(
      size: 13,
      color: h.AppColors.darkGreen,
      weight: FontWeight.w500,
    ),
    prefixIcon: prefix,
    suffixIcon: suffix,
    filled: true,
    fillColor: h.AppColors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: h.AppColors.ivoryBorder),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: h.AppColors.ivoryBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: h.AppColors.emerald, width: 1.6),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: h.AppColors.danger),
    ),
  );
}

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: h.AppColors.warmIvory,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 20),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [h.AppColors.darkGreen, h.AppColors.emerald],
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            IconButton(
                              tooltip: 'Kembali',
                              onPressed: () => context.go('/'),
                              icon: const Icon(
                                Icons.arrow_back_rounded,
                                color: h.AppColors.warmIvory,
                              ),
                            ),
                            const Spacer(),
                          ],
                        ),
                        const hm.PinangMateCrest(size: 68, animated: true),
                        const SizedBox(height: 10),
                        Text(
                          'PinangMate',
                          style: h.AppTheme.serif(
                            size: 28,
                            color: h.AppColors.warmIvory,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Masuk atau daftar untuk menyimpan rencana dan favorit.',
                          textAlign: TextAlign.center,
                          style: h.AppTheme.sans(
                            size: 12,
                            color: h.AppColors.paleGold,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const hm.PucukRebungBorder(
                    height: 5,
                    flip: true,
                    innerColor: h.AppColors.warmIvory,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: TabBar(
                      onTap: (_) => context.read<AuthViewModel>().clearError(),
                      labelColor: h.AppColors.darkGreen,
                      unselectedLabelColor: h.AppColors.muted,
                      indicatorColor: h.AppColors.antiqueGold,
                      labelStyle: h.AppTheme.sans(
                        size: 13.5,
                        weight: FontWeight.w700,
                      ),
                      unselectedLabelStyle: h.AppTheme.sans(
                        size: 13.5,
                        weight: FontWeight.w500,
                      ),
                      tabs: const [Tab(text: 'Masuk'), Tab(text: 'Daftar')],
                    ),
                  ),
                  const Expanded(
                    child: TabBarView(
                      children: [_LoginForm(), _RegisterForm()],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                    child: TextButton(
                      onPressed: () => context.go('/'),
                      style: TextButton.styleFrom(
                        foregroundColor: h.AppColors.emerald,
                      ),
                      child: Text(
                        'Jelajahi dulu tanpa akun',
                        style: h.AppTheme.sans(
                          size: 13,
                          weight: FontWeight.w600,
                          color: h.AppColors.emerald,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm();

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _key = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hide = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_key.currentState!.validate()) return;
    final ok = await context
        .read<AuthViewModel>()
        .login(_email.text.trim(), _password.text);
    if (ok && mounted) _afterAuth(context);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
      children: [
        Form(
          key: _key,
          child: Column(
            children: [
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                textInputAction: TextInputAction.next,
                style: h.AppTheme.sans(size: 13.5, color: h.AppColors.ink),
                decoration: _dec(
                  'Email',
                  prefix: const Icon(
                    Icons.mail_outline,
                    color: h.AppColors.emerald,
                  ),
                ),
                validator: _validateEmail,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _password,
                obscureText: _hide,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                style: h.AppTheme.sans(size: 13.5, color: h.AppColors.ink),
                decoration: _dec(
                  'Kata sandi',
                  prefix: const Icon(
                    Icons.lock_outline,
                    color: h.AppColors.emerald,
                  ),
                  suffix: IconButton(
                    tooltip: _hide
                        ? 'Tampilkan kata sandi'
                        : 'Sembunyikan kata sandi',
                    icon: Icon(
                      _hide
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: h.AppColors.emerald,
                    ),
                    onPressed: () => setState(() => _hide = !_hide),
                  ),
                ),
                validator: _validatePassword,
              ),
            ],
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => _showResetDialog(context, _email.text),
            style: TextButton.styleFrom(
              foregroundColor: h.AppColors.emerald,
            ),
            child: Text(
              'Lupa kata sandi?',
              style: h.AppTheme.sans(
                size: 12.5,
                weight: FontWeight.w600,
                color: h.AppColors.emerald,
              ),
            ),
          ),
        ),
        if (vm.error != null) _ErrorBanner(vm.error!),
        const SizedBox(height: 6),
        hc.EmeraldButton(
          label: vm.loading ? 'Memproses…' : 'Masuk',
          icon: Icons.login_rounded,
          onPressed: vm.loading ? null : _submit,
        ),
      ],
    );
  }
}

class _RegisterForm extends StatefulWidget {
  const _RegisterForm();

  @override
  State<_RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<_RegisterForm> {
  final _key = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _hide = true;

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_key.currentState!.validate()) return;
    final ok = await context.read<AuthViewModel>().register(
          _nama.text.trim(),
          _email.text.trim(),
          _password.text,
        );
    if (ok && mounted) _afterAuth(context);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
      children: [
        Form(
          key: _key,
          child: Column(
            children: [
              TextFormField(
                controller: _nama,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
                textInputAction: TextInputAction.next,
                style: h.AppTheme.sans(size: 13.5, color: h.AppColors.ink),
                decoration: _dec(
                  'Nama',
                  prefix: const Icon(
                    Icons.person_outline,
                    color: h.AppColors.emerald,
                  ),
                ),
                validator: (v) => (v == null || v.trim().length < 2)
                    ? 'Nama minimal 2 huruf'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                textInputAction: TextInputAction.next,
                style: h.AppTheme.sans(size: 13.5, color: h.AppColors.ink),
                decoration: _dec(
                  'Email',
                  prefix: const Icon(
                    Icons.mail_outline,
                    color: h.AppColors.emerald,
                  ),
                ),
                validator: _validateEmail,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _password,
                obscureText: _hide,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.next,
                style: h.AppTheme.sans(size: 13.5, color: h.AppColors.ink),
                decoration: _dec(
                  'Kata sandi',
                  prefix: const Icon(
                    Icons.lock_outline,
                    color: h.AppColors.emerald,
                  ),
                  suffix: IconButton(
                    tooltip: _hide
                        ? 'Tampilkan kata sandi'
                        : 'Sembunyikan kata sandi',
                    icon: Icon(
                      _hide
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: h.AppColors.emerald,
                    ),
                    onPressed: () => setState(() => _hide = !_hide),
                  ),
                ),
                validator: _validatePassword,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _confirm,
                obscureText: _hide,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                style: h.AppTheme.sans(size: 13.5, color: h.AppColors.ink),
                decoration: _dec(
                  'Ulangi kata sandi',
                  prefix: const Icon(
                    Icons.lock_outline,
                    color: h.AppColors.emerald,
                  ),
                ),
                validator: (v) =>
                    v != _password.text ? 'Kata sandi tidak sama' : null,
              ),
            ],
          ),
        ),
        if (vm.error != null) _ErrorBanner(vm.error!),
        const SizedBox(height: 14),
        hc.EmeraldButton(
          label: vm.loading ? 'Memproses…' : 'Daftar',
          icon: Icons.person_add_alt_1_rounded,
          onPressed: vm.loading ? null : _submit,
        ),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: h.alphaColor(h.AppColors.danger, 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: h.alphaColor(h.AppColors.danger, 0.35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: h.AppColors.danger),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: h.AppTheme.sans(
                size: 12.5,
                color: h.AppColors.danger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _showResetDialog(BuildContext context, String initialEmail) async {
  final controller = TextEditingController(text: initialEmail.trim());
  final formKey = GlobalKey<FormState>();
  final vm = context.read<AuthViewModel>();
  final messenger = ScaffoldMessenger.of(context);

  final send = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: h.AppColors.warmIvory,
      title: Text(
        'Reset kata sandi',
        style: h.AppTheme.serif(
          size: 18,
          color: h.AppColors.darkGreen,
        ),
      ),
      content: Form(
        key: formKey,
        child: TextFormField(
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          style: h.AppTheme.sans(size: 13.5, color: h.AppColors.ink),
          decoration: _dec('Email'),
          validator: _validateEmail,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: h.AppColors.emerald,
            foregroundColor: h.AppColors.warmIvory,
          ),
          onPressed: () {
            if (formKey.currentState!.validate()) Navigator.pop(ctx, true);
          },
          child: const Text('Kirim'),
        ),
      ],
    ),
  );

  if (send != true) return;
  final ok = await vm.resetPassword(controller.text.trim());
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        ok
            ? 'Jika email terdaftar, tautan reset sudah dikirim.'
            : (vm.error ?? 'Gagal mengirim tautan reset.'),
      ),
    ),
  );
}
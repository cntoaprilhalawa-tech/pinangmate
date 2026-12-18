import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../data/store.dart';
import '../../shared/animations.dart';
import '../../shared/common.dart';
import '../../shared/motifs.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1900), () {
      if (!mounted) return;
      final PinangMateStore store = context.read<PinangMateStore>();
      if (!store.onboardingDone) {
        context.go('/onboarding');
      } else {
        context.go('/home');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const KenBurns(
            endScale: 1.12,
            child: AssetImageBox(
                path: 'assets/images/splash_bg.jpg', fit: BoxFit.cover),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  alphaColor(AppColors.deepNight, 0.32),
                  alphaColor(AppColors.darkGreen, 0.56),
                  alphaColor(AppColors.deepNight, 0.85),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 2),
                FadeSlideIn(
                  offset: Offset.zero,
                  scaleFrom: 0.4,
                  curve: Curves.easeOutBack,
                  duration: const Duration(milliseconds: 900),
                  child: const PulsingRings(
                    size: 98,
                    child: PinangMateCrest(size: 98, animated: true),
                  ),
                ),
                const SizedBox(height: 4),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 450),
                  duration: const Duration(milliseconds: 700),
                  offset: const Offset(0, 18),
                  child: ShimmerSweep(
                    period: const Duration(milliseconds: 2400),
                    child: Text(
                      'PinangMate',
                      style: AppTheme.serif(
                        size: 40,
                        weight: FontWeight.w700,
                        color: AppColors.warmIvory,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 750),
                  offset: const Offset(0, 14),
                  child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: alphaColor(AppColors.lightGold, 0.7)),
                    color: alphaColor(AppColors.deepNight, 0.4),
                  ),
                  child: Text(
                    'PESONA MELAYU · MODERN HERITAGE',
                    style: AppTheme.sans(
                      size: 11,
                      weight: FontWeight.w700,
                      color: AppColors.lightGold,
                      letterSpacing: 1.4,
                    ),
                  ),
                ),
                ),
                const Spacer(flex: 3),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 1000),
                  offset: Offset.zero,
                  child: const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppColors.lightGold),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 1100),
                  offset: const Offset(0, 10),
                  child: Text(
                    'Menjelajah Tanjungpinang & Kepulauan Riau',
                    style: AppTheme.sans(
                        size: 12.5,
                        color: alphaColor(AppColors.warmIvory, 0.82)),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  static const List<_SlideData> _slides = [
    _SlideData(
      image: 'assets/images/masjid_sultan_riau.jpg',
      eyebrow: 'WARISAN MELAYU',
      title: 'Jelajahi Sejarah & Cagar Budaya Kepri',
      body:
          'Temukan keagungan Masjid Raya Sultan Riau, Pulau Penyengat, hingga pesisir indah Bintan dalam satu genggaman.',
    ),
    _SlideData(
      image: 'assets/images/kuliner_melayu.jpg',
      eyebrow: 'CITARASA & AGENDA',
      title: 'Kuliner Autentik & Festival Budaya',
      body:
          'Cek jam buka otomatis, lokasi kuliner lokal khas Melayu, dan kalender event budaya yang sedang berlangsung.',
    ),
    _SlideData(
      image: 'assets/images/lagoi_bay.jpg',
      eyebrow: 'ITINERARY CERDAS',
      title: 'Rencanakan Liburan Sesuai Anggaran',
      body:
          'Susun jadwal harian otomatis dengan estimasi biaya penginapan dan aktivitas yang tersimpan rapi di perangkat Anda.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish({bool toLogin = false}) {
    context.read<PinangMateStore>().completeOnboarding();
    context.go(toLogin ? '/login' : '/home');
  }

  @override
  Widget build(BuildContext context) {
    final bool isLast = _page == _slides.length - 1;
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      body: SafeArea(
        child: Column(
          children: [
            const PucukRebungBorder(height: 4, flip: true),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                children: [
                  const PinangMateCrest(size: 36),
                  const SizedBox(width: 10),
                  Text('PinangMate', style: AppTheme.serif(size: 19)),
                  const Spacer(),
                  TextButton(
                    onPressed: () => _finish(toLogin: false),
                    child: const Text('Lewati'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, index) {
                  final _SlideData slide = _slides[index];
                  return AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      double delta = 0;
                      if (_controller.hasClients &&
                          _controller.position.haveDimensions) {
                        delta = ((_controller.page ?? index.toDouble()) - index)
                            .clamp(-1.0, 1.0);
                      }
                      final double abs = delta.abs();
                      return Opacity(
                        opacity: (1 - abs * 0.85).clamp(0.0, 1.0),
                        child: Transform.translate(
                          offset: Offset(-delta * 36, 0),
                          child: Transform.scale(
                              scale: 1 - abs * 0.06, child: child),
                        ),
                      );
                    },
                    child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                                color: AppColors.antiqueGold, width: 1.8),
                            boxShadow: [
                              BoxShadow(
                                color: alphaColor(AppColors.darkGreen, 0.14),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: AssetImageBox(
                            path: slide.image,
                            height: 290,
                            width: double.infinity,
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          slide.eyebrow,
                          style: AppTheme.sans(
                            size: 11.5,
                            weight: FontWeight.w700,
                            color: AppColors.antiqueGold,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          slide.title,
                          textAlign: TextAlign.center,
                          style: AppTheme.serif(
                              size: 25,
                              color: AppColors.darkGreen,
                              height: 1.22),
                        ),
                        const MalayArchDivider(verticalPadding: 14),
                        Text(
                          slide.body,
                          textAlign: TextAlign.center,
                          style: AppTheme.sans(
                              size: 14, color: AppColors.muted, height: 1.55),
                        ),
                      ],
                    ),
                  ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 22),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_slides.length, (i) {
                      final bool active = i == _page;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 8,
                        width: active ? 26 : 8,
                        decoration: BoxDecoration(
                          color: active
                              ? AppColors.emerald
                              : AppColors.ivoryBorder,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 18),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 320),
                      switchInCurve: Curves.easeOutCubic,
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.25),
                            end: Offset.zero,
                          ).animate(anim),
                          child: child,
                        ),
                      ),
                      child: Column(
                        key: ValueKey<bool>(isLast),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                  if (isLast) ...[
                    EmeraldButton(
                      label: 'Mulai Menjelajah',
                      icon: Icons.explore_rounded,
                      onPressed: () => _finish(toLogin: false),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => _finish(toLogin: true),
                        child: const Text('Masuk / Daftar Akun Demo'),
                      ),
                    ),
                  ] else
                    GoldButton(
                      label: 'Selanjutnya',
                      icon: Icons.arrow_forward_rounded,
                      onPressed: () {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                        );
                      },
                    ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlideData {
  final String image;
  final String eyebrow;
  final String title;
  final String body;

  const _SlideData({
    required this.image,
    required this.eyebrow,
    required this.title,
    required this.body,
  });
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final String email = _emailCtrl.text.trim();
    final bool asAdmin = email.toLowerCase().contains('admin');
    context.read<PinangMateStore>().login(email: email, asAdmin: asAdmin);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(
              'Berhasil masuk sebagai ${asAdmin ? "Admin Demo" : "Wisatawan Demo"}.')),
    );
    context.go('/home');
  }

  void _quickDemo({required bool asAdmin}) {
    context.read<PinangMateStore>().login(
          email: asAdmin ? 'admin@pinangmate.id' : 'siti.melayu@pinangmate.id',
          asAdmin: asAdmin,
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content:
              Text('Masuk mode demo: ${asAdmin ? "Admin" : "Wisatawan"}.')),
    );
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SongketBackground(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 56, 20, 28),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.darkGreen, AppColors.emerald],
                  ),
                ),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: () => context.go('/home'),
                        icon: const Icon(Icons.arrow_back_rounded,
                            color: AppColors.warmIvory),
                      ),
                    ),
                    FadeSlideIn(
                      offset: Offset.zero,
                      scaleFrom: 0.5,
                      curve: Curves.easeOutBack,
                      duration: const Duration(milliseconds: 700),
                      child: const PinangMateCrest(size: 72, animated: true),
                    ),
                    const SizedBox(height: 12),
                    Text('Selamat Datang Kembali',
                        style: AppTheme.serif(
                            size: 24, color: AppColors.warmIvory)),
                    const SizedBox(height: 4),
                    Text(
                      'Autentikasi simulasi lokal · tanpa koneksi Firebase',
                      style:
                          AppTheme.sans(size: 12.5, color: AppColors.paleGold),
                    ),
                  ],
                ),
              ),
              const PucukRebungBorder(height: 4, flip: true),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      HeritageCard(
                        enterIndex: 2,
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                hintText: 'siti.melayu@pinangmate.id',
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty)
                                  return 'Masukkan email Anda';
                                if (!v.contains('@'))
                                  return 'Format email kurang tepat';
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _passCtrl,
                              obscureText: _obscure,
                              decoration: InputDecoration(
                                labelText: 'Kata Sandi',
                                hintText: 'Minimal 4 karakter',
                                prefixIcon:
                                    const Icon(Icons.lock_outline_rounded),
                                suffixIcon: IconButton(
                                  onPressed: () =>
                                      setState(() => _obscure = !_obscure),
                                  icon: Icon(_obscure
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.length < 4)
                                  return 'Minimal 4 karakter untuk mode demo';
                                return null;
                              },
                            ),
                            const SizedBox(height: 18),
                            EmeraldButton(
                              label: 'Masuk',
                              icon: Icons.login_rounded,
                              onPressed: _submit,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      const MalayArchDivider(verticalPadding: 6),
                      const SizedBox(height: 10),
                      Text(
                        'Akses Cepat Mode Pengujian',
                        textAlign: TextAlign.center,
                        style: AppTheme.sans(
                            size: 12.5,
                            weight: FontWeight.w700,
                            color: AppColors.muted),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _quickDemo(asAdmin: false),
                              icon: const Icon(Icons.person_outline_rounded,
                                  size: 18),
                              label: const Text('Wisatawan'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: GoldButton(
                              label: 'Admin',
                              icon: Icons.admin_panel_settings_outlined,
                              onPressed: () => _quickDemo(asAdmin: true),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Belum punya akun? ',
                              style: AppTheme.sans(
                                  size: 13, color: AppColors.muted)),
                          TextButton(
                            onPressed: () => context.push('/register'),
                            child: const Text('Daftar Sekarang'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _cityCtrl =
      TextEditingController(text: 'Tanjungpinang');
  final TextEditingController _passCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _cityCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _register() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<PinangMateStore>().register(
          nama: _nameCtrl.text,
          email: _emailCtrl.text,
          kotaAsal: _cityCtrl.text,
        );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Akun demo berhasil dibuat & tersimpan di perangkat.')),
    );
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun Demo')),
      body: SongketBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Form(
            key: _formKey,
            child: HeritageCard(
              enterIndex: 0,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Bergabung dengan PinangMate',
                      style: AppTheme.serif(size: 21)),
                  const SizedBox(height: 4),
                  Text(
                    'Data profil hanya disimpan secara lokal di perangkat Anda.',
                    style: AppTheme.sans(size: 12.5, color: AppColors.muted),
                  ),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nama Lengkap',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (v) => (v == null || !v.contains('@'))
                        ? 'Email tidak valid'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _cityCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Kota Asal',
                      prefixIcon: Icon(Icons.location_city_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Kata Sandi',
                      prefixIcon: Icon(Icons.lock_outline_rounded),
                    ),
                    validator: (v) => (v == null || v.length < 4)
                        ? 'Minimal 4 karakter'
                        : null,
                  ),
                  const SizedBox(height: 20),
                  EmeraldButton(
                    label: 'Buat Akun & Masuk',
                    icon: Icons.check_circle_outline_rounded,
                    onPressed: _register,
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

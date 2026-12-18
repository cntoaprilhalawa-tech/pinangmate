import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../core/theme.dart';

/// Kumpulan widget animasi PinangMate (tanpa paket tambahan).
/// Semua animasi menghormati pengaturan "kurangi animasi" milik sistem.

bool _reduceMotion(BuildContext context) =>
    MediaQuery.maybeOf(context)?.disableAnimations ?? false;

/// Delay bertingkat (stagger). Dibatasi agar item jauh di bawah tidak menunggu lama.
Duration staggerDelay(int index, {int stepMs = 70, int maxSteps = 8}) {
  final int safe = index < 0 ? 0 : (index > maxSteps ? maxSteps : index);
  return Duration(milliseconds: safe * stepMs);
}

/// Muncul dengan fade + geser (+ skala opsional). Diputar sekali saat widget dibuat.
class FadeSlideIn extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset offset; // dalam piksel, posisi awal relatif terhadap posisi akhir
  final double scaleFrom;
  final Curve curve;

  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 520),
    this.offset = const Offset(0, 22),
    this.scaleFrom = 1.0,
    this.curve = Curves.easeOutCubic,
  });

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  Timer? _timer;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (_reduceMotion(context)) {
      _ctrl.value = 1;
    } else if (widget.delay == Duration.zero) {
      _ctrl.forward();
    } else {
      _timer = Timer(widget.delay, () {
        if (mounted) _ctrl.forward();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      child: widget.child,
      builder: (context, child) {
        final double t = widget.curve.transform(_ctrl.value);
        final double opacity =
            Curves.easeOut.transform((_ctrl.value / 0.75).clamp(0.0, 1.0));
        final double scale = widget.scaleFrom + (1 - widget.scaleFrom) * t;
        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(
              widget.offset.dx * (1 - t),
              widget.offset.dy * (1 - t),
            ),
            child: scale == 1.0
                ? child
                : Transform.scale(scale: scale, child: child),
          ),
        );
      },
    );
  }
}

/// Efek mengecil halus saat disentuh. Memakai Listener sehingga tidak
/// mengganggu InkWell / tombol di dalamnya.
class PressScale extends StatefulWidget {
  final Widget child;
  final double scale;
  final bool enabled;

  const PressScale({
    super.key,
    required this.child,
    this.scale = 0.97,
    this.enabled = true,
  });

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  void _set(bool v) {
    if (!widget.enabled || _down == v) return;
    setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down ? widget.scale : 1.0,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Ikon hati yang "meletup" saat status favorit berubah.
class HeartIcon extends StatelessWidget {
  final bool active;
  final double size;
  final Color activeColor;
  final Color inactiveColor;

  const HeartIcon({
    super.key,
    required this.active,
    this.size = 20,
    this.activeColor = AppColors.lightGold,
    this.inactiveColor = AppColors.warmIvory,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 380),
      switchInCurve: Curves.elasticOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, anim) =>
          ScaleTransition(scale: anim, child: child),
      child: Icon(
        active ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        key: ValueKey<bool>(active),
        size: size,
        color: active ? activeColor : inactiveColor,
      ),
    );
  }
}

/// Zoom sangat pelan pada gambar latar (efek Ken Burns).
class KenBurns extends StatefulWidget {
  final Widget child;
  final double endScale;
  final Duration duration;

  const KenBurns({
    super.key,
    required this.child,
    this.endScale = 1.1,
    this.duration = const Duration(seconds: 16),
  });

  @override
  State<KenBurns> createState() => _KenBurnsState();
}

class _KenBurnsState extends State<KenBurns>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started && !_reduceMotion(context)) {
      _started = true;
      _ctrl.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedBuilder(
        animation: _ctrl,
        child: widget.child,
        builder: (context, child) {
          final double t = Curves.easeInOut.transform(_ctrl.value);
          return Transform.scale(
            scale: 1.0 + (widget.endScale - 1.0) * t,
            child: child,
          );
        },
      ),
    );
  }
}

/// Denyut lembut berulang (untuk badge notifikasi, ikon aksen).
class Pulse extends StatefulWidget {
  final Widget child;
  final double maxScale;
  final Duration duration;

  const Pulse({
    super.key,
    required this.child,
    this.maxScale = 1.15,
    this.duration = const Duration(milliseconds: 1400),
  });

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started && !_reduceMotion(context)) {
      _started = true;
      _ctrl.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      child: widget.child,
      builder: (context, child) {
        final double t = Curves.easeInOut.transform(_ctrl.value);
        return Transform.scale(
          scale: 1.0 + (widget.maxScale - 1.0) * t,
          child: child,
        );
      },
    );
  }
}

/// Putaran lambat tanpa henti (untuk ornamen belah ketupat pada emblem).
class SpinForever extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final double initialTurns;

  const SpinForever({
    super.key,
    required this.child,
    this.duration = const Duration(seconds: 18),
    this.initialTurns = 0,
  });

  @override
  State<SpinForever> createState() => _SpinForeverState();
}

class _SpinForeverState extends State<SpinForever>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started && !_reduceMotion(context)) {
      _started = true;
      _ctrl.repeat();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      child: widget.child,
      builder: (context, child) => Transform.rotate(
        angle: (widget.initialTurns + _ctrl.value) * 2 * math.pi,
        child: child,
      ),
    );
  }
}

/// Cincin emas yang memancar keluar dari child (dipakai pada emblem splash).
class PulsingRings extends StatefulWidget {
  final double size;
  final Widget child;
  final Color color;

  const PulsingRings({
    super.key,
    required this.size,
    required this.child,
    this.color = AppColors.lightGold,
  });

  @override
  State<PulsingRings> createState() => _PulsingRingsState();
}

class _PulsingRingsState extends State<PulsingRings>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started && !_reduceMotion(context)) {
      _started = true;
      _ctrl.repeat();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Widget _ring(double phase) {
    final double t = (_ctrl.value + phase) % 1.0;
    final double s = widget.size * (1 + 0.75 * t);
    return Container(
      width: s,
      height: s,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: alphaColor(widget.color, (1 - t) * 0.55),
          width: 1.6,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size * 1.75,
      height: widget.size * 1.75,
      child: AnimatedBuilder(
        animation: _ctrl,
        child: widget.child,
        builder: (context, child) => Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            _ring(0),
            _ring(0.5),
            child!,
          ],
        ),
      ),
    );
  }
}

/// Kilau emas yang menyapu child secara berkala (tombol emas / judul).
class ShimmerSweep extends StatefulWidget {
  final Widget child;
  final Duration period;
  final Color highlight;

  const ShimmerSweep({
    super.key,
    required this.child,
    this.period = const Duration(milliseconds: 3200),
    this.highlight = const Color(0x66FFFFFF),
  });

  @override
  State<ShimmerSweep> createState() => _ShimmerSweepState();
}

class _ShimmerSweepState extends State<ShimmerSweep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.period);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started && !_reduceMotion(context)) {
      _started = true;
      _ctrl.repeat();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      child: widget.child,
      builder: (context, child) {
        // Sapuan hanya di 45% awal siklus, sisanya jeda.
        final double p = (_ctrl.value / 0.45).clamp(0.0, 1.0);
        final double pos = -0.6 + 2.2 * Curves.easeInOut.transform(p);
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (Rect bounds) {
            return LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Colors.transparent,
                widget.highlight,
                Colors.transparent,
              ],
              stops: const [0.0, 0.5, 1.0],
              transform: _SlideGradient(pos),
            ).createShader(bounds);
          },
          child: child,
        );
      },
    );
  }
}

class _SlideGradient extends GradientTransform {
  final double slide; // 0 = di tengah, -1 = di kiri penuh, 1 = di kanan penuh
  const _SlideGradient(this.slide);

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * slide, 0, 0);
  }
}

/// Angka menghitung naik dari 0 (statistik profil / dasbor).
class CountUp extends StatelessWidget {
  final int value;
  final TextStyle? style;
  final Duration duration;
  final String Function(int)? format;

  const CountUp({
    super.key,
    required this.value,
    this.style,
    this.duration = const Duration(milliseconds: 900),
    this.format,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: _reduceMotion(context) ? Duration.zero : duration,
      curve: Curves.easeOutCubic,
      builder: (context, v, _) {
        final int n = v.round();
        return Text(format != null ? format!(n) : '$n', style: style);
      },
    );
  }
}

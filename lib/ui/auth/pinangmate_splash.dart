import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const _night = Color(0xFF032319);
const _green = Color(0xFF063D2C);
const _lgold = Color(0xFFE5C56F);
const _pale = Color(0xFFF6E7BE);
const _gold = Color(0xFFC59A3D);
const _cream = Color(0xFFFBF5E6);

const _dec = Cubic(.05, .7, .1, 1);
const _std = Cubic(.2, 0, 0, 1);
const _total = 5.6; // detik

double _cl(double v) => v.clamp(0.0, 1.0).toDouble();
double _seg(double t, double s, double d, [Curve f = _std]) =>
    f.transform(_cl((t - s) / d));

class PinangMateSplash extends StatefulWidget {
  const PinangMateSplash({super.key, this.onDone});
  final VoidCallback? onDone;

  @override
  State<PinangMateSplash> createState() => _PinangMateSplashState();
}

class _PinangMateSplashState extends State<PinangMateSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (_total * 1000).round()),
  );
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed) _done();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.of(context).disableAnimations) {
      _c.value = 4.3 / _total;
      Future.delayed(const Duration(milliseconds: 1200), _done);
    } else {
      _c.forward();
    }
  }

  void _done() {
    if (!mounted) return;
    widget.onDone?.call();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _night,
      body: LayoutBuilder(builder: (context, box) {
        final w = box.maxWidth, h = box.maxHeight;
        return AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value * _total;
            final gf = _seg(t, 4.4, .55);
            return Stack(children: [
              Positioned.fill(
                child: CustomPaint(painter: _SplashPainter(t)),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: h * .205,
                child: Opacity(
                  opacity: 1 - gf,
                  child: Transform.scale(
                    scale: 1 + .03 * gf,
                    child: _texts(w, t),
                  ),
                ),
              ),
            ]);
          },
        );
      }),
    );
  }

  Widget _texts(double w, double t) {
    final fs = w * .13;
    final s1 = _seg(t, 2.1, .9, _dec), s2 = _seg(t, 2.3, .9, _dec);
    const name = 'PinangMate';
    Widget fade(double p, Widget child) => Opacity(
          opacity: p,
          child: Transform.translate(
              offset: Offset(0, (1 - p) * 10), child: child),
        );
    return Column(mainAxisSize: MainAxisSize.min, children: [
      SizedBox(height: w * .3333),
      SizedBox(height: w * .05),
      ClipRect(
        child: Padding(
          padding: EdgeInsets.only(bottom: w * .01),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < name.length; i++)
              Transform.translate(
                offset: Offset(
                    0, (1 - _seg(t, 1.55 + i * .05, .95, _dec)) * fs * 1.08),
                child: Text(
                  name[i],
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: fs,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.03 * fs,
                    color: i > 5 ? _lgold : _pale,
                  ),
                ),
              ),
          ]),
        ),
      ),
      SizedBox(height: w * .045),
      fade(
        s1,
        Text('Selamat datang di Bumi Segantang Lada',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
                fontSize: w * .036,
                fontWeight: FontWeight.w500,
                color: _lgold)),
      ),
      SizedBox(height: w * .012),
      fade(
        s2,
        Text('Jelajah Tanjungpinang, susun rencanamu.',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
                fontSize: w * .04,
                fontWeight: FontWeight.w500,
                color: _pale)),
      ),
    ]);
  }
}

class _Cell {
  _Cell(this.x, this.y, this.d, this.filled, this.o);
  final double x, y, d, o;
  final bool filled;
}

class _SplashPainter extends CustomPainter {
  _SplashPainter(this.t);
  final double t;

  static final List<_Cell> _cells = () {
    final l = <_Cell>[];
    for (var j = 0; j < 20; j++) {
      for (var i = 0; i < 9; i++) {
        final x = 20.0 + i * 40, y = 20.0 + j * 40;
        if ((x - 180).abs() <= 100 && y >= 180 && y <= 500) continue;
        final d = math.sqrt(math.pow(x - 180, 2) + math.pow(y - 290, 2));
        l.add(_Cell(x, y, d, (i + j) % 2 == 0,
            math.max(.12, .6 - d / 700)));
      }
    }
    return l;
  }();

  static final _dia = Path();
  static Path _diamond(double cx, double cy, double r) => _dia
    ..reset()
    ..moveTo(cx, cy - r)
    ..lineTo(cx + r, cy)
    ..lineTo(cx, cy + r)
    ..lineTo(cx - r, cy)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final gf = _seg(t, 4.4, .55);

    canvas.save();
    canvas.translate(w / 2, h * .36);
    canvas.scale(w * .7, h * .38);
    canvas.drawRect(
      Rect.fromCircle(center: Offset.zero, radius: 1),
      Paint()
        ..shader = ui.Gradient.radial(Offset.zero, 1,
            [const Color(0xFF0B5D43), const Color(0x000B5D43)]),
    );
    canvas.restore();

    _lattice(canvas, w);
    final lx = w / 2, ly = h * .205 + w * .3333 / 2;
    _logo(canvas, w, lx, ly);
    _route(canvas, w, h, gf, lx, ly);
    _exit(canvas, w, h, lx, ly);
  }

  void _lattice(Canvas canvas, double w) {
    final sheen = _seg(t, 1.8, 1.4);
    final p = Paint();
    canvas.save();
    canvas.scale(w / 360);
    for (final c in _cells) {
      final k = _seg(t, .1 + c.d / 520 * 1.3, 1.1, _dec);
      if (k < .002) continue;
      final sh = math.pow(
          math.max(0, math.sin(6.283 * (t * .3 - c.d / 320))), 3);
      final a = math.min(1.0, c.o + sh * .35 * sheen) * math.min(1.0, k * 1.6);
      final path = _diamond(c.x, c.y, 16 * k);
      if (c.filled) {
        canvas.drawPath(path,
            p..style = PaintingStyle.fill..color = _gold.withValues(alpha: a));
      } else {
        canvas.drawPath(
            path,
            p
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.2
              ..color = _lgold.withValues(alpha: a));
      }
    }
    canvas.restore();
  }

  void _logo(Canvas canvas, double w, double lx, double ly) {
    final k = w * .3333 / 120;
    canvas.save();
    canvas.translate(lx, ly);
    canvas.scale(k);
    canvas.translate(-60, -60);

    final gp = _seg(t, .5, 1.5, _dec);
    canvas.drawRect(
      const Rect.fromLTWH(-70, -70, 260, 260),
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(60, 60),
          110,
          [_lgold.withValues(alpha: .3 * gp), _lgold.withValues(alpha: 0)],
          [10 / 110, 1],
        ),
    );

    final fp = _seg(t, 1.0, .9, _dec), op = _seg(t, .45, 1.1);
    const pts = [
      Offset(60, 2), Offset(118, 60), Offset(60, 118),
      Offset(2, 60), Offset(60, 2),
    ];
    if (op > 0) {
      final path = Path()..moveTo(60, 2);
      for (var i = 0; i < 4; i++) {
        final f = _cl(op * 4 - i);
        if (f <= 0) break;
        final q = Offset.lerp(pts[i], pts[i + 1], f)!;
        path.lineTo(q.dx, q.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeJoin = StrokeJoin.round
          ..color = _pale.withValues(alpha: 1 - fp * .85),
      );
    }
    if (fp > 0) {
      canvas.save();
      canvas.translate(60, 60);
      canvas.scale(.9 + .1 * fp);
      canvas.translate(-60, -60);
      canvas.drawPath(
        _diamond(60, 60, 58),
        Paint()
          ..shader = ui.Gradient.linear(Offset.zero, const Offset(120, 120), [
            _pale.withValues(alpha: fp),
            _gold.withValues(alpha: fp),
          ]),
      );
      canvas.drawPath(
        _diamond(60, 60, 46),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = _green.withValues(alpha: .35 * fp),
      );
      canvas.restore();
    }

    const ang = [-60, -30, 0, 30, 60];
    const len = [38.0, 42.0, 46.0, 42.0, 38.0];
    final leaf = Paint()..color = _green;
    for (var i = 0; i < 5; i++) {
      final lp = _seg(t, 1.35 + i * .07, .95, _dec);
      if (lp <= .002) continue;
      canvas.save();
      canvas.translate(60, 80);
      canvas.rotate(ang[i] * math.pi / 180 +
          math.sin(t * 1.5 + i * .7) * .014 * _seg(t, 2.4, 1));
      canvas.scale(1, lp);
      final l = len[i];
      canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(-8, -l / 2, 0, -l)
          ..quadraticBezierTo(8, -l / 2, 0, 0),
        leaf,
      );
      canvas.restore();
    }
    canvas.restore();
  }

  void _route(
      Canvas canvas, double w, double h, double gf, double lx, double ly) {
    final la = _seg(t, 2.1, .6) * (1 - gf);
    if (la <= 0) return;
    final lp = _seg(t, 2.3, 2.0);

    final end = Offset(lx - w * .161, ly);
    final pts = <Offset>[
      Offset(w * .60, h * .93), Offset(w * .28, h * .89),
      Offset(w * .07, h * .78), Offset(w * .15, h * .64),
      Offset(w * .06, h * .50), Offset(w * .07, h * .38),
      Offset(w * .07, ly), Offset(w * .20, ly), end,
    ];
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 0; i < pts.length - 1; i++) {
      final p0 = pts[math.max(i - 1, 0)], p1 = pts[i], p2 = pts[i + 1];
      final p3 = pts[math.min(i + 2, pts.length - 1)];
      final c1 = p1 + (p2 - p0) / 6, c2 = p2 - (p3 - p1) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
    final metric = path.computeMetrics().first;
    final total = metric.length, head = total * lp;
    Offset at(double d) => metric
        .getTangentForOffset(d.clamp(0.0, total).toDouble())!
        .position;

    final sp = w * .024, rd = w * .0055;
    final dot = Paint();
    for (var d = 0.0; d <= total; d += sp) {
      final b = head - d;
      final lit = _cl(b / (sp * 3));
      final fd = 1 - .55 * _cl(b / (total * .6));
      dot.color = (lit > 0 ? _lgold : _pale)
          .withValues(alpha: la * (.16 + .84 * lit * fd));
      canvas.drawCircle(at(d), rd * (.75 + .5 * lit), dot);
    }

    if (head > 0) {
      const n = 12;
      final tail = w * .16;
      final sp2 = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      for (var k = 0; k < n; k++) {
        final s0 = head - tail * (1 - k / n);
        final s1 = head - tail * (1 - (k + 1) / n);
        if (s1 <= 0) continue;
        sp2
          ..strokeWidth = w * (.003 + .0035 * k / n)
          ..color = _lgold.withValues(
              alpha: la * .85 * math.pow((k + 1) / n, 1.5));
        canvas.drawPath(
            metric.extractPath(math.max(0, s0), math.max(0, s1)), sp2);
      }
      final hp = at(head);
      canvas.drawCircle(
        hp,
        w * .05,
        Paint()
          ..shader = ui.Gradient.radial(hp, w * .05, [
            _lgold.withValues(alpha: .55 * la),
            _lgold.withValues(alpha: 0),
          ]),
      );
      canvas.drawCircle(
          hp, w * .011, Paint()..color = _pale.withValues(alpha: la));
    }

    final wp = Paint();
    for (var i = 0; i < 7; i++) {
      final di = total * i / 6, p = at(di);
      final lit = _cl((head - di) / (w * .03) + .5);
      final r = w * .014 * (1 + .3 * lit);
      final al = la * (.45 + .55 * lit);
      if (lit > 0) {
        canvas.drawPath(_diamond(p.dx, p.dy, r),
            wp..style = PaintingStyle.fill..color = _lgold.withValues(alpha: al));
      }
      canvas.drawPath(
          _diamond(p.dx, p.dy, r),
          wp
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..color = _lgold.withValues(alpha: al));
    }

    final pu = _seg(t, 4.3, .6);
    if (pu > 0 && pu < 1) {
      canvas.drawPath(
        _diamond(lx, ly, w * .161 * (1 + .9 * pu)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = _lgold.withValues(alpha: la * (1 - pu) * .7),
      );
    }
  }

  void _exit(Canvas canvas, double w, double h, double lx, double ly) {
    final ep = _seg(t, 4.5, 1.1);
    if (ep <= 0) return;
    final r = (w + h) * .95 * ep;
    canvas.drawPath(_diamond(lx, ly, r), Paint()..color = _cream);
    final s = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawPath(
        _diamond(lx, ly, r), s..color = _gold.withValues(alpha: .7 * (1 - ep)));
    canvas.drawPath(_diamond(lx, ly, r * .93),
        s..color = _gold.withValues(alpha: .4 * (1 - ep)));
  }

  @override
  bool shouldRepaint(_SplashPainter old) => old.t != t;
}
import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../theme.dart';

/// A looping, Flutter-drawn knot animation — each [kind] traces its OWN knot
/// being tied (no bundled GIFs). Sand = main/standing line, orange = tag end,
/// slate = hook. Build → cinch → hold, then repeat.
class KnotDiagram extends StatefulWidget {
  final String kind; // fg | uni | loop | palomar | clinch
  final int wraps;
  const KnotDiagram({required this.kind, required this.wraps, super.key});

  @override
  State<KnotDiagram> createState() => _KnotDiagramState();
}

class _KnotDiagramState extends State<KnotDiagram>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 104,
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: HC.deepOcean.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: HC.line, width: 1),
      ),
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => CustomPaint(
          painter: _KnotPainter(_c.value, widget.kind, widget.wraps),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _KnotPainter extends CustomPainter {
  final double t; // 0..1 loop progress
  final String kind;
  final int wraps;
  _KnotPainter(this.t, this.kind, this.wraps);

  late Paint _line; // standing / main line (sand)
  late Paint _tag; // tag end (orange)
  late Paint _hook; // hook (slate)
  late Paint _tick; // cinched tick (teal)

  @override
  void paint(Canvas canvas, Size size) {
    _line = Paint()
      ..color = HC.sand
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    _tag = Paint()
      ..color = HC.sunrise
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    _hook = Paint()
      ..color = HC.slate
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    _tick = Paint()
      ..color = HC.teal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    switch (kind) {
      case 'fg':
        _fg(canvas, size);
        break;
      case 'uni':
        _uni(canvas, size);
        break;
      case 'loop':
        _loop(canvas, size);
        break;
      case 'palomar':
        _palomar(canvas, size);
        break;
      case 'clinch':
      default:
        _clinch(canvas, size);
    }

    // Progress bar along the bottom so the loop reads as "tying".
    final pb = Paint()
      ..color = HC.teal.withValues(alpha: 0.5)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(10, size.height - 8),
        Offset(10 + (size.width - 20) * t, size.height - 8), pb);
  }

  // Phase helpers.
  double get _build => (t / 0.6).clamp(0.0, 1.0);
  double get _cinch => ((t - 0.6) / 0.3).clamp(0.0, 1.0);
  bool get _seated => t > 0.92;

  void _hookRight(Canvas canvas, double eyeX, double midY, double w) {
    canvas.drawCircle(Offset(eyeX, midY), 7, _hook);
    final hook = Path()
      ..moveTo(eyeX + 7, midY)
      ..lineTo(w * 0.86, midY)
      ..arcToPoint(Offset(w * 0.90, midY + 16),
          radius: const Radius.circular(10), clockwise: false)
      ..arcToPoint(Offset(w * 0.82, midY + 21),
          radius: const Radius.circular(9), clockwise: false);
    canvas.drawPath(hook, _hook);
  }

  void _label(Canvas canvas, Size size, String s) {
    final tp = TextPainter(
      text: TextSpan(
          text: s, style: const TextStyle(color: HC.slate, fontSize: 10.5)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, const Offset(12, 8));
    if (_seated) {
      final bx = size.width - 24, by = 12.0;
      canvas.drawLine(Offset(bx, by), Offset(bx + 4, by + 4), _tick);
      canvas.drawLine(Offset(bx + 4, by + 4), Offset(bx + 11, by - 4), _tick);
    }
  }

  // ---- FG: braid plaited around a straight leader ----
  void _fg(Canvas canvas, Size size) {
    final w = size.width, midY = size.height * 0.52;
    final x1 = w * 0.20, x2 = w * 0.74;
    // Leader (orange) straight through, exits right.
    canvas.drawLine(Offset(x2 + 40, midY), Offset(x1 - 10, midY), _tag);
    // Braid (sand) comes from the left and weaves over/under the leader.
    final n = wraps * 2; // crossings
    final shown = (n * _build).ceil().clamp(0, n);
    final amp = 10.0 - _cinch * 5.5; // weave tightens
    final seg = (x2 - x1) / n;
    final path = Path()..moveTo(x1 - 14, midY);
    for (var i = 0; i <= shown; i++) {
      final x = x1 + i * seg;
      final y = midY + (i.isEven ? -amp : amp);
      final px = x1 + (i - 0.5) * seg;
      path.quadraticBezierTo(px, y, x, midY);
    }
    canvas.drawPath(path, _line);
    // Half-hitch lock cluster once cinched.
    if (_cinch > 0.4) {
      final lx = x1 + shown * seg + 6;
      for (var k = 0; k < 3; k++) {
        canvas.drawOval(
            Rect.fromCenter(
                center: Offset(lx + k * 5, midY), width: 6, height: 10),
            _line);
      }
    }
    _hookRight(canvas, w * 0.90, midY, w); // show leader heads to lure
    _label(canvas, size, 'FG — braid plaited onto leader');
  }

  // ---- Uni: coils inside a loop, then slide to the eye ----
  void _uni(Canvas canvas, Size size) {
    final w = size.width, midY = size.height * 0.5;
    final eyeX = w * 0.74;
    _hookRight(canvas, eyeX, midY, w);
    // Standing line from left through the eye, doubling back as a loop.
    final slide = _cinch * (eyeX - w * 0.26 - 14); // coil group slides right
    final loopLeft = w * 0.16 + slide;
    final loopRight = eyeX - 8;
    canvas.drawLine(Offset(0, midY), Offset(loopRight, midY), _line);
    // The doubled-back loop (sand) under the standing line.
    final loopH = 20.0 - _cinch * 10;
    final loop = Path()
      ..moveTo(loopRight, midY)
      ..cubicTo(
          loopRight, midY + loopH, loopLeft, midY + loopH, loopLeft, midY);
    canvas.drawPath(loop, _line);
    // Tag coils (orange) wrapping through the loop.
    final shown = (wraps * _build).ceil().clamp(0, wraps);
    final span = (loopRight - loopLeft);
    for (var i = 0; i < shown; i++) {
      final cx =
          loopLeft + 6 + (span - 12) * (wraps == 1 ? .5 : i / (wraps - 1));
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(cx, midY + loopH * 0.5),
              width: 7,
              height: loopH + 4),
          _tag);
    }
    _label(canvas, size, 'Uni — coils through a loop, slide to eye');
  }

  // ---- Non-slip loop: open loop stays at the lure eye ----
  void _loop(Canvas canvas, Size size) {
    final w = size.width, midY = size.height * 0.5;
    final eyeX = w * 0.74;
    _hookRight(canvas, eyeX, midY, w);
    canvas.drawLine(Offset(0, midY), Offset(w * 0.34, midY), _line);
    // Open loop between knot cluster and the eye — stays open on cinch.
    final loopW = 30.0 - _cinch * 8; // tightens a little, never closes
    final knotX = w * 0.40;
    final lp = Path()
      ..moveTo(knotX, midY)
      ..cubicTo(knotX + 4, midY - loopW, eyeX - 4, midY - loopW, eyeX - 4, midY)
      ..cubicTo(eyeX - 4, midY + loopW, knotX + 4, midY + loopW, knotX, midY);
    // Draw the loop progressively.
    _drawPartial(canvas, lp, _build, _tag);
    // Overhand wrap cluster at the knot.
    final shown = (wraps * _build).ceil().clamp(0, wraps);
    for (var i = 0; i < shown; i++) {
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(knotX - 6 - i * 4.5, midY), width: 7, height: 12),
          _tag);
    }
    _label(canvas, size, 'Non-slip loop — open loop lets the lure swing');
  }

  // ---- Palomar: doubled line, loop passes OVER the hook ----
  void _palomar(Canvas canvas, Size size) {
    final w = size.width, midY = size.height * 0.5;
    final eyeX = w * 0.70;
    _hookRight(canvas, eyeX, midY, w);
    // Doubled standing line (two sand strands) into the eye.
    canvas.drawLine(Offset(0, midY - 3), Offset(eyeX - 7, midY - 3), _line);
    canvas.drawLine(Offset(0, midY + 3), Offset(eyeX - 7, midY + 3), _line);
    // A loop (orange) that sweeps down and OVER the hook bend.
    final over = _build; // loop travels over the hook
    final cx = eyeX + 10 + over * (w * 0.20);
    final cy = midY + over * 26;
    final rad = 16.0 - _cinch * 7;
    final lp = Path()
      ..moveTo(eyeX, midY)
      ..cubicTo(eyeX + 14, midY - rad, cx + rad, cy - rad, cx, cy)
      ..cubicTo(cx - rad, cy + rad, eyeX + 10, midY + rad + 4, eyeX, midY);
    canvas.drawPath(lp, _tag);
    // Overhand cinch knot behind the eye.
    if (_cinch > 0.2) {
      canvas.drawCircle(Offset(eyeX - 12, midY), 5 - _cinch * 1.5, _tag);
    }
    _label(canvas, size, 'Palomar — pass the loop over the hook');
  }

  // ---- Improved clinch: helix of coils cinched to the eye ----
  void _clinch(Canvas canvas, Size size) {
    final w = size.width, midY = size.height * 0.5;
    final eyeX = w * 0.74;
    _hookRight(canvas, eyeX, midY, w);
    canvas.drawLine(Offset(0, midY), Offset(eyeX - 7, midY), _line);
    // Barrel of coils along the standing line, compressing to the eye.
    final shown = (wraps * _build).ceil().clamp(0, wraps);
    final spread = 15.0 - _cinch * 8; // coils pull together
    final startX = eyeX - 16 - (wraps - 1) * spread * 0.5;
    for (var i = 0; i < shown; i++) {
      final cx = startX + i * spread;
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(cx, midY), width: spread + 3, height: 20),
          _tag);
    }
    // Tag tuck-through near the eye once built.
    if (_build > 0.9) {
      final tx = eyeX - 14;
      canvas.drawLine(Offset(tx, midY - 10),
          Offset(tx - 10, midY - 14 - math.sin(t * math.pi * 2) * 2), _tag);
    }
    _label(canvas, size, 'Improved clinch — wraps, tuck, cinch to eye');
  }

  void _drawPartial(Canvas canvas, Path p, double frac, Paint paint) {
    for (final m in p.computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * frac.clamp(0.0, 1.0)), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _KnotPainter old) =>
      old.t != t || old.kind != kind || old.wraps != wraps;
}

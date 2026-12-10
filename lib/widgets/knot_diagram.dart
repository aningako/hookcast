import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../theme.dart';

/// A looping, Flutter-drawn knot animation — a stylized "how it ties" loop
/// (no bundled GIF assets). Line threads the hook eye, coils wrap on, then the
/// knot cinches down and repeats. [wraps] sets the coil count; [loop] draws an
/// open loop at the eye (for loop / pass-over knots).
class KnotDiagram extends StatefulWidget {
  final int wraps;
  final bool loop;
  const KnotDiagram({required this.wraps, required this.loop, super.key});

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
      duration: const Duration(milliseconds: 3200),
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
      height: 96,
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
          painter: _KnotPainter(_c.value, widget.wraps, widget.loop),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _KnotPainter extends CustomPainter {
  final double t; // 0..1 loop progress
  final int wraps;
  final bool loop;
  _KnotPainter(this.t, this.wraps, this.loop);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final midY = h * 0.5;
    final eyeX = w * 0.74;

    final linePaint = Paint()
      ..color = HC.sand
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    final tagPaint = Paint()
      ..color = HC.sunrise
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    final hookPaint = Paint()
      ..color = HC.slate
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    // Phases: 0..0.65 build coils, 0.65..1 cinch + hold.
    final build = (t / 0.65).clamp(0.0, 1.0);
    final cinch = ((t - 0.65) / 0.35).clamp(0.0, 1.0);

    // Hook eye + a simple hook shape on the right.
    final eye = Offset(eyeX, midY);
    canvas.drawCircle(eye, 7, hookPaint);
    final hook = Path()
      ..moveTo(eyeX + 7, midY)
      ..lineTo(w * 0.86, midY)
      ..arcToPoint(Offset(w * 0.9, midY + 16),
          radius: const Radius.circular(10), clockwise: false)
      ..arcToPoint(Offset(w * 0.82, midY + 20),
          radius: const Radius.circular(9), clockwise: false);
    canvas.drawPath(hook, hookPaint);

    // Standing line from the left to the eye.
    canvas.drawLine(Offset(0, midY), Offset(eyeX - 7, midY), linePaint);

    // Coil zone just left of the eye.
    final coilEnd = eyeX - 12;
    final coilStart = coilEnd - (loop ? 46 : 60);
    final span = coilEnd - coilStart;
    final shown = (wraps * build).ceil().clamp(0, wraps);
    final cinchShift = cinch * 10; // coils tighten toward the eye

    for (var i = 0; i < shown; i++) {
      final frac = wraps == 1 ? 0.5 : i / (wraps - 1);
      final cx = coilStart + frac * span + cinchShift;
      final amp = 9.0 - cinch * 2.5;
      final coil = Path();
      coil.moveTo(cx - 4, midY + amp);
      coil.cubicTo(cx - 6, midY - amp, cx + 6, midY - amp, cx + 4, midY + amp);
      canvas.drawPath(coil, tagPaint);
    }

    // Tag end running in from the left, over the coils.
    final tagIntro = Path()..moveTo(0, midY + 16);
    tagIntro.quadraticBezierTo(
        coilStart - 6, midY + 14, coilStart + cinchShift, midY + 9);
    canvas.drawPath(tagIntro, tagPaint);

    if (loop) {
      // Open loop between the last coil and the eye (stays open on cinch).
      final loopW = 10 + (1 - cinch) * 6;
      final lx = coilEnd + cinchShift;
      final lp = Path()
        ..moveTo(lx, midY)
        ..cubicTo(lx + loopW, midY - loopW, eye.dx - 2, midY - loopW,
            eye.dx - 2, midY)
        ..cubicTo(eye.dx - 2, midY + loopW, lx + loopW, midY + loopW, lx, midY);
      canvas.drawPath(lp, tagPaint);
    } else {
      // Tag tail flicking out after the coils.
      final tailLen = 14 * (1 - cinch * 0.5);
      final tx = coilEnd + cinchShift;
      canvas.drawLine(Offset(tx, midY - 9),
          Offset(tx + tailLen, midY - 9 - math.sin(t * math.pi) * 4), tagPaint);
    }

    // "Cinched!" tick when seated.
    if (cinch > 0.85) {
      final tick = Paint()
        ..color = HC.teal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round;
      final bx = w * 0.06, by = h * 0.82;
      canvas.drawLine(Offset(bx, by), Offset(bx + 5, by + 5), tick);
      canvas.drawLine(Offset(bx + 5, by + 5), Offset(bx + 13, by - 5), tick);
    }
  }

  @override
  bool shouldRepaint(covariant _KnotPainter old) =>
      old.t != t || old.wraps != wraps || old.loop != loop;
}

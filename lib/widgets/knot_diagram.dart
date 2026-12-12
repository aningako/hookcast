import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// A still picture of ONE step of tying a knot — drawn to match that step's
/// instructions (no animation). Sand = main line, orange = tag end,
/// slate = hook / eye, teal arrows = where to move the line,
/// drop = moisten, scissors = trim, ✓ = done.
class KnotDiagram extends StatelessWidget {
  final String kind; // fg | uni | loop | palomar | clinch
  final int step; // 1-based
  final double height;
  const KnotDiagram(
      {required this.kind, required this.step, this.height = 96, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: HC.deepOcean.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: HC.line, width: 1),
      ),
      child: RepaintBoundary(
        child: CustomPaint(
            painter: KnotStepPainter(kind, step), size: Size.infinite),
      ),
    );
  }
}

class KnotStepPainter extends CustomPainter {
  final String kind;
  final int step;
  KnotStepPainter(this.kind, this.step);

  Paint _p(Color c, [double w = 2.4]) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  late Paint main = _p(HC.sand),
      tag = _p(HC.sunrise),
      hook = _p(HC.slate, 2.6),
      arrowP = _p(HC.teal, 2);
  late Canvas c;
  late double w, h, my; // width, height, middle y

  @override
  void paint(Canvas canvas, Size size) {
    c = canvas;
    w = size.width;
    h = size.height;
    my = h * 0.56;
    switch (kind) {
      case 'fg':
        _fg();
      case 'uni':
        _uni();
      case 'loop':
        _loop();
      case 'palomar':
        _palomar();
      default:
        _clinch();
    }
  }

  // ---------- drawing helpers ----------
  void line(double x1, double y1, double x2, double y2, Paint p) =>
      c.drawLine(Offset(x1, y1), Offset(x2, y2), p);

  /// Hook eye at (x, y) with the shank and bend going right.
  void eye(double x, double y, {bool shank = true}) {
    c.drawCircle(Offset(x, y), 7, hook);
    if (!shank) return;
    final p = Path()
      ..moveTo(x + 7, y)
      ..lineTo(x + w * 0.09, y)
      ..arcToPoint(Offset(x + w * 0.09 + 6, y + 16),
          radius: const Radius.circular(10), clockwise: true)
      ..arcToPoint(Offset(x + w * 0.09 - 4, y + 20),
          radius: const Radius.circular(8), clockwise: true);
    c.drawPath(p, hook);
  }

  void arrow(Offset a, Offset b, {Offset? via}) {
    final p = Path()..moveTo(a.dx, a.dy);
    if (via != null) {
      p.quadraticBezierTo(via.dx, via.dy, b.dx, b.dy);
    } else {
      p.lineTo(b.dx, b.dy);
    }
    c.drawPath(p, arrowP);
    final from = via ?? a;
    final ang = math.atan2(b.dy - from.dy, b.dx - from.dx);
    for (final s in [-1, 1]) {
      c.drawLine(
          b,
          Offset(b.dx - 8 * math.cos(ang + s * 0.5),
              b.dy - 8 * math.sin(ang + s * 0.5)),
          arrowP);
    }
  }

  /// [n] coils (wraps) between x1 and x2 around the line at y.
  void coils(double x1, double x2, double y, int n, Paint p, {double r = 9}) {
    final step = (x2 - x1) / n;
    for (var i = 0; i < n; i++) {
      c.drawOval(
          Rect.fromCenter(
              center: Offset(x1 + step * (i + 0.5), y),
              width: step * 0.9,
              height: r * 2),
          p);
    }
  }

  /// Braid weaving over/under a straight line from x1 to x2 ([n] crossings).
  void weave(double x1, double x2, double y, int n, double amp, Paint p) {
    final seg = (x2 - x1) / n;
    final path = Path()..moveTo(x1 - 12, y);
    for (var i = 0; i <= n; i++) {
      final x = x1 + i * seg;
      path.quadraticBezierTo(
          x1 + (i - 0.5) * seg, y + (i.isEven ? -amp : amp), x, y);
    }
    c.drawPath(path, p);
  }

  void drop(double x, double y) {
    final p = Path()
      ..moveTo(x, y - 9)
      ..quadraticBezierTo(x + 7, y, x, y + 5)
      ..quadraticBezierTo(x - 7, y, x, y - 9);
    c.drawPath(
        p,
        Paint()
          ..color = HC.teal
          ..style = PaintingStyle.fill);
  }

  void scissors(double x, double y) {
    final p = _p(HC.sand, 1.8);
    c.drawCircle(Offset(x - 9, y + 7), 3.5, p);
    c.drawCircle(Offset(x - 9, y - 7), 3.5, p);
    line(x - 6, y + 5, x + 8, y - 4, p);
    line(x - 6, y - 5, x + 8, y + 4, p);
  }

  void check() {
    final p = _p(HC.teal, 2.6);
    final x = w - 24, y = 14.0;
    line(x, y, x + 5, y + 5, p);
    line(x + 5, y + 5, x + 13, y - 4, p);
  }

  void label(String s, double x, double y, {Color color = HC.slate}) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: TextStyle(color: color, fontSize: 10)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, Offset(x, y));
  }

  /// A compact finished knot (tight coils) ending at x.
  void tight(double x, double y, Paint p, {int n = 5}) =>
      coils(x - n * 6.0, x, y, n, p, r: 5);

  // ---------- FG: braid (sand) around leader (orange) ----------
  void _fg() {
    final x1 = w * 0.24, x2 = w * 0.66;
    switch (step) {
      case 1: // hold braid tight under tension
        line(w * 0.1, my, w * 0.9, my, main);
        arrow(Offset(w * 0.16, my - 14), Offset(w * 0.05, my - 14));
        arrow(Offset(w * 0.84, my - 14), Offset(w * 0.95, my - 14));
        label('braid — keep it tight', w * 0.36, my + 10, color: HC.sand);
      case 2: // lay leader over, alternating wraps
        line(x1 - 30, my, w * 0.92, my, tag);
        label('leader', w * 0.80, my + 8, color: HC.sunrise);
        weave(x1, x1 + (x2 - x1) * 0.6, my, 8, 11, main);
        arrow(Offset(x1 + (x2 - x1) * 0.62, my - 22), Offset(x2 + 10, my - 22));
        label('over, under, over…', x1, 6);
      case 3: // lock with half-hitches
        line(x1 - 30, my, w * 0.92, my, tag);
        weave(x1, x2, my, 14, 7, main);
        coils(x2 + 2, x2 + 30, my, 4, main, r: 7);
        arrow(Offset(x2 + 34, my - 20), Offset(x2 + 6, my - 20));
        label('half-hitches lock it', x2 - 20, 6);
      case 4: // trim leader tag, more hitches
        line(x1 - 4, my, w * 0.92, my, tag);
        weave(x1, x2, my, 14, 5, main);
        coils(x2 + 2, x2 + 44, my, 7, main, r: 6);
        scissors(x1 - 14, my - 14);
        label('trim leader tag', x1 - 30, 6);
      default: // moisten, seat, trim braid tag
        line(x1 + 10, my, w * 0.92, my, tag);
        weave(x1 + 20, x2, my, 12, 4, main);
        coils(x2 + 2, x2 + 40, my, 7, main, r: 5);
        line(x1, my, x1 + 20, my, main);
        drop(x1 + 40, my - 22);
        scissors(x1 - 6, my - 14);
        check();
    }
  }

  // ---------- Uni: line through eye, tag wraps back ----------
  void _uni() {
    final ex = w * 0.78;
    switch (step) {
      case 1: // through eye, double back making a loop
        line(w * 0.04, my, ex - 7, my, main);
        eye(ex, my);
        final p = Path()
          ..moveTo(ex - 7, my)
          ..quadraticBezierTo(ex - 20, my - 18, w * 0.5, my - 18)
          ..lineTo(w * 0.3, my - 18)
          ..arcToPoint(Offset(w * 0.3, my - 2),
              radius: const Radius.circular(8), clockwise: false)
          ..lineTo(w * 0.42, my - 2);
        c.drawPath(p, tag);
        label('tag', w * 0.27, 4, color: HC.sunrise);
        arrow(Offset(w * 0.6, my - 30), Offset(w * 0.4, my - 30));
      case 2: // wrap tag through loop around both lines 5–6x
      case 3: // moisten
        line(w * 0.04, my, ex - 7, my, main);
        eye(ex, my);
        line(w * 0.22, my - 6, ex - 7, my - 6, tag);
        coils(w * 0.3, w * 0.62, my - 3, 6, tag, r: 11);
        if (step == 2) {
          arrow(Offset(w * 0.28, my + 22), Offset(w * 0.6, my + 22));
          label('6 wraps through the loop', w * 0.3, 4);
        } else {
          drop(w * 0.46, 14);
          label('wet it', w * 0.52, 8);
        }
      case 4: // pull tag to snug, slide down to eye
        line(w * 0.04, my, ex - 7, my, main);
        eye(ex, my);
        tight(ex - 12, my - 2, tag, n: 6);
        line(ex - 50, my - 8, w * 0.4, my - 20, tag);
        arrow(Offset(w * 0.42, my - 24), Offset(w * 0.3, my - 30));
        arrow(Offset(ex - 80, my + 18), Offset(ex - 30, my + 18));
        label('pull tag, slide to eye', w * 0.06, 4);
      default: // trim
        line(w * 0.04, my, ex - 7, my, main);
        eye(ex, my);
        tight(ex - 10, my - 2, tag, n: 6);
        scissors(ex - 58, my - 16);
        check();
    }
  }

  // ---------- Non-slip loop ----------
  void _loop() {
    final ex = w * 0.80, ox = w * 0.5; // eye x, overhand loop x
    void overhand() => c.drawCircle(Offset(ox, my - 10), 11, main);
    switch (step) {
      case 1: // loose overhand, tag through lure eye
        line(w * 0.04, my, ox - 11, my - 6, main);
        overhand();
        line(ox + 11, my - 6, ex - 7, my, tag);
        eye(ex, my, shank: false);
        c.drawRRect(
            RRect.fromRectAndRadius(Rect.fromLTWH(ex + 6, my - 9, w * 0.12, 18),
                const Radius.circular(9)),
            hook);
        label('lure', ex + 12, my + 12);
        label('loose overhand', ox - 30, 4);
      case 2: // tag back through the overhand loop
        line(w * 0.04, my, ox - 11, my - 6, main);
        overhand();
        eye(ex, my, shank: false);
        final p = Path()
          ..moveTo(ox + 11, my - 6)
          ..lineTo(ex - 7, my)
          ..quadraticBezierTo(ex - 20, my + 22, ox + 4, my + 10);
        c.drawPath(p, tag);
        arrow(Offset(ox + 30, my + 22), Offset(ox + 4, my - 4),
            via: Offset(ox + 8, my + 18));
        label('back through the loop', ox - 40, 4);
      case 3: // wrap tag 4–5x around standing line
        line(w * 0.04, my, ox - 11, my - 6, main);
        overhand();
        eye(ex, my, shank: false);
        line(ox + 11, my - 6, ex - 7, my, tag);
        coils(w * 0.16, w * 0.36, my - 3, 5, tag, r: 8);
        arrow(Offset(w * 0.38, my + 18), Offset(w * 0.14, my + 18));
        label('5 wraps on the main line', w * 0.08, 4);
      case 4: // tag back down through overhand loop
        line(w * 0.04, my, ox - 11, my - 6, main);
        overhand();
        eye(ex, my, shank: false);
        line(ox + 11, my - 6, ex - 7, my, tag);
        coils(w * 0.16, w * 0.36, my - 3, 5, tag, r: 8);
        arrow(Offset(w * 0.37, my - 20), Offset(ox - 4, my - 10),
            via: Offset(ox - 20, my - 34));
        label('back through the same loop', w * 0.3, 4);
      default: // moisten, pull, keep small loop, trim
        line(w * 0.04, my, w * 0.56, my, main);
        tight(w * 0.62, my, main, n: 5);
        final p = Path()
          ..moveTo(w * 0.62, my - 5)
          ..quadraticBezierTo(ex - 4, my - 16, ex - 7, my)
          ..moveTo(w * 0.62, my + 5)
          ..quadraticBezierTo(ex - 4, my + 16, ex - 7, my);
        c.drawPath(p, main);
        eye(ex, my, shank: false);
        label('small open loop', w * 0.6, my + 18);
        drop(w * 0.4, 16);
        scissors(w * 0.5, my - 16);
        check();
    }
  }

  // ---------- Palomar: doubled line ----------
  void _palomar() {
    final ex = w * 0.62;
    void doubled(double x1, double x2) {
      line(x1, my - 4, x2, my - 4, main);
      line(x1, my + 4, x2, my + 4, tag);
    }

    switch (step) {
      case 1: // double ~15 cm, loop through the eye
        doubled(w * 0.06, ex);
        eye(ex, my);
        c.drawArc(
            Rect.fromCenter(center: Offset(ex + 30, my), width: 40, height: 8),
            -math.pi / 2,
            math.pi,
            false,
            main);
        line(ex, my - 4, ex + 30, my - 4, main);
        line(ex, my + 4, ex + 30, my + 4, main);
        label('doubled line through the eye', w * 0.06, 4);
      case 2: // loose overhand with the doubled line, hook in the loop
        doubled(w * 0.06, w * 0.3);
        c.drawCircle(Offset(w * 0.37, my - 8), 13, main);
        final p = Path()
          ..moveTo(w * 0.44, my)
          ..quadraticBezierTo(ex, my - 30, ex + 70, my - 10)
          ..quadraticBezierTo(ex + 80, my + 20, w * 0.44, my + 6);
        c.drawPath(p, main);
        eye(ex, my, shank: true);
        label('loose overhand — hook hangs in loop', w * 0.06, 4);
      case 3: // pass the loop over the hook
        doubled(w * 0.06, w * 0.3);
        c.drawCircle(Offset(w * 0.37, my - 8), 13, main);
        eye(ex, my);
        final p = Path()
          ..moveTo(w * 0.44, my)
          ..quadraticBezierTo(ex + 40, my + 40, ex + 90, my);
        c.drawPath(p, main);
        arrow(Offset(ex + 92, my - 6), Offset(ex - 30, my - 30),
            via: Offset(ex + 60, my - 50));
        label('loop over the whole hook', w * 0.06, 4);
      case 4: // moisten, pull both to seat
        doubled(w * 0.06, ex - 22);
        tight(ex - 8, my, main, n: 3);
        eye(ex, my);
        arrow(Offset(w * 0.2, my + 18), Offset(w * 0.06, my + 18));
        drop(ex - 30, 16);
        label('pull both lines', w * 0.06, 4);
      default: // trim
        line(w * 0.06, my, ex - 22, my, main);
        tight(ex - 8, my, main, n: 3);
        line(ex - 22, my + 4, ex - 40, my + 14, tag);
        eye(ex, my);
        scissors(ex - 46, my + 18);
        check();
    }
  }

  // ---------- Improved clinch ----------
  void _clinch() {
    final ex = w * 0.80;
    switch (step) {
      case 1: // thread eye, wrap tag 5–7x around standing line
        line(w * 0.04, my, ex - 7, my, main);
        eye(ex, my);
        line(ex - 7, my, ex - 26, my - 10, tag);
        coils(w * 0.36, ex - 28, my - 2, 6, tag, r: 8);
        arrow(Offset(ex - 30, my + 18), Offset(w * 0.34, my + 18));
        label('6 wraps', w * 0.36, 4, color: HC.sunrise);
      case 2: // tag through the small loop above the eye
        line(w * 0.04, my, ex - 7, my, main);
        eye(ex, my);
        coils(w * 0.36, ex - 28, my - 2, 6, tag, r: 8);
        c.drawOval(Rect.fromLTWH(ex - 26, my - 10, 18, 12), tag);
        arrow(Offset(w * 0.34, my - 26), Offset(ex - 18, my - 6),
            via: Offset(w * 0.55, my - 40));
        label('through the small loop', w * 0.06, 4);
      case 3: // then through the big loop just formed
        line(w * 0.04, my, ex - 7, my, main);
        eye(ex, my);
        coils(w * 0.36, ex - 28, my - 2, 6, tag, r: 8);
        final p = Path()
          ..moveTo(ex - 18, my - 4)
          ..quadraticBezierTo(w * 0.55, my + 34, w * 0.36, my + 4);
        c.drawPath(p, tag);
        arrow(Offset(w * 0.58, my + 30), Offset(w * 0.4, my + 10),
            via: Offset(w * 0.46, my + 30));
        label('back through the big loop', w * 0.06, 4);
      case 4: // moisten, pull standing line, coils down to eye
        line(w * 0.04, my, ex - 7, my, main);
        eye(ex, my);
        tight(ex - 9, my, tag, n: 6);
        drop(ex - 30, 14);
        arrow(Offset(w * 0.24, my + 18), Offset(w * 0.06, my + 18));
        label('pull main line', w * 0.06, 4);
      default: // trim
        line(w * 0.04, my, ex - 7, my, main);
        eye(ex, my);
        tight(ex - 9, my, tag, n: 6);
        scissors(ex - 54, my - 14);
        check();
    }
  }

  @override
  bool shouldRepaint(covariant KnotStepPainter o) =>
      o.kind != kind || o.step != step;
}

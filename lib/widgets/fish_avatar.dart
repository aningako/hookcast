import 'package:flutter/material.dart';

import '../theme.dart';

/// A crisp, custom-painted fish silhouette — no image assets to bundle or
/// license. Tinted per species so each card has its own "portrait".
class FishAvatar extends StatelessWidget {
  final String seed; // species name → stable color + shape variation
  final double size;
  final String imageUrl; // bundled asset path or URL; falls back to paint
  const FishAvatar(this.seed, {this.size = 44, this.imageUrl = '', super.key});

  @override
  Widget build(BuildContext context) {
    final h = seed.codeUnits.fold<int>(7, (a, c) => (a * 31 + c) & 0x7fffffff);
    final color = _palette[h % _palette.length];
    final belly = (h ~/ 7) % 2 == 0; // small shape variety
    final radius = BorderRadius.circular(size * 0.28);
    final painted = CustomPaint(
      size: Size(size, size),
      painter: _FishPainter(color, belly),
    );
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: radius,
      ),
      clipBehavior: Clip.antiAlias,
      child: imageUrl.isEmpty
          ? painted
          : imageUrl.startsWith('assets/')
              // Bundled photo: instant, works offline, no rate limits.
              ? Image.asset(imageUrl,
                  fit: BoxFit.cover,
                  width: size,
                  height: size,
                  errorBuilder: (c, e, s) => painted)
              : Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  width: size,
                  height: size,
                  // Painted fish while loading and if the photo can't be fetched
                  // (offline / desktop without network) — graceful either way.
                  loadingBuilder: (c, child, p) => p == null ? child : painted,
                  errorBuilder: (c, e, s) => painted,
                ),
    );
  }

  static const _palette = [
    HC.teal,
    HC.sunrise,
    Color(0xFF6FC7D6),
    Color(0xFFF2B559),
    Color(0xFF8FD1A6),
    Color(0xFFE08A6E),
  ];
}

class _FishPainter extends CustomPainter {
  final Color color;
  final bool belly;
  _FishPainter(this.color, this.belly);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, hgt = size.height;
    final body = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final cx = w * 0.46, cy = hgt * 0.52;
    final bw = w * 0.34, bh = hgt * (belly ? 0.26 : 0.21);

    // Body — a rounded almond pointing right.
    final path = Path()
      ..moveTo(cx - bw, cy)
      ..quadraticBezierTo(cx - bw * 0.3, cy - bh, cx + bw * 0.7, cy - bh * 0.5)
      ..quadraticBezierTo(cx + bw, cy - bh * 0.2, cx + bw, cy)
      ..quadraticBezierTo(cx + bw, cy + bh * 0.2, cx + bw * 0.7, cy + bh * 0.5)
      ..quadraticBezierTo(cx - bw * 0.3, cy + bh, cx - bw, cy)
      ..close();
    canvas.drawPath(path, body);

    // Tail — a triangle off the left.
    final tail = Path()
      ..moveTo(cx - bw, cy)
      ..lineTo(cx - bw - w * 0.17, cy - hgt * 0.14)
      ..lineTo(cx - bw - w * 0.17, cy + hgt * 0.14)
      ..close();
    canvas.drawPath(tail, body);

    // Top fin.
    final fin = Path()
      ..moveTo(cx - bw * 0.1, cy - bh * 0.85)
      ..lineTo(cx + bw * 0.25, cy - bh * 1.7)
      ..lineTo(cx + bw * 0.45, cy - bh * 0.6)
      ..close();
    canvas.drawPath(fin, body..color = color.withValues(alpha: 0.75));

    // Eye.
    canvas.drawCircle(Offset(cx + bw * 0.62, cy - bh * 0.12), w * 0.028,
        Paint()..color = HC.deepOcean);
  }

  @override
  bool shouldRepaint(covariant _FishPainter old) =>
      old.color != color || old.belly != belly;
}

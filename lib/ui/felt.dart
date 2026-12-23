import 'package:flutter/material.dart';
import '../theme.dart';

/// The playing table: green felt with a fine diamond weave, filling the whole
/// area below the header the way a real table top does.
class FeltBackground extends StatelessWidget {
  const FeltBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.table, AppColors.tableEnd],
        ),
      ),
      child: CustomPaint(
        painter: SurfacePainter(AppColors.texture),
        child: child,
      ),
    );
  }
}

/// A rounded table card, for screens that want the surface inset.
class FeltTable extends StatelessWidget {
  const FeltTable({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.table, AppColors.tableEnd],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.24), blurRadius: 18, offset: const Offset(0, 8))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: CustomPaint(
          painter: SurfacePainter(AppColors.texture),
          child: Padding(padding: const EdgeInsets.fromLTRB(12, 16, 12, 12), child: child),
        ),
      ),
    );
  }
}

class SurfacePainter extends CustomPainter {
  const SurfacePainter(this.texture);
  final TableTexture texture;

  @override
  void paint(Canvas canvas, Size size) {
    switch (texture) {
      case TableTexture.felt:
        final pitch = 5.5;
        final light = Paint()
          ..color = Colors.white.withValues(alpha: 0.045)
          ..strokeWidth = 1;
        final dark = Paint()
          ..color = Colors.black.withValues(alpha: 0.045)
          ..strokeWidth = 1;
        for (var x = -size.height; x < size.width + size.height; x += pitch) {
          canvas.drawLine(Offset(x, 0), Offset(x + size.height, size.height), light);
          canvas.drawLine(Offset(x + pitch / 2, 0), Offset(x + size.height + pitch / 2, size.height), dark);
        }
        break;
      case TableTexture.wood:
        final grain = Paint()
          ..color = Colors.black.withValues(alpha: 0.10)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2;
        final light = Paint()
          ..color = Colors.white.withValues(alpha: 0.06)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2;
        for (var y = 4.0; y < size.height; y += 11) {
          final path = Path()..moveTo(0, y);
          for (var x = 0.0; x < size.width; x += 40) {
            path.quadraticBezierTo(x + 20, y + ((x / 40) % 2 == 0 ? 2.4 : -2.4), x + 40, y);
          }
          canvas.drawPath(path, (y ~/ 11) % 3 == 0 ? light : grain);
        }
        break;
      case TableTexture.marble:
        final vein = Paint()
          ..color = Colors.black.withValues(alpha: 0.05)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6;
        for (var i = 0; i < 6; i++) {
          final y0 = size.height * (i + 1) / 7;
          final path = Path()..moveTo(0, y0);
          path.cubicTo(size.width * 0.3, y0 - 40, size.width * 0.6, y0 + 50, size.width, y0 - 10);
          canvas.drawPath(path, vein);
        }
        break;
      case TableTexture.gradient:
        final sheen = Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.4, -0.6),
            radius: 1.1,
            colors: [Colors.white.withValues(alpha: 0.18), Colors.transparent],
          ).createShader(Offset.zero & size);
        canvas.drawRect(Offset.zero & size, sheen);
        break;
      case TableTexture.plain:
        break;
    }

    final vignette = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 0.98,
        colors: [Colors.transparent, Colors.black.withValues(alpha: texture == TableTexture.marble ? 0.05 : 0.12)],
        stops: const [0.45, 1],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, vignette);
  }

  @override
  bool shouldRepaint(covariant SurfacePainter old) => old.texture != texture;
}

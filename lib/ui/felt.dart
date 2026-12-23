import 'package:flutter/material.dart';
import '../theme.dart';

/// The playing table: a textured surface with rounded corners and an inner
/// shadow so it reads as a real table rather than a flat block.
class FeltTable extends StatelessWidget {
  const FeltTable({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final light = AppColors.table.computeLuminance() > 0.55;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.table, AppColors.tableEnd],
        ),
        border: Border.all(color: light ? Colors.black.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.14)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: light ? 0.14 : 0.24), blurRadius: 18, offset: const Offset(0, 8)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: CustomPaint(
          painter: _SurfacePainter(AppColors.texture),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _SurfacePainter extends CustomPainter {
  const _SurfacePainter(this.texture);
  final TableTexture texture;

  @override
  void paint(Canvas canvas, Size size) {
    switch (texture) {
      case TableTexture.felt:
        final weave = Paint()
          ..color = Colors.white.withValues(alpha: 0.045)
          ..strokeWidth = 1;
        final weaveDark = Paint()
          ..color = Colors.black.withValues(alpha: 0.045)
          ..strokeWidth = 1;
        for (var x = -size.height; x < size.width; x += 7) {
          canvas.drawLine(Offset(x, 0), Offset(x + size.height, size.height), weave);
          canvas.drawLine(Offset(x + 3.5, 0), Offset(x + size.height + 3.5, size.height), weaveDark);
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
        final veinSoft = Paint()
          ..color = Colors.black.withValues(alpha: 0.03)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2;
        for (var i = 0; i < 6; i++) {
          final y0 = size.height * (i + 1) / 7;
          final path = Path()..moveTo(0, y0);
          path.cubicTo(size.width * 0.3, y0 - 40, size.width * 0.6, y0 + 50, size.width, y0 - 10);
          canvas.drawPath(path, i.isEven ? vein : veinSoft);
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
        radius: 0.95,
        colors: [
          Colors.white.withValues(alpha: 0.04),
          Colors.black.withValues(alpha: texture == TableTexture.marble ? 0.06 : 0.16),
        ],
        stops: const [0.35, 1],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, vignette);
  }

  @override
  bool shouldRepaint(covariant _SurfacePainter old) => old.texture != texture;
}

import 'package:flutter/material.dart';
import '../theme.dart';
import '../game/engine.dart';

/// How tiles are drawn for a given design direction.
class TileSkin {
  const TileSkin({
    required this.face,
    required this.faceEnd,
    required this.edge,
    required this.pip,
    required this.pipGlow,
    required this.radiusFactor,
    required this.pipScale,
    required this.dividerAlpha,
    required this.aspect,
    required this.shadowBlur,
    required this.engraved,
    required this.glowPips,
    required this.bevel,
  });

  final Color face;
  final Color faceEnd;
  final Color edge;
  final Color pip;
  final Color pipGlow;
  final double radiusFactor;
  final double pipScale;
  final double dividerAlpha;
  final double aspect;
  final double shadowBlur;
  final bool engraved;
  final bool glowPips;
  final bool bevel;
}

class TileSkins {
  static const classic = TileSkin(
    face: Color(0xFFF7F2E7),
    faceEnd: Color(0xFFF7F2E7),
    edge: Color(0xFFDED6C4),
    pip: Color(0xFF15191F),
    pipGlow: Color(0xFFFFFFFF),
    radiusFactor: 0.16,
    pipScale: 1.0,
    dividerAlpha: 0.22,
    aspect: 2.0,
    shadowBlur: 12,
    engraved: false,
    glowPips: false,
    bevel: false,
  );

  static const club = TileSkin(
    face: Color(0xFFFAF4E4),
    faceEnd: Color(0xFFEDE1C4),
    edge: Color(0xFFB9A57A),
    pip: Color(0xFF111F19),
    pipGlow: Color(0xFFFFFFFF),
    radiusFactor: 0.17,
    pipScale: 1.0,
    dividerAlpha: 0.32,
    aspect: 2.12,
    shadowBlur: 16,
    engraved: true,
    glowPips: false,
    bevel: true,
  );

  static const light = TileSkin(
    face: Color(0xFFFFFFFF),
    faceEnd: Color(0xFFFFFFFF),
    edge: Color(0xFFD6D3C9),
    pip: Color(0xFF17191D),
    pipGlow: Color(0xFFFFFFFF),
    radiusFactor: 0.10,
    pipScale: 0.82,
    dividerAlpha: 0.16,
    aspect: 2.0,
    shadowBlur: 7,
    engraved: false,
    glowPips: false,
    bevel: false,
  );

  static const bold = TileSkin(
    face: Color(0xFF3A3F8C),
    faceEnd: Color(0xFF1D2358),
    edge: Color(0xFF6B5BD6),
    pip: Color(0xFFEDE9FF),
    pipGlow: Color(0xFF8E6BFF),
    radiusFactor: 0.24,
    pipScale: 0.9,
    dividerAlpha: 0.28,
    aspect: 2.06,
    shadowBlur: 24,
    engraved: false,
    glowPips: true,
    bevel: true,
  );
}

/// A domino tile drawn with pips. [vertical] means long side up (doubles on the board).
class TileView extends StatelessWidget {
  const TileView({
    super.key,
    required this.tile,
    this.width = 54,
    this.vertical = false,
    this.selected = false,
    this.playable = true,
    this.faceDown = false,
    this.flip = false,
    this.skin,
  });

  final Tile? tile;
  final double width;
  final bool vertical;
  final bool selected;
  final bool playable;
  final bool faceDown;
  final bool flip;
  final TileSkin? skin;

  @override
  Widget build(BuildContext context) {
    final s = skin ?? AppColors.tileSkin;
    final w = width;
    final h = w * s.aspect;
    final tileSize = vertical ? Size(h, w) : Size(w, h);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      transform: Matrix4.translationValues(0, selected ? -14 : 0, 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(w * s.radiusFactor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: selected ? 0.45 : 0.30),
            blurRadius: selected ? s.shadowBlur * 1.6 : s.shadowBlur,
            offset: Offset(0, selected ? 12 : 6),
          ),
          if (selected)
            BoxShadow(color: AppColors.accent.withValues(alpha: 0.35), blurRadius: 26, spreadRadius: 1),
        ],
      ),
      child: SizedBox(
        width: tileSize.width,
        height: tileSize.height,
        child: CustomPaint(
        size: tileSize,
        painter: _TilePainter(tile: tile, vertical: vertical, faceDown: faceDown, skin: s, flip: flip),
        ),
      ),
    );
  }
}

class _TilePainter extends CustomPainter {
  _TilePainter({this.tile, required this.vertical, required this.faceDown, required this.skin, this.flip = false});
  final Tile? tile;
  final bool vertical;
  final bool faceDown;
  final bool flip;
  final TileSkin skin;

  static const Map<int, List<Offset>> _pips = {
    0: [],
    1: [Offset(0.5, 0.5)],
    2: [Offset(0.28, 0.28), Offset(0.72, 0.72)],
    3: [Offset(0.26, 0.26), Offset(0.5, 0.5), Offset(0.74, 0.74)],
    4: [Offset(0.28, 0.28), Offset(0.72, 0.28), Offset(0.28, 0.72), Offset(0.72, 0.72)],
    5: [Offset(0.26, 0.26), Offset(0.74, 0.26), Offset(0.5, 0.5), Offset(0.26, 0.74), Offset(0.74, 0.74)],
    6: [Offset(0.3, 0.22), Offset(0.7, 0.22), Offset(0.3, 0.5), Offset(0.7, 0.5), Offset(0.3, 0.78), Offset(0.7, 0.78)],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.shortestSide * skin.radiusFactor));
    if (faceDown) {
      canvas.drawRRect(rrect, Paint()..color = AppColors.surfaceHigh);
      final p = Paint()
        ..color = AppColors.line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawRRect(rrect.deflate(4), p);
      return;
    }

    // face
    final facePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [skin.face, skin.faceEnd],
      ).createShader(Offset.zero & size);
    canvas.drawRRect(rrect, facePaint);

    // outer edge
    canvas.drawRRect(
      rrect.deflate(0.5),
      Paint()
        ..color = skin.edge.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );

    if (skin.bevel) {
      final light = Paint()
        ..color = Colors.white.withValues(alpha: skin.glowPips ? 0.16 : 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;
      final dark = Paint()
        ..color = Colors.black.withValues(alpha: skin.glowPips ? 0.35 : 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;
      canvas.save();
      canvas.clipRRect(rrect);
      canvas.drawArc(Rect.fromCircle(center: Offset(size.width * 0.5, size.height * 0.35), radius: size.longestSide * 0.62), 3.35, 1.2, false, light);
      canvas.drawLine(const Offset(3, 0), Offset(3, size.height), light);
      canvas.drawLine(Offset(0, size.height - 3), Offset(size.width, size.height - 3), dark);
      canvas.restore();
    }

    final divider = Paint()
      ..color = skin.pip.withValues(alpha: skin.dividerAlpha)
      ..strokeWidth = skin.glowPips ? 1.2 : 1.6
      ..strokeCap = StrokeCap.round;
    final a = flip ? (tile?.b ?? 0) : (tile?.a ?? 0);
    final b = flip ? (tile?.a ?? 0) : (tile?.b ?? 0);
    if (vertical) {
      canvas.drawLine(Offset(size.width * 0.5, 7), Offset(size.width * 0.5, size.height - 7), divider);
      _drawFace(canvas, Rect.fromLTWH(0, 0, size.width, size.height / 2), a);
      _drawFace(canvas, Rect.fromLTWH(0, size.height / 2, size.width, size.height / 2), b);
    } else {
      canvas.drawLine(Offset(7, size.height * 0.5), Offset(size.width - 7, size.height * 0.5), divider);
      _drawFace(canvas, Rect.fromLTWH(0, 0, size.width, size.height / 2), a);
      _drawFace(canvas, Rect.fromLTWH(0, size.height / 2, size.width, size.height / 2), b);
    }
  }

  void _drawFace(Canvas canvas, Rect rect, int value) {
    final pips = _pips[value] ?? const [];
    final radius = rect.shortestSide * 0.105 * skin.pipScale;
    final inner = rect.deflate(rect.shortestSide * 0.18);
    for (final p in pips) {
      final c = Offset(inner.left + inner.width * p.dx, inner.top + inner.height * p.dy);
      if (skin.glowPips) {
        canvas.drawCircle(c, radius * 2.1, Paint()..color = skin.pipGlow.withValues(alpha: 0.55)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7));
        canvas.drawCircle(c, radius, Paint()..color = skin.pip);
      } else if (skin.engraved) {
        // carved: dark hole with a light rim at the bottom
        canvas.drawCircle(c, radius, Paint()..color = skin.pip);
        canvas.drawCircle(c, radius * 0.82, Paint()..color = skin.pip.withValues(alpha: 0.92));
        canvas.drawArc(
          Rect.fromCircle(center: c.translate(0, radius * 0.22), radius: radius * 1.02),
          0.35,
          2.4,
          false,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.55)
            ..style = PaintingStyle.stroke
            ..strokeWidth = radius * 0.26,
        );
      } else {
        canvas.drawCircle(c, radius, Paint()..color = skin.pip);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TilePainter old) =>
      old.tile != tile || old.vertical != vertical || old.faceDown != faceDown || old.skin != skin || old.flip != flip;
}

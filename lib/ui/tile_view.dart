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
    required this.shadowBlur,
    required this.shadowAlpha,
    required this.engraved,
    required this.glowPips,
  });

  final Color face;
  final Color faceEnd;
  final Color edge;
  final Color pip;
  final Color pipGlow;
  final double radiusFactor;
  final double pipScale;
  final double dividerAlpha;
  final double shadowBlur;
  final double shadowAlpha;
  final bool engraved;
  final bool glowPips;
}

class TileSkins {
  /// Plain white piece with crisp black pips - the reference look.
  static const felt = TileSkin(
    face: Color(0xFFF3EEEB),
    faceEnd: Color(0xFFEDE7E2),
    edge: Color(0xFFDAD3CE),
    pip: Color(0xFF101010),
    pipGlow: Color(0xFFFFFFFF),
    radiusFactor: 0.105,
    pipScale: 1.0,
    dividerAlpha: 0.19,
    shadowBlur: 2.2,
    shadowAlpha: 0.36,
    engraved: false,
    glowPips: false,
  );

  static const classic = TileSkin(
    face: Color(0xFFFBF6EA),
    faceEnd: Color(0xFFF1E9D8),
    edge: Color(0xFFCFC5AE),
    pip: Color(0xFF14181E),
    pipGlow: Color(0xFFFFFFFF),
    radiusFactor: 0.105,
    pipScale: 1.0,
    dividerAlpha: 0.20,
    shadowBlur: 10,
    shadowAlpha: 0.30,
    engraved: false,
    glowPips: false,
  );

  static const club = TileSkin(
    face: Color(0xFFFDF8E9),
    faceEnd: Color(0xFFEFE3C6),
    edge: Color(0xFFB39C6C),
    pip: Color(0xFF0E1F17),
    pipGlow: Color(0xFFFFFFFF),
    radiusFactor: 0.105,
    pipScale: 1.0,
    dividerAlpha: 0.30,
    shadowBlur: 14,
    shadowAlpha: 0.38,
    engraved: true,
    glowPips: false,
  );

  static const light = TileSkin(
    face: Color(0xFFFFFFFF),
    faceEnd: Color(0xFFF7F5F0),
    edge: Color(0xFFD9D5CB),
    pip: Color(0xFF15171B),
    pipGlow: Color(0xFFFFFFFF),
    radiusFactor: 0.11,
    pipScale: 0.92,
    dividerAlpha: 0.14,
    shadowBlur: 8,
    shadowAlpha: 0.16,
    engraved: false,
    glowPips: false,
  );

  static const bold = TileSkin(
    face: Color(0xFF414796),
    faceEnd: Color(0xFF232A63),
    edge: Color(0xFF8A79F0),
    pip: Color(0xFFF2EEFF),
    pipGlow: Color(0xFF9C7BFF),
    radiusFactor: 0.14,
    pipScale: 0.95,
    dividerAlpha: 0.22,
    shadowBlur: 18,
    shadowAlpha: 0.45,
    engraved: false,
    glowPips: true,
  );
}

/// A domino tile drawn with pips. [vertical] means portrait (long side up), which
/// is how a double stands on the board. Proportions are always exactly 2:1.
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
    this.dim = false,
    this.skin,
  });

  final Tile? tile;
  final double width;
  final bool vertical;
  final bool selected;
  final bool playable;
  final bool faceDown;
  final bool flip;
  final bool dim;
  final TileSkin? skin;

  @override
  Widget build(BuildContext context) {
    final s = skin ?? AppColors.tileSkin;
    final w = width;
    final tileSize = vertical ? Size(w, w * 2) : Size(w * 2, w);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
      transform: Matrix4.translationValues(0, selected ? -12 : 0, 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(w * s.radiusFactor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: selected ? (s.shadowAlpha + 0.08).clamp(0.0, 0.55) : s.shadowAlpha),
            blurRadius: selected ? s.shadowBlur * 1.4 : s.shadowBlur,
            offset: Offset(0, selected ? 6 : 1.4),
          ),
        ],
      ),
      child: SizedBox(
        width: tileSize.width,
        height: tileSize.height,
        child: CustomPaint(
          size: tileSize,
          painter: _TilePainter(tile: tile, vertical: vertical, faceDown: faceDown, skin: s, flip: flip, dim: dim),
        ),
      ),
    );
  }
}

class _TilePainter extends CustomPainter {
  _TilePainter({this.tile, required this.vertical, required this.faceDown, required this.skin, this.flip = false, this.dim = false});
  final Tile? tile;
  final bool vertical;
  final bool faceDown;
  final bool flip;
  final bool dim;
  final TileSkin skin;

  static const Map<int, List<Offset>> _pips = {
    0: [],
    1: [Offset(0.5, 0.5)],
    2: [Offset(0.235, 0.235), Offset(0.765, 0.765)],
    3: [Offset(0.235, 0.235), Offset(0.5, 0.5), Offset(0.765, 0.765)],
    4: [Offset(0.235, 0.235), Offset(0.765, 0.235), Offset(0.235, 0.765), Offset(0.765, 0.765)],
    5: [Offset(0.235, 0.235), Offset(0.765, 0.235), Offset(0.5, 0.5), Offset(0.235, 0.765), Offset(0.765, 0.765)],
    6: [Offset(0.235, 0.232), Offset(0.765, 0.232), Offset(0.235, 0.5), Offset(0.765, 0.5), Offset(0.235, 0.768), Offset(0.765, 0.768)],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.shortestSide;
    final rrect = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(unit * skin.radiusFactor));
    if (faceDown) {
      canvas.drawRRect(rrect, Paint()..color = AppColors.surfaceHigh);
      return;
    }

    final faceColor = dim ? const Color(0xFF7A7879) : skin.face;
    final pipColor = dim ? const Color(0xFF2B2A29) : skin.pip;
    canvas.drawRRect(rrect, Paint()..color = faceColor);

    // Divider: a thin grey line inset from the long edges, exactly as the
    // reference piece has it.
    final inset = unit * 0.10;
    final dividerPaint = Paint()
      ..color = Color.lerp(faceColor, pipColor, skin.dividerAlpha)!
      ..strokeWidth = (unit * 0.026).clamp(1.0, 3.0)
      ..strokeCap = StrokeCap.butt;
    final a = flip ? (tile?.b ?? 0) : (tile?.a ?? 0);
    final b = flip ? (tile?.a ?? 0) : (tile?.b ?? 0);
    if (vertical) {
      final y = size.height / 2;
      canvas.drawLine(Offset(inset, y), Offset(size.width - inset, y), dividerPaint);
      _drawFace(canvas, Rect.fromLTWH(0, 0, size.width, size.height / 2), a, pipColor);
      _drawFace(canvas, Rect.fromLTWH(0, size.height / 2, size.width, size.height / 2), b, pipColor);
    } else {
      final x = size.width / 2;
      canvas.drawLine(Offset(x, inset), Offset(x, size.height - inset), dividerPaint);
      _drawFace(canvas, Rect.fromLTWH(0, 0, size.width / 2, size.height), a, pipColor);
      _drawFace(canvas, Rect.fromLTWH(size.width / 2, 0, size.width / 2, size.height), b, pipColor);
    }
  }

  void _drawFace(Canvas canvas, Rect rect, int value, Color pipColor) {
    final pips = _pips[value] ?? const [];
    final radius = rect.shortestSide * 0.10 * skin.pipScale;
    for (final p in pips) {
      final c = Offset(rect.left + rect.width * p.dx, rect.top + rect.height * p.dy);
      if (skin.glowPips) {
        canvas.drawCircle(
          c,
          radius * 1.9,
          Paint()
            ..color = skin.pipGlow.withValues(alpha: 0.45)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
        );
      }
      // Punched pip: a soft shadow under it, then the hole itself.
      canvas.drawCircle(
        c.translate(radius * 0.10, radius * 0.14),
        radius * 1.02,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.16)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.34),
      );
      canvas.drawCircle(c, radius, Paint()..color = pipColor);
    }
  }

  @override
  bool shouldRepaint(covariant _TilePainter old) =>
      old.tile != tile || old.vertical != vertical || old.faceDown != faceDown || old.skin != skin || old.flip != flip || old.dim != dim;
}

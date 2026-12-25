import 'package:flutter/material.dart';
import '../theme.dart';
import '../i18n.dart';
import '../app.dart';

class ScreenBackground extends StatelessWidget {
  const ScreenBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.bgGradient,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -120,
            right: -80,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  AppColors.accent.withValues(alpha: 0.10),
                  Colors.transparent,
                ]),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class LangPill extends StatelessWidget {
  const LangPill({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => appLang.value = S.isAr ? 'en' : 'ar',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.translate_rounded, size: 16, color: AppColors.muted),
            const SizedBox(width: 6),
            Text(S.isAr ? 'EN' : 'ع', style: latinStyle(13, weight: FontWeight.w600, color: AppColors.text)),
          ],
        ),
      ),
    );
  }
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 30});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size * 1.55,
          decoration: BoxDecoration(
            color: AppColors.tile,
            borderRadius: BorderRadius.circular(6),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Column(
            children: [
              Expanded(child: Center(child: _dot(size))),
              Container(height: 1, color: AppColors.pip.withValues(alpha: 0.2)),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [_dot(size), const SizedBox(width: 3), _dot(size)],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Text('DOMINO', style: latinStyle(15, weight: FontWeight.w800, spacing: 3.2)),
      ],
    );
  }

  Widget _dot(double size) => Container(
        width: size * 0.13,
        height: size * 0.13,
        decoration: BoxDecoration(color: AppColors.pip, shape: BoxShape.circle),
      );
}

/// Shown while the room service cannot be reached: says the online part is
/// down instead of pretending it is a generic connection problem.
class RoomDownBanner extends StatelessWidget {
  const RoomDownBanner({super.key});

  @override
  Widget build(BuildContext context) {
    const tone = Color(0xFFFF7A66);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tone.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off_rounded, size: 15, color: tone),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              S.isAr
                  ? 'اللعب أونلاين واقف دلوقتي: السيرفر مش رادّ، بنحاول نوصله تاني. الأوفلاين شغال عادي.'
                  : 'Online play is down right now: the server is not responding, retrying. Offline play still works.',
              style: TextStyle(fontFamily: AppFonts.body, fontSize: 11.5, height: 1.35, color: tone),
            ),
          ),
        ],
      ),
    );
  }
}

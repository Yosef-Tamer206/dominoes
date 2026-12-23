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
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-0.6, -1.1),
          radius: 1.5,
          colors: [Color(0xFF161C25), AppColors.bg],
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
            const Icon(Icons.translate_rounded, size: 16, color: AppColors.muted),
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
        decoration: const BoxDecoration(color: AppColors.pip, shape: BoxShape.circle),
      );
}

import 'package:flutter/material.dart';

import '../heritage/core/theme.dart' as h;
import '../heritage/shared/animations.dart' as ha;

import '../heritage/shared/motifs.dart' as hm;

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: h.AppColors.deepNight,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  h.AppColors.deepNight,
                  h.AppColors.darkGreen,
                  h.AppColors.emerald,
                ],
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: hm.SongketPatternPainter(
                  color: h.alphaColor(h.AppColors.lightGold, 0.10),
                  step: 44,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const Spacer(),
                ha.FadeSlideIn(
                  offset: Offset.zero,
                  scaleFrom: 0.6,
                  curve: Curves.easeOutBack,
                  duration: const Duration(milliseconds: 800),
                  child: const ha.PulsingRings(
                    size: 96,
                    child: hm.PinangMateCrest(size: 96, animated: true),
                  ),
                ),
                const SizedBox(height: 8),
                ha.FadeSlideIn(
                  delay: const Duration(milliseconds: 300),
                  offset: const Offset(0, 14),
                  child: Text(
                    'PinangMate',
                    style: h.AppTheme.serif(
                      size: 38,
                      color: h.AppColors.warmIvory,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                ha.FadeSlideIn(
                  delay: const Duration(milliseconds: 500),
                  offset: const Offset(0, 14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: h.alphaColor(h.AppColors.deepNight, 0.4),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: h.alphaColor(h.AppColors.lightGold, 0.7),
                      ),
                    ),
                    child: Text(
                      'PESONA MELAYU · MODERN HERITAGE',
                      style: h.AppTheme.sans(
                        size: 10.5,
                        weight: FontWeight.w800,
                        color: h.AppColors.lightGold,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      h.AppColors.lightGold,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Menjelajah Tanjungpinang & Kepulauan Riau',
                  style: h.AppTheme.sans(
                    size: 12,
                    color: h.alphaColor(h.AppColors.warmIvory, 0.82),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
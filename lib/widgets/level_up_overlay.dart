import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_layout.dart';

class LevelUpOverlay extends StatelessWidget {
  final int newLevel;
  final VoidCallback onComplete;

  const LevelUpOverlay({
    super.key,
    required this.newLevel,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    // Auto-dismiss after animation
    Future.delayed(const Duration(seconds: 3), onComplete);

    return Material(
      color: Colors.black87,
      child: Stack(
        children: [
          // Confetti particles
          ...List.generate(40, (index) {
            final random = index % 4;
            final colors = [
              AppColors.primary,
              AppColors.accent,
              AppColors.warning,
              AppColors.secondary,
            ];
            return Positioned(
              left: (index * 27.0) % MediaQuery.of(context).size.width,
              top: -20,
              child: Container(
                width: 6 + (index % 4) * 2.0,
                height: 6 + (index % 4) * 2.0,
                decoration: BoxDecoration(
                  color: colors[random],
                  borderRadius: BorderRadius.circular(index % 2 == 0 ? 2 : 20),
                ),
              )
                  .animate(
                    delay: Duration(milliseconds: index * 40),
                  )
                  .slideY(
                    begin: 0,
                    end: 4 + (index % 6) * 0.5,
                    duration: Duration(milliseconds: 1000 + index * 60),
                    curve: Curves.easeOut,
                  )
                  .rotate(
                    begin: 0,
                    end: (index % 2 == 0 ? 2 : -2).toDouble(),
                    duration: Duration(milliseconds: 1000 + index * 60),
                  )
                  .fadeOut(
                    delay: Duration(milliseconds: 500 + index * 40),
                    duration: 500.ms,
                  ),
            );
          }),

          // Center content
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Star burst
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.4),
                        blurRadius: 40,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: const Center(
                    child:
                        Icon(Icons.star_rounded, size: 50, color: Colors.amber),
                  ),
                )
                    .animate()
                    .scale(
                      begin: const Offset(0, 0),
                      end: const Offset(1, 1),
                      duration: 600.ms,
                      curve: Curves.elasticOut,
                    )
                    .then()
                    .shimmer(duration: 800.ms),

                const SizedBox(height: 30),

                // LEVEL UP text
                Text(
                  'LEVEL UP!',
                  style: GoogleFonts.manrope(
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                    foreground: Paint()
                      ..shader = AppColors.xpGradient.createShader(
                        const Rect.fromLTWH(0, 0, 250, 50),
                      ),
                    letterSpacing: 4,
                  ),
                ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.3, end: 0),

                const SizedBox(height: 10),

                // Level number
                Text(
                  'Level $newLevel',
                  style: GoogleFonts.manrope(
                    fontSize: 48,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ).animate().fadeIn(delay: 500.ms).scale(
                    begin: const Offset(0.5, 0.5), curve: Curves.elasticOut),

                const SizedBox(height: 20),

                // New unlocks
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Text(
                    'New features unlocked! ',
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ).animate().fadeIn(delay: 700.ms).slideY(begin: 0.2),
              ],
            ),
          ),

          // Tap to dismiss
          Positioned.fill(
            child: GestureDetector(
              onTap: onComplete,
              child: Container(color: Colors.transparent),
            ),
          ),
        ],
      ),
    );
  }
}

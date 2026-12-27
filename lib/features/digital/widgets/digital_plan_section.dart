import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_layout.dart';
import '../../../core/theme/app_theme_colors.dart';
import '../../../core/utils/text_clean.dart';

/// Screen-time plan UI: create-plan CTA (or locked state without usage
/// access) and, once a plan exists, per-category target bars plus the
/// weekly step checklist. Generation/clearing stay in the parent screen;
/// this widget only renders state and forwards taps.
class DigitalPlanSection extends StatelessWidget {
  final Map<String, dynamic> plan;
  final Map<String, int> actualAvg;
  final bool hasAccess;
  final bool planBusy;
  final VoidCallback onGeneratePlan;
  final VoidCallback onClearPlan;
  final VoidCallback onAccessDenied;
  final ValueChanged<int> onToggleStep;

  const DigitalPlanSection({
    super.key,
    required this.plan,
    required this.actualAvg,
    required this.hasAccess,
    required this.planBusy,
    required this.onGeneratePlan,
    required this.onClearPlan,
    required this.onAccessDenied,
    required this.onToggleStep,
  });

  String _plain(String s) => plainText(s);

  Widget _hairline(BuildContext context) => Divider(
      height: 1,
      thickness: 0.5,
      color: AppThemeColors.border(context).withValues(alpha: 0.6));

  Widget _planCategoryRow(
      BuildContext context, String label, int actual, int target) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppLayout.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label,
                  softWrap: true,
                  style: GoogleFonts.manrope(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppThemeColors.text(context))),
              Text(_plain('$actual m avg'),
                  style: GoogleFonts.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: AppThemeColors.textSecondary(context))),
            ],
          ),
          const SizedBox(height: 6),
          _planBar(context, actual, target),
          const SizedBox(height: 4),
          Text(_plain('Target $target m/day'),
              style: GoogleFonts.manrope(
                  fontSize: 10, color: AppThemeColors.textTertiary(context))),
        ],
      ),
    );
  }

  /// Dual-layer bar: actual fill on a track, with a thin marker line at the
  /// target position on the same scale (target = full track when under cap).
  Widget _planBar(BuildContext context, int actualAvgValue, int target) {
    var scale = actualAvgValue > target ? actualAvgValue : target;
    if (scale < 1) scale = 1;
    final fillFrac = (actualAvgValue / scale).clamp(0.0, 1.0);
    final markFrac = (target / scale).clamp(0.0, 1.0);
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth;
      return SizedBox(
        height: 12,
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            Container(
              width: double.infinity,
              height: 5,
              decoration: BoxDecoration(
                color: AppThemeColors.border(context).withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            Container(
              width: w * fillFrac,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            Positioned(
              left: ((w * markFrac) - 1).clamp(0.0, w - 2),
              child: Container(
                width: 2,
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.warning,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _planStepRow(BuildContext context, int i, String text, bool done) {
    return InkWell(
      onTap: () => onToggleStep(i),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppLayout.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 28,
              child: Text((i + 1).toString().padLeft(2, '0'),
                  style: GoogleFonts.manrope(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.5,
                      color: done
                          ? AppThemeColors.textTertiary(context)
                          : AppColors.primary)),
            ),
            const SizedBox(width: 8),
            Container(
              width: 18,
              height: 18,
              margin: const EdgeInsets.only(top: 1),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: done
                        ? AppColors.success
                        : AppThemeColors.borderBright(context),
                    width: 1.5),
                color: done
                    ? AppColors.success.withValues(alpha: 0.15)
                    : Colors.transparent,
              ),
              child: done
                  ? const Icon(Icons.check_rounded,
                      size: 12, color: AppColors.success)
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(text,
                  softWrap: true,
                  style: GoogleFonts.manrope(
                      fontSize: 13.5,
                      height: 1.4,
                      decoration: done
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      color: done
                          ? AppThemeColors.textTertiary(context)
                          : AppThemeColors.text(context))),
            ),
          ],
        ),
      ),
    ).animate(delay: (60.ms * i)).fadeIn(duration: 320.ms).slideY(
          begin: 0.1,
          end: 0,
          duration: 320.ms,
          curve: Curves.easeOut,
        );
  }

  @override
  Widget build(BuildContext context) {
    if (plan.isEmpty && !hasAccess) {
      return Opacity(
        opacity: 0.45,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onAccessDenied,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Build my screen time plan',
                  softWrap: true,
                  style: GoogleFonts.manrope(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppThemeColors.text(context))),
              const SizedBox(height: 4),
              Text('Based on your real usage from this week.',
                  softWrap: true,
                  style: GoogleFonts.manrope(
                      fontSize: 12,
                      height: 1.45,
                      color: AppThemeColors.textSecondary(context))),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.primary,
                    disabledForegroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.pill)),
                  ),
                  child: Text('Create plan',
                      style: GoogleFonts.manrope(
                          fontSize: 14, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (plan.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Build my screen time plan',
              softWrap: true,
              style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppThemeColors.text(context))),
          const SizedBox(height: 4),
          Text('Based on your real usage from this week.',
              softWrap: true,
              style: GoogleFonts.manrope(
                  fontSize: 12,
                  height: 1.45,
                  color: AppThemeColors.textSecondary(context))),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: planBusy ? null : onGeneratePlan,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                disabledBackgroundColor:
                    AppColors.primary.withValues(alpha: 0.6),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill)),
              ),
              child: planBusy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : Text('Create plan',
                      style: GoogleFonts.manrope(
                          fontSize: 14, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      );
    }
    final targets = Map<String, dynamic>.from((plan['targets'] as Map?) ?? {});
    int tgt(String k) => ((targets[k] as num?) ?? 0).toInt();
    final steps = ((plan['steps'] as List?) ?? const <dynamic>[])
        .map((e) => _plain(e.toString()))
        .where((e) => e.isNotEmpty)
        .toList();
    final note = _plain((plan['note'] ?? '').toString());
    final done = ((plan['doneSteps'] as List?) ?? const <dynamic>[])
        .map((e) => (e as num).toInt())
        .toSet();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(note,
            softWrap: true,
            style: GoogleFonts.manrope(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                height: 1.45,
                color: AppThemeColors.text(context))),
        const SizedBox(height: AppLayout.sm),
        _planCategoryRow(
            context, 'Social', actualAvg['social'] ?? 0, tgt('social')),
        _hairline(context),
        _planCategoryRow(
            context, 'Gaming', actualAvg['gaming'] ?? 0, tgt('gaming')),
        _hairline(context),
        _planCategoryRow(
            context, 'YouTube', actualAvg['youtube'] ?? 0, tgt('youtube')),
        const SizedBox(height: AppLayout.lg),
        Padding(
          padding: const EdgeInsets.only(bottom: AppLayout.md),
          child: Text('THIS WEEK',
              softWrap: true,
              style: GoogleFonts.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.6,
                  color: AppThemeColors.textTertiary(context))),
        ),
        for (var i = 0; i < steps.length; i++)
          _planStepRow(context, i, steps[i], done.contains(i)),
        Row(
          children: [
            TextButton(
              onPressed: !hasAccess
                  ? onAccessDenied
                  : (planBusy ? null : onGeneratePlan),
              style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
              child: Text('New plan',
                  style: GoogleFonts.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: !hasAccess
                          ? AppThemeColors.textTertiary(context)
                          : AppColors.primary)),
            ),
            const Spacer(),
            TextButton(
              onPressed: planBusy ? null : onClearPlan,
              style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
              child: Text('Clear',
                  style: GoogleFonts.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.danger)),
            ),
          ],
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/navigation/route_transitions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_layout.dart';
import '../../../core/theme/app_theme_colors.dart';
import '../../focus/focus_screen.dart';
import '../../journey/journey_screen.dart';

/// One row in Today's quest list. Tapping the check completes inline
/// (with a brief celebration pulse); tapping the row opens the detail
/// sheet with the same completion action plus context shortcuts.
class QuestRow extends StatefulWidget {
  final Map<String, dynamic> quest;
  final VoidCallback onComplete;

  const QuestRow({super.key, required this.quest, required this.onComplete});

  @override
  State<QuestRow> createState() => _QuestRowState();
}

class _QuestRowState extends State<QuestRow> {
  static final RegExp _studyWords = RegExp(
      r'\b(study|homework|exam|assignment|chapter|revise)\b',
      caseSensitive: false);

  bool _celebrating = false;

  bool get _isMission =>
      (widget.quest['kind'] as String? ?? 'task') == 'mission';

  void _handleCheck() {
    if (_celebrating) return;
    if (_isMission) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }
    setState(() => _celebrating = true);
    Future.delayed(const Duration(milliseconds: 120), () {
      if (mounted) setState(() => _celebrating = false);
    });
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) widget.onComplete();
    });
  }

  @override
  Widget build(BuildContext context) {
    final quest = widget.quest;
    final subtitle = quest['subtitle'] as String?;
    final xp = (quest['xp'] as num).toInt();

    Color checkColor = AppColors.primary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _openSheet(context),
          child: Row(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _handleCheck,
                child: SizedBox(
                  width: 52,
                  height: 56,
                  child: Center(
                    child: AnimatedScale(
                      scale: !_celebrating ? 1.0 : 1.15,
                      duration:
                          Duration(milliseconds: _celebrating ? 120 : 130),
                      curve: Curves.easeOut,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        curve: Curves.easeOut,
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _celebrating
                              ? checkColor
                              : checkColor.withValues(alpha: 0.08),
                          border: Border.all(
                            color: checkColor.withValues(
                                alpha: _celebrating ? 1.0 : 0.55),
                            width: 1.6,
                          ),
                        ),
                        child: _celebrating
                            ? const Icon(Icons.check_rounded,
                                size: 17, color: Colors.white)
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        quest['title'] as String? ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppType.title(context).copyWith(fontSize: 15),
                      ),
                      if (subtitle != null && subtitle.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.bodySmall(context),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '+$xp XP',
                style: AppType.label(context).copyWith(
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openSheet(BuildContext context) {
    final quest = widget.quest;
    final kind = quest['kind'] as String? ?? 'task';
    final title = quest['title'] as String? ?? '';
    final subtitle = quest['subtitle'] as String?;
    final xp = (quest['xp'] as num).toInt();
    final studyLike = _studyWords.hasMatch(title);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppThemeColors.surface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (sheetContext) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppThemeColors.border(sheetContext),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppLayout.pageHorizontal,
                    AppLayout.lg, AppLayout.pageHorizontal, AppLayout.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      softWrap: true,
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppThemeColors.text(sheetContext),
                      ),
                    ),
                    if (subtitle != null && subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.manrope(
                          fontSize: 12,
                          color: AppThemeColors.textTertiary(sheetContext),
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      '+$xp XP',
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accent,
                      ),
                    ),
                    Divider(
                      height: 24,
                      thickness: 0.5,
                      color: AppThemeColors.border(sheetContext),
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          HapticFeedback.lightImpact();
                          widget.onComplete();
                        },
                        child: Text('Mark done',
                            style: GoogleFonts.manrope(
                                fontSize: 14, fontWeight: FontWeight.w600)),
                      ),
                    ),
                    if (kind == 'mission')
                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                            Navigator.push(context,
                                SlideUpRoute(page: const JourneyScreen()));
                          },
                          child: Text('View program',
                              style: GoogleFonts.manrope(fontSize: 13)),
                        ),
                      ),
                    if (studyLike)
                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                            Navigator.push(context,
                                SlideUpRoute(page: const FocusScreen()));
                          },
                          child: Text('Start Focus timer',
                              style: GoogleFonts.manrope(fontSize: 13)),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

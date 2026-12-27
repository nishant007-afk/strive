import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/utils/coach_brain.dart';
import '../../data/providers/app_state.dart';

/// Coach input area: contextual quick chips (shown at conversation
/// start) plus the message composer bar.
class CoachComposer extends StatelessWidget {
  final TextEditingController controller;
  final AppState appState;
  final bool isSending;
  final bool showChips;
  final VoidCallback onSend;
  final ValueChanged<String> onQuickSend;

  const CoachComposer({
    super.key,
    required this.controller,
    required this.appState,
    required this.isSending,
    required this.showChips,
    required this.onSend,
    required this.onQuickSend,
  });

  Widget _quickChips(BuildContext context) {
    final facts = CoachBrain.build(appState);
    final chips = <String>[
      if (facts['examsSoon'] != null) 'Plan my revision',
      if ((facts['overdueCount'] as num).toInt() > 0) 'Clear my backlog',
      if ((facts['habitRate'] as num).toDouble() < 0.5) 'Fix my routines',
      'How am I doing?',
      'Make me a plan',
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppLayout.pageHorizontal, 4, AppLayout.pageHorizontal, 0),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final chip in chips)
            InkWell(
              onTap: () => onQuickSend(chip),
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(
                      color: AppThemeColors.border(context), width: 1),
                ),
                child: Text(
                  chip,
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppThemeColors.textTertiary(context),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _inputBar(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.symmetric(
            horizontal: AppLayout.pageHorizontal, vertical: 10),
        padding: const EdgeInsets.all(6),
        constraints: const BoxConstraints(minHeight: 60),
        decoration: BoxDecoration(
          color: AppThemeColors.surface(context),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppThemeColors.border(context), width: 1),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 5,
                style: GoogleFonts.manrope(
                    color: AppThemeColors.text(context), fontSize: 14),
                onSubmitted: (_) => onSend(),
                decoration: InputDecoration(
                  hintText: 'Ask your coach',
                  hintStyle: GoogleFonts.manrope(
                      color: AppThemeColors.textTertiary(context)),
                  filled: false,
                  border: InputBorder.none,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                ),
              ),
            ),
            const SizedBox(width: 6),
            SizedBox(
              width: 44,
              height: 44,
              child: FilledButton(
                onPressed: isSending ? null : onSend,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.zero,
                  shape: const CircleBorder(),
                ),
                child: const Icon(Icons.arrow_upward_rounded, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showChips) _quickChips(context),
        _inputBar(context),
      ],
    );
  }
}

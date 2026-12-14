import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme_colors.dart';

class AssistantBlock extends StatelessWidget {
  final String text;
  final bool showAvatar;

  const AssistantBlock({
    super.key,
    required this.text,
    this.showAvatar = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showAvatar) ...[
            CircleAvatar(
              radius: 14,
              backgroundColor: AppColors.primary.withValues(alpha: .15),
              child: const Icon(
                Icons.shield_rounded,
                size: 15,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
          ] else
            const SizedBox(width: 38),
          Expanded(
            child: SelectableText(
              text,
              style: GoogleFonts.poppins(
                fontSize: 14.5,
                height: 1.55,
                color: AppThemeColors.text(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class UserBubble extends StatelessWidget {
  final String text;

  const UserBubble({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppThemeColors.textTertiary(context).withValues(alpha: .13),
            borderRadius: BorderRadius.circular(18),
          ),
          child: SelectableText(
            text,
            style: GoogleFonts.poppins(
              fontSize: 14.5,
              height: 1.55,
              color: AppThemeColors.text(context),
            ),
          ),
        ),
      ),
    );
  }
}

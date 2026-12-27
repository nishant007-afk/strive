import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme_colors.dart';
import 'package:strive/core/theme/app_layout.dart';

/// Screen-time access row: checking spinner, grant-access CTA, or the
/// connected state with a manual sync action.
class ScreenTimeAccessSection extends StatelessWidget {
  final bool checking;
  final bool hasAccess;
  final VoidCallback onOpenSettings;
  final VoidCallback onSync;

  const ScreenTimeAccessSection({
    super.key,
    required this.checking,
    required this.hasAccess,
    required this.onOpenSettings,
    required this.onSync,
  });

  @override
  Widget build(BuildContext context) {
    if (checking) {
      return Row(
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 10),
          Text('Checking access...',
              style: GoogleFonts.manrope(
                  fontSize: 13, color: AppThemeColors.textSecondary(context))),
        ],
      );
    }
    if (!hasAccess) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Share app usage',
              softWrap: true,
              style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppThemeColors.text(context))),
          const SizedBox(height: 4),
          Text(
              'Used to track your screen time automatically. Stays on this device.',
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
              onPressed: onOpenSettings,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill)),
              ),
              child: Text('Allow access',
                  style: GoogleFonts.manrope(
                      fontSize: 14, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      );
    }
    return Row(
      children: [
        const Icon(Icons.check_circle_rounded,
            size: 20, color: AppColors.success),
        const SizedBox(width: 10),
        Expanded(
          child: Text('Screen time connected',
              softWrap: true,
              style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppThemeColors.text(context))),
        ),
        TextButton(
          onPressed: onSync,
          style: TextButton.styleFrom(
            minimumSize: const Size(0, 48),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          ),
          child: Text('Sync today',
              style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary)),
        ),
      ],
    );
  }
}

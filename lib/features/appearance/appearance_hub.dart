import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../core/navigation/route_transitions.dart';
import 'outfit_check_screen.dart';
import 'wardrobe_screen.dart';
import 'skincare_screen.dart';
import 'grooming_screen.dart';

class AppearanceHub extends StatelessWidget {
  const AppearanceHub({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeColors.background(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppThemeColors.card(context),
              shape: BoxShape.circle,
              border:
                  Border.all(color: AppThemeColors.border(context), width: 1),
            ),
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              icon: Icon(Icons.arrow_back_ios_new_rounded,
                  size: 17, color: AppThemeColors.text(context)),
            ),
          ),
        ),
        title: Text('Appearance', style: AppType.h1(context)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppLayout.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Eyebrow('Start here'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _HubTile(
                      label: 'Appearance',
                      caption: 'Rate today\u2019s look.',
                      onTap: () => Navigator.push(context,
                          SlideUpRoute(page: const OutfitCheckScreen())),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _HubTile(
                      label: 'Style',
                      caption: 'Build your rotation.',
                      onTap: () => Navigator.push(
                          context, SlideUpRoute(page: const WardrobeScreen())),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              const _Eyebrow('Maintenance'),
              const SizedBox(height: 4),
              _ToolRow(
                label: 'Skincare',
                onTap: () => Navigator.push(
                    context, SlideUpRoute(page: const SkincareScreen())),
              ),
              const SizedBox(height: 12),
              _ToolRow(
                label: 'Grooming',
                onTap: () => Navigator.push(
                    context, SlideUpRoute(page: const GroomingScreen())),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _HubTile extends StatelessWidget {
  final String label;
  final String caption;
  final VoidCallback onTap;

  const _HubTile({
    required this.label,
    required this.caption,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppThemeColors.card(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        side: BorderSide(color: AppThemeColors.border(context), width: 1),
      ),
      elevation: AppThemeColors.isDark(context) ? 0 : 1,
      shadowColor: Colors.black.withValues(alpha: 0.06),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 172,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label,
                  softWrap: true,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.h1(context).copyWith(height: 1.05)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(caption,
                        softWrap: true,
                        style: GoogleFonts.manrope(
                            fontSize: 12,
                            height: 1.35,
                            color: AppThemeColors.textTertiary(context))),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.arrow_forward_rounded,
                        size: 18, color: Colors.white),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolRow extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _ToolRow({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      borderRadius: AppRadius.lg,
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: AppType.title(context)),
          ),
          Icon(Icons.arrow_forward_ios_rounded,
              size: 15, color: AppThemeColors.textTertiary(context)),
        ],
      ),
    );
  }
}

class _Eyebrow extends StatelessWidget {
  final String title;

  const _Eyebrow(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(title, style: AppType.title(context));
  }
}

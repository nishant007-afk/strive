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
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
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
        title: Text('Appearance',
            style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: AppThemeColors.text(context))),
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
                      onTap: () => Navigator.push(context,
                          SlideUpRoute(page: const WardrobeScreen())),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              const _Eyebrow('Maintenance'),
              const SizedBox(height: 4),
              _ToolRow(
                index: '01',
                tick: AppColors.secondary,
                label: 'Skincare',
                onTap: () => Navigator.push(
                    context, SlideUpRoute(page: const SkincareScreen())),
              ),
              const SizedBox(height: 12),
              _ToolRow(
                index: '02',
                tick: AppColors.warning,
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
        borderRadius: BorderRadius.circular(24),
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
                  style: GoogleFonts.poppins(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      height: 1.05,
                      color: AppThemeColors.text(context))),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(caption,
                        softWrap: true,
                        style: GoogleFonts.poppins(
                            fontSize: 12,
                            height: 1.35,
                            color:
                                AppThemeColors.textTertiary(context))),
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
  final String index;
  final Color tick;
  final String label;
  final VoidCallback onTap;

  const _ToolRow({
    required this.index,
    required this.tick,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      showShadow: true,
      borderRadius: 20,
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tick.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Text(index,
                style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: tick)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(label,
                softWrap: true,
                style: GoogleFonts.poppins(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AppThemeColors.text(context))),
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
    return Text(title,
        style: GoogleFonts.poppins(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            color: AppThemeColors.text(context)));
  }
}

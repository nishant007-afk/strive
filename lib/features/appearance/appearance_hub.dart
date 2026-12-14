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
        title: Text('Appearance',
            style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppThemeColors.text(context))),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppLayout.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Eyebrow('Start Here'),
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
              const AppDivider(),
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
      borderRadius: BorderRadius.circular(20),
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
                  Icon(Icons.arrow_forward_rounded,
                      size: 20, color: AppColors.primary),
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
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Row(
            children: [
              Container(width: 3, height: 18, color: tick),
              const SizedBox(width: 14),
              Text(index,
                  style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: AppThemeColors.textTertiary(context))),
              const SizedBox(width: 12),
              Expanded(
                child: Text(label,
                    softWrap: true,
                    style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppThemeColors.text(context))),
              ),
              Icon(Icons.arrow_forward_ios_rounded,
                  size: 14, color: AppThemeColors.textTertiary(context)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Eyebrow extends StatelessWidget {
  final String title;

  const _Eyebrow(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(title.toUpperCase(),
        style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: AppThemeColors.textTertiary(context)));
  }
}

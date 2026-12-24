import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../data/providers/app_state.dart';

class RecoveryScreen extends StatelessWidget {
  const RecoveryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeColors.background(context),
      appBar: AppBar(
        backgroundColor: AppThemeColors.background(context),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: AppThemeColors.text(context)),
        ),
        title: Text('Recovery Mode',
            style: GoogleFonts.manrope(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppThemeColors.text(context))),
      ),
      body: Consumer<AppState>(
        builder: (context, appState, _) {
          final user = appState.currentUser;
          final streak = user?.currentStreak ?? 0;
          final comebackPlan = appState.comebackPlan;

          return ListView(
            padding: AppLayout.pagePadding,
            children: [
              // Header
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppThemeColors.card(context),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                      color: AppThemeColors.border(context), width: 0.5),
                ),
                child: Column(
                  children: [
                    Icon(Icons.refresh_rounded,
                        color: AppColors.primary, size: 40),
                    const SizedBox(height: 12),
                    Text("You've been away for $streak days",
                        style: GoogleFonts.manrope(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppThemeColors.text(context))),
                    const SizedBox(height: 6),
                    Text("Start again with the 3-day plan below.",
                        style: GoogleFonts.manrope(
                            fontSize: 14,
                            color: AppThemeColors.textSecondary(context),
                            height: 1.4),
                        textAlign: TextAlign.center),
                  ],
                ),
              ),
              const SizedBox(height: AppLayout.xl),

              const SectionTitle('3-Day Comeback Plan',
                  padding: EdgeInsets.zero),
              const SizedBox(height: AppLayout.md),

              ..._buildComebackItems(context, comebackPlan),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildComebackItems(BuildContext context, List<String> plan) {
    final items = <Widget>[];
    for (var i = 0; i < plan.length; i++) {
      items.add(Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        color: Colors.transparent,
        child: Row(
          children: [
            Expanded(
                child: Text(plan[i],
                    style: GoogleFonts.manrope(
                        fontSize: 14, color: AppThemeColors.text(context)))),
          ],
        ),
      ));
      if (i < plan.length - 1) {
        items.add(const AppDivider(inset: false));
      }
    }
    return items;
  }
}

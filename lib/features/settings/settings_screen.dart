import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../data/providers/app_state.dart';
import '../../widgets/animated_button.dart';
import '../../widgets/daily_switch.dart';
import '../../widgets/strive_logo.dart';
import '../../core/theme/app_layout.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/sync_service.dart';
import '../../core/services/backup_service.dart';
import '../auth/signup_screen.dart';
import 'help_tutorial_screen.dart';

class _Eyebrow extends StatelessWidget {
  final String text;
  final String index;
  const _Eyebrow(this.text, {this.index = ''});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      softWrap: false,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppType.title(context),
    );
  }
}

Widget _hairline(BuildContext context) => Divider(
    height: 1,
    thickness: 0.5,
    color: AppThemeColors.border(context).withValues(alpha: 0.6));

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeColors.background(context),
      body: SafeArea(
        child: Consumer<AppState>(
          builder: (context, appState, _) {
            return ListView(
              padding: AppLayout.pagePadding,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppThemeColors.card(context),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: AppThemeColors.border(context), width: 1),
                    ),
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                      constraints:
                          const BoxConstraints(minWidth: 44, minHeight: 44),
                      icon: Icon(Icons.arrow_back_ios_new_rounded,
                          color: AppThemeColors.text(context), size: 20),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Settings', style: AppType.h1(context)),
                const SizedBox(height: 28),
                _Eyebrow('Account', index: '01'),
                const SizedBox(height: 12),
                AppSurface(
                  borderRadius: 24,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: _buildAccountRow(context, appState),
                ),
                const SizedBox(height: 28),
                _Eyebrow('Preferences', index: '02'),
                const SizedBox(height: 12),
                AppSurface(
                  borderRadius: 24,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildThemeSelector(context, appState),
                      const SizedBox(height: 8),
                      _buildSwitchRow(
                          'Push Notifications',
                          appState.pushNotifications,
                          (v) => appState.setPushNotifications(v),
                          context),
                      _hairline(context),
                      _buildSwitchRow(
                          'Habit Reminders',
                          appState.habitReminders,
                          (v) => appState.setHabitReminders(v),
                          context),
                      _hairline(context),
                      _buildSwitchRow(
                          'Daily Motivation',
                          appState.dailyMotivation,
                          (v) => appState.setDailyMotivation(v),
                          context),
                      _hairline(context),
                      _buildSwitchRow('Insights', appState.aiInsights,
                          (v) => appState.setAiInsights(v), context),
                      _hairline(context),
                      _buildSwitchRow('Streak Freeze',
                          appState.streakFreeze,
                          (v) => appState.setStreakFreeze(v),
                          context),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                _Eyebrow('Data', index: '03'),
                const SizedBox(height: 12),
                AppSurface(
                  borderRadius: 24,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Column(
                    children: [
                      _buildNavRow('Export backup', context,
                          () => BackupService.export(context, appState),
                          icon: Icons.ios_share_rounded),
                      _hairline(context),
                      _buildNavRow('Import backup', context,
                          () => BackupService.import(context, appState),
                          icon: Icons.file_download_outlined),
                      _hairline(context),
                      _buildNavRow('Clear All Data', context,
                          () => _confirmClearAllData(context),
                          color: AppColors.danger,
                          icon: Icons.delete_outline_rounded),
                      _hairline(context),
                      _buildNavRow('Delete account', context,
                          () => _confirmDeleteAccount(context, appState),
                          color: AppColors.danger,
                          icon: Icons.person_remove_outlined),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                _Eyebrow('Support', index: '04'),
                const SizedBox(height: 12),
                AppSurface(
                  borderRadius: 24,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Column(
                    children: [
                      _buildNavRow('Help & Tutorials', context,
                          () => _openPage(context, const HelpTutorialScreen()),
                          icon: Icons.help_outline_rounded),
                      _hairline(context),
                      _buildNavRow('Contact Us', context,
                          () => _openPage(context, const _ContactPage()),
                          icon: Icons.mail_outline_rounded),
                      _hairline(context),
                      _buildNavRow('Suggestions', context,
                          () => _openPage(context, const _SuggestionsPage()),
                          icon: Icons.lightbulb_outline_rounded),
                      _hairline(context),
                      _buildNavRow('About Strive', context,
                          () => _openPage(context, const _AboutPage()),
                          icon: Icons.info_outline_rounded),
                      _hairline(context),
                      _buildNavRow('Privacy Policy', context,
                          () => _openPage(context, const _PrivacyPolicyPage()),
                          icon: Icons.shield_outlined),
                      _hairline(context),
                      _buildNavRow('Terms of Service', context,
                          () => _openPage(context, const _TermsPage()),
                          icon: Icons.description_outlined),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                Center(
                  child: Text(
                      'Strive \u00B7 Version ${AppConstants.appVersion}',
                      style: GoogleFonts.manrope(
                          fontSize: 11,
                          letterSpacing: 0.3,
                          color: AppThemeColors.textTertiary(context))),
                ),
                const SizedBox(height: 4),
                Center(
                  child: Text('Copyright 2026 Nishant Dahal',
                      style: GoogleFonts.manrope(
                          fontSize: 11,
                          letterSpacing: 0.3,
                          color: AppThemeColors.textTertiary(context))),
                ),
                const SizedBox(height: 24),
              ],
            );
          },
        ),
      ),
    );
  }

  void _openPage(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  Widget _buildAccountRow(BuildContext context, AppState appState) {
    final email = appState.authEmail ?? '';
    final initial = email.isEmpty ? '?' : email[0].toUpperCase();
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withValues(alpha: 0.12),
            ),
            child: Text(initial,
                style: GoogleFonts.manrope(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              email,
              maxLines: 1,
              softWrap: true,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppThemeColors.text(context)),
            ),
          ),
          TextButton(
            onPressed: () => _signOut(context),
            style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(48, 48),
                tapTargetSize: MaterialTapTargetSize.padded),
            child: Text('Sign out',
                style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.danger)),
          ),
        ],
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    await AuthService.signOut();
    if (!context.mounted) return;
    await context.read<AppState>().setAuthEmail(null);
    if (!context.mounted) return;
    await context.read<AppState>().handleSignedOut();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const SignupScreen()),
      (route) => false,
    );
  }

  Widget _buildThemeSelector(BuildContext context, AppState appState) {
    Widget segment(String label, IconData icon, ThemeMode mode) {
      final selected = appState.themeMode == mode;
      return Expanded(
        child: GestureDetector(
          onTap: () => appState.setThemeMode(mode),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            height: 46,
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon,
                    size: 16,
                    color: selected
                        ? Colors.white
                        : AppThemeColors.textSecondary(context)),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(label,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.manrope(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? Colors.white
                              : AppThemeColors.textSecondary(context))),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppThemeColors.border(context).withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        children: [
          segment('Dark', Icons.dark_mode_outlined, ThemeMode.dark),
          segment('Light', Icons.light_mode_outlined, ThemeMode.light),
          segment('Device', Icons.phone_android_outlined, ThemeMode.system),
        ],
      ),
    );
  }

  Widget _buildSwitchRow(String label, bool value, ValueChanged<bool> onChanged,
      BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                softWrap: true,
                style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppThemeColors.text(context))),
          ),
          DailySwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  Widget _buildNavRow(String label, BuildContext context, VoidCallback onTap,
      {Color? color, IconData? icon}) {
    final tint = color ?? AppColors.primary;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Row(
            children: [
              if (icon != null) ...[
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: tint.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 18, color: tint),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(label,
                    softWrap: true,
                    style: GoogleFonts.manrope(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: color ?? AppThemeColors.text(context))),
              ),
              Icon(Icons.arrow_forward_rounded,
                  size: 18, color: AppThemeColors.textTertiary(context)),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmClearAllData(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppThemeColors.card(dialogContext),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
        title: Text('Clear All Data?',
            style: GoogleFonts.manrope(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.danger)),
        content: Text(
            'This permanently deletes your profile, tasks, habits, programs, and settings on this device. This cannot be undone.',
            style: GoogleFonts.manrope(
                fontSize: 14,
                color: AppThemeColors.textSecondary(dialogContext),
                height: 1.5)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text('Cancel',
                  style: GoogleFonts.manrope(
                      color: AppThemeColors.textSecondary(dialogContext)))),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('Delete Everything',
                style: GoogleFonts.manrope(
                    color: AppColors.danger, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (!context.mounted) return;
    await context.read<AppState>().clearAllData();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const SignupScreen()),
      (route) => false,
    );
  }

  Future<void> _confirmDeleteAccount(
      BuildContext context, AppState appState) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppThemeColors.card(dialogContext),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
        title: Text('Delete Account?',
            style: GoogleFonts.manrope(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.danger)),
        content: Text(
            'Deletes cloud account and sync copy. Local data stays until Clear All Data.',
            style: GoogleFonts.manrope(
                fontSize: 14,
                color: AppThemeColors.textSecondary(dialogContext),
                height: 1.5)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text('Cancel',
                  style: GoogleFonts.manrope(
                      color: AppThemeColors.textSecondary(dialogContext)))),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('Delete Account',
                style: GoogleFonts.manrope(
                    color: AppColors.danger, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final token = appState.authToken;
    if (token != null && token.isNotEmpty) {
      await SyncService.deleteAccount(token);
    }
    if (!context.mounted) return;
    await context.read<AppState>().clearAllData();
    if (!context.mounted) return;
    await AuthService.signOut();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const SignupScreen()),
      (route) => false,
    );
  }
}

// Full-screen pages with close button
class _CloseablePage extends StatelessWidget {
  final String title;
  final Widget child;
  const _CloseablePage({required this.title, required this.child});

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
        title: Text(title, style: AppType.h1(context)),
      ),
      body: child,
    );
  }
}

class _AboutPage extends StatelessWidget {
  const _AboutPage();
  @override
  Widget build(BuildContext context) {
    return _CloseablePage(
      title: 'About Strive',
      child: ListView(
        padding: AppLayout.pagePadding,
        children: [
          const Center(
              child: StriveLogo(size: 80, borderRadius: 18, showGlow: false)),
          const SizedBox(height: 16),
          Center(child: Text('Strive', style: AppType.h1(context))),
          const SizedBox(height: 4),
          Center(
              child: Text('Version ${AppConstants.appVersion}',
                  style: GoogleFonts.manrope(
                      fontSize: 14,
                      color: AppThemeColors.textSecondary(context)))),
          const SizedBox(height: 28),
          _section(
              'Description',
              'Strive is a personal development RPG for students. Choose focus areas, run programs, complete quests and grow your attributes.',
              context),
          _featuresSection(context),
          _section(
              'Credits',
              'Developed by Nishant Dahal\n\nCopyright 2026 Nishant Dahal. All rights reserved.',
              context),
        ],
      ),
    );
  }

  Widget _featuresSection(BuildContext context) {
    const features = [
      'Programs with daily missions',
      'Quests XP levels and ranks',
      'Attributes for every focus area',
      'Academics subjects GPA exams',
      'Appearance outfit check wardrobe skincare grooming',
      'Digital control with on-device screen time',
      'Focus timer and weekly review',
      'Coach chat with practical analysis',
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const _Eyebrow('Features'),
        const SizedBox(height: 12),
        for (var i = 0; i < features.length; i++) ...[
          if (i > 0) const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 5,
                height: 5,
                margin: const EdgeInsets.only(top: 8),
                decoration: const BoxDecoration(
                    color: AppColors.primary, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(features[i],
                    softWrap: true,
                    style: GoogleFonts.manrope(
                        fontSize: 14,
                        color: AppThemeColors.textSecondary(context),
                        height: 1.6)),
              ),
            ],
          ),
        ],
      ]),
    );
  }

  Widget _section(String title, String text, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _Eyebrow(title),
        const SizedBox(height: 12),
        Text(text,
            softWrap: true,
            style: GoogleFonts.manrope(
                fontSize: 14,
                color: AppThemeColors.textSecondary(context),
                height: 1.6),
            textAlign: TextAlign.start),
      ]),
    );
  }
}

class _ContactPage extends StatelessWidget {
  const _ContactPage();
  @override
  Widget build(BuildContext context) {
    return _CloseablePage(
      title: 'Contact Us',
      child: ListView(
        padding: AppLayout.pagePadding,
        children: [
          Text(
              'Have questions, feedback, or need support? We would love to hear from you.',
              softWrap: true,
              style: GoogleFonts.manrope(
                  fontSize: 15,
                  color: AppThemeColors.textSecondary(context),
                  height: 1.6)),
          const SizedBox(height: 12),
          _contactRow(context, Icons.email_outlined, AppColors.primary, 'Email',
              'nishantdahal18@gmail.com'),
          _hairline(context),
          _contactRow(context, Icons.schedule_outlined, AppColors.warning,
              'Response Time', 'Within 48 hours on business days'),
          _hairline(context),
          _contactRow(
              context,
              Icons.bug_report_outlined,
              AppColors.danger,
              'Bug Reports',
              'Include device model, steps to reproduce, and screenshots'),
          _hairline(context),
          _contactRow(
              context,
              Icons.lightbulb_outlined,
              AppColors.accent,
              'Feature Requests',
              'Send us your ideas, we review every request'),
        ],
      ),
    );
  }

  Widget _contactRow(BuildContext context, IconData icon, Color color,
      String title, String subtitle) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 24, color: color),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      softWrap: true,
                      style: GoogleFonts.manrope(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppThemeColors.text(context))),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      softWrap: true,
                      style: GoogleFonts.manrope(
                          fontSize: 12,
                          color: AppThemeColors.textTertiary(context),
                          height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionsPage extends StatelessWidget {
  const _SuggestionsPage();
  @override
  Widget build(BuildContext context) {
    return _CloseablePage(
      title: 'Suggestions',
      child: ListView(
        padding: AppLayout.pagePadding,
        children: [
          Text('We value your feedback!',
              style: GoogleFonts.manrope(
                  fontSize: 16,
                  color: AppThemeColors.text(context),
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(
              'Tell us what features you would like to see or what can be improved.',
              softWrap: true,
              style: GoogleFonts.manrope(
                  fontSize: 14,
                  color: AppThemeColors.textSecondary(context),
                  height: 1.5)),
          const SizedBox(height: 20),
          TextField(
            maxLines: 8,
            style: GoogleFonts.manrope(color: AppThemeColors.text(context)),
            decoration: InputDecoration(
              hintText: 'Your suggestion...',
              filled: true,
              fillColor: AppThemeColors.card(context),
              contentPadding: const EdgeInsets.all(16),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  borderSide: BorderSide.none),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  borderSide: BorderSide.none),
              hintStyle: GoogleFonts.manrope(
                  color: AppThemeColors.textTertiary(context)),
            ),
          ),
          const SizedBox(height: 20),
          AnimatedButton(
            label: 'Submit',
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Thank you for your suggestion!'),
                    backgroundColor: AppColors.success),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PrivacyPolicyPage extends StatelessWidget {
  const _PrivacyPolicyPage();
  @override
  Widget build(BuildContext context) {
    return _CloseablePage(
      title: 'Privacy Policy',
      child: ListView(
        padding: AppLayout.pagePadding,
        children: [
          Text('Last updated: August 2026',
              style: GoogleFonts.manrope(
                  fontSize: 12, color: AppThemeColors.textTertiary(context))),
          const SizedBox(height: 16),
          _s(
              'Overview',
              'Strive is local-first: your profile, tasks, habits, programs, progress, and settings are stored on your device by default. Nothing leaves your device unless you turn on cloud sync.',
              context),
          _s(
              'Cloud Sync',
              'Sync is optional. When enabled, your profile, quests, habits, programs, and progress are synced securely to your own private space on our servers. All traffic is encrypted in transit.',
              context),
          _s(
              'Passwords',
              'Your password is never stored in a readable form, and we never share it with anyone.',
              context),
          _s(
              'Account Email',
              'Your account email is used solely for authentication. We do not use it for marketing, analytics, or any other purpose, and we do not share it with third parties.',
              context),
          _s(
              'AI Coach and Outfit Check',
              'Messages and photos you send to AI Coach or Outfit Check go through our relay server to a model provider that generates a response for you. They are not used for advertising or model training, and conversations are not stored on our servers beyond the request itself.',
              context),
          _s(
              'Screen Time Stats',
              'If you enable digital control features, screen-time statistics are read on-device using Android usage access. This data stays local unless cloud sync is enabled, in which case it syncs like your other content.',
              context),
          _s(
              'Your Rights',
              'You can export or clear all local data at any time from Settings. "Delete account" permanently removes your cloud account and its synced copy. Local data remains until you use "Clear All Data".',
              context),
          _s(
              'Contact',
              'Questions about this policy? Contact: nishantdahal18@gmail.com',
              context),
        ],
      ),
    );
  }

  Widget _s(String t, String c, BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _Eyebrow(t),
          const SizedBox(height: 12),
          Text(c,
              softWrap: true,
              style: GoogleFonts.manrope(
                  fontSize: 13,
                  color: AppThemeColors.textSecondary(context),
                  height: 1.6),
              textAlign: TextAlign.start),
        ]),
      );
}

class _TermsPage extends StatelessWidget {
  const _TermsPage();
  @override
  Widget build(BuildContext context) {
    return _CloseablePage(
      title: 'Terms of Service',
      child: ListView(
        padding: AppLayout.pagePadding,
        children: [
          Text('Last updated: August 2026',
              style: GoogleFonts.manrope(
                  fontSize: 12, color: AppThemeColors.textTertiary(context))),
          const SizedBox(height: 16),
          _s(
              'Acceptance',
              'By using Strive you agree to these Terms of Service. If you do not agree, please do not use the app.',
              context),
          _s(
              'Eligibility',
              'You must be at least 13 years old to create an account and use cloud sync.',
              context),
          _s(
              'Acceptable Use',
              'Do not use Strive to break the law, abuse our servers, attempt unauthorized access, or send harmful or abusive content to the AI features.',
              context),
          _s(
              'Your Content',
              'You own everything you enter into the app. We claim no ownership of your content; we only store and transmit it as needed to provide the features you use.',
              context),
          _s(
              'No Warranty',
              'Strive is provided "as is" without warranties of any kind. Suggestions from AI Coach or Outfit Check are informational only and not professional advice. We are not liable for decisions made based on them.',
              context),
          _s(
              'Termination',
              'You can end this agreement at any time by using "Delete account", which permanently removes your cloud account and synced copy. We may suspend accounts that violate these terms.',
              context),
          _s(
              'Changes',
              'We may update these terms. Changes take effect when posted here, and continued use means acceptance of the updated terms.',
              context),
          _s(
              'Contact',
              'Questions about these terms? Contact: nishantdahal18@gmail.com',
              context),
        ],
      ),
    );
  }

  Widget _s(String t, String c, BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _Eyebrow(t),
          const SizedBox(height: 12),
          Text(c,
              softWrap: true,
              style: GoogleFonts.manrope(
                  fontSize: 13,
                  color: AppThemeColors.textSecondary(context),
                  height: 1.6),
              textAlign: TextAlign.start),
        ]),
      );
}

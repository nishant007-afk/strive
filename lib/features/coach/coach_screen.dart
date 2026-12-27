import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../core/navigation/route_transitions.dart';
import '../../data/providers/app_state.dart';
import '../../core/data/strive_rpg.dart';
import '../ai_coach/ai_coach_screen.dart';
import '../appearance/appearance_hub.dart';
import '../academics/academics_screen.dart';
import '../digital/digital_control_screen.dart';
import '../explore/explore_screen.dart';

const Color _accent = Color(0xFF145C8A);

class CoachScreen extends StatelessWidget {
  const CoachScreen({super.key});

  static const _tools = [
    (
      icon: Icons.phone_iphone_rounded,
      title: 'Digital Control',
      description: 'Screen time limits and usage stats.',
      page: DigitalControlScreen()
    ),
    (
      icon: Icons.self_improvement_rounded,
      title: 'Confidence',
      description: 'Posture, voice, and social reps.',
      page: ConfidenceTipsScreen()
    ),
    (
      icon: Icons.groups_rounded,
      title: 'Social Missions',
      description: 'Small social reps, logged as proof.',
      page: SocialMissionsScreen()
    ),
    (
      icon: Icons.checkroom_rounded,
      title: 'Appearance',
      description: 'Wardrobe, grooming, and skincare.',
      page: AppearanceHub()
    ),
    (
      icon: Icons.school_rounded,
      title: 'Academic',
      description: 'Subjects, exams, and study systems.',
      page: AcademicsScreen()
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final rpg = appState.rpg;

    final focus = rpg.focusAreas;
    var recommended = kCatalog
        .where((c) => focus.contains(c.area) && !rpg.hasProgram(c.id))
        .take(3)
        .toList();
    if (recommended.isEmpty) {
      recommended =
          kCatalog.where((c) => !rpg.hasProgram(c.id)).take(3).toList();
    }

    return Scaffold(
      backgroundColor: AppThemeColors.background(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
              horizontal: AppLayout.pageHorizontal,
              vertical: AppLayout.pageVertical),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Coach', style: AppType.h1(context)),
              const SizedBox(height: AppLayout.lg),
              AppSurface(
                borderRadius: AppRadius.xl,
                padding: const EdgeInsets.all(18),
                onTap: () => Navigator.push(
                    context, SlideUpRoute(page: const AiCoachScreen())),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.10),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.support_agent_rounded,
                          color: AppColors.primary, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Coach chat', style: AppType.title(context)),
                          const SizedBox(height: 3),
                          Text('Ask anything, get a plan.',
                              style: AppType.bodySmall(context)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Icon(Icons.arrow_forward_rounded,
                        size: 18, color: AppThemeColors.textTertiary(context)),
                  ],
                ),
              ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
              const SizedBox(height: AppLayout.xxl),
              if (recommended.isNotEmpty) ...[
                const _SectionHead('Recommended'),
                Column(
                  children: [
                    for (final rec in recommended)
                      AppSurface(
                        borderRadius: AppRadius.lg,
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(bottom: 12),
                        onTap: () => Navigator.push(
                            context, SlideUpRoute(page: const ExploreScreen())),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(rec.title,
                                      softWrap: true,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.manrope(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: AppThemeColors.text(context))),
                                  const SizedBox(height: 3),
                                  Text('${rec.area} · ${rec.days} days',
                                      softWrap: true,
                                      style: GoogleFonts.manrope(
                                          fontSize: 13,
                                          color: AppThemeColors.textTertiary(
                                              context))),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: _accent.withValues(alpha: 0.10),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.arrow_forward_rounded,
                                  size: 17, color: _accent),
                            ),
                          ],
                        ),
                      ),
                  ],
                ).animate().fadeIn(duration: 450.ms).slideY(begin: 0.1, end: 0),
                const SizedBox(height: AppLayout.xxl),
              ],
              const _SectionHead('Tools'),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 152,
                ),
                itemCount: _tools.length,
                itemBuilder: (context, i) {
                  final tool = _tools[i];
                  return AppSurface(
                    borderRadius: 22,
                    padding: const EdgeInsets.all(16),
                    onTap: () =>
                        Navigator.push(context, SlideUpRoute(page: tool.page)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: _accent.withValues(alpha: 0.10),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(tool.icon, size: 20, color: _accent),
                        ),
                        const SizedBox(height: 12),
                        Text(tool.title,
                            softWrap: true,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.manrope(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppThemeColors.text(context))),
                        const SizedBox(height: 4),
                        Text(tool.description,
                            softWrap: true,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.manrope(
                                fontSize: 12,
                                height: 1.4,
                                color: AppThemeColors.textTertiary(context))),
                      ],
                    ),
                  )
                      .animate(delay: (i * 60).ms)
                      .fadeIn(duration: 420.ms)
                      .slideY(begin: 0.08, end: 0);
                },
              ),
              const SizedBox(height: AppLayout.xl * 2),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHead extends StatelessWidget {
  final String title;

  const _SectionHead(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppLayout.md),
      child: Text(title, style: AppType.title(context)),
    );
  }
}

class ConfidenceTipsScreen extends StatelessWidget {
  const ConfidenceTipsScreen({super.key});

  static const _tips = [
    (
      'Fix your posture first',
      'Shoulders back, chin up, eye contact. Your brain listens to your body, so stand tall and you will feel taller.'
    ),
    (
      'Talk to one new person daily',
      'Confidence is a muscle. One small hello a day beats one big speech a month.'
    ),
    (
      'Prepare one story',
      'Have a 30 second story ready, like a funny moment or a recent win. It saves you in awkward silences.'
    ),
    (
      'Stop rehearsing, start doing',
      'Overthinking kills action more than failure ever will. Send the message. Ask the question.'
    ),
    (
      'Dress like the version of you',
      'When you look put together, you act put together. It is not vanity, it is armor.'
    ),
    (
      'Reframe rejection',
      'A no means one path closed, not that you are less. Every confident person has a pile of nos behind them.'
    ),
    (
      'Celebrate tiny wins',
      'Spoke up in class? Asked someone to hang out? Log it as a win. Small proof builds belief.'
    ),
    (
      'Silence is fine',
      'You do not need to fill every pause. Calm people who are comfortable in silence read as confident.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeColors.background(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Confidence Boost',
            style: GoogleFonts.manrope(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppThemeColors.text(context))),
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(
              horizontal: AppLayout.pageHorizontal,
              vertical: AppLayout.pageVertical),
          itemCount: _tips.length,
          itemBuilder: (context, i) {
            final tip = _tips[i];
            return _TipRow(
              title: tip.$1,
              description: tip.$2,
            );
          },
        ),
      ),
    );
  }
}

class _TipRow extends StatelessWidget {
  final String title;
  final String description;

  const _TipRow({
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      borderRadius: AppRadius.lg,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    softWrap: true,
                    style: GoogleFonts.manrope(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppThemeColors.text(context))),
                const SizedBox(height: 4),
                Text(description,
                    softWrap: true,
                    style: GoogleFonts.manrope(
                        fontSize: 13,
                        color: AppThemeColors.textSecondary(context),
                        height: 1.45)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SocialMissionsScreen extends StatefulWidget {
  const SocialMissionsScreen({super.key});

  @override
  State<SocialMissionsScreen> createState() => _SocialMissionsScreenState();
}

class _SocialMissionsScreenState extends State<SocialMissionsScreen> {
  final Set<int> _done = {};

  static const _missions = [
    (
      'Say hi to someone first',
      'Greet one person before they greet you today.',
      10
    ),
    (
      'Give a genuine compliment',
      'Make it specific, like their idea, effort or style.',
      15
    ),
    (
      'Ask a question in class',
      'Even a small one. Visibility builds confidence.',
      15
    ),
    (
      'Start a 5 minute conversation',
      'Small talk counts. Ask, listen, follow up.',
      20
    ),
    (
      'Sit with someone new',
      'Lunch or class. One seat change, new circle.',
      20
    ),
    (
      'Invite someone to something',
      'Study session, game, walk. Worst case is a no.',
      25
    ),
    (
      'Phone free hangout',
      'Spend time with friends without checking your phone.',
      15
    ),
    ('Speak up for someone', 'Back a friend or classmate when it matters.', 25),
  ];

  double get _progress =>
      _missions.isEmpty ? 0 : _done.length / _missions.length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeColors.background(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Social Missions',
            style: GoogleFonts.manrope(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppThemeColors.text(context))),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppLayout.pageHorizontal,
                  AppLayout.md, AppLayout.pageHorizontal, AppLayout.md),
              child: Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      child: LinearProgressIndicator(
                        value: _progress,
                        minHeight: 7,
                        backgroundColor: AppThemeColors.border(context),
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(_accent),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('${_done.length}/${_missions.length}',
                      softWrap: false,
                      style: GoogleFonts.manrope(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppThemeColors.textSecondary(context))),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppLayout.pageHorizontal,
                    vertical: AppLayout.pageVertical),
                itemCount: _missions.length * 2 - 1,
                separatorBuilder: (_, __) => const SizedBox.shrink(),
                itemBuilder: (context, i) {
                  if (i.isOdd) return const SizedBox.shrink();
                  final m = _missions[i ~/ 2];
                  final done = _done.contains(i ~/ 2);
                  return _MissionRow(
                    title: m.$1,
                    description: m.$2,
                    xp: m.$3,
                    done: done,
                    onTap: () => setState(
                        () => done ? _done.remove(i ~/ 2) : _done.add(i ~/ 2)),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MissionRow extends StatelessWidget {
  final String title;
  final String description;
  final int xp;
  final bool done;
  final VoidCallback onTap;

  const _MissionRow({
    required this.title,
    required this.description,
    required this.xp,
    required this.done,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      borderRadius: AppRadius.lg,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: done ? AppColors.success : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                color: done
                    ? AppColors.success
                    : AppThemeColors.textTertiary(context)
                        .withValues(alpha: 0.55),
                width: 1.8,
              ),
            ),
            child: done
                ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    softWrap: true,
                    style: GoogleFonts.manrope(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        decoration: done ? TextDecoration.lineThrough : null,
                        color: done
                            ? AppThemeColors.textSecondary(context)
                            : AppThemeColors.text(context))),
                const SizedBox(height: 2),
                Text(description,
                    softWrap: true,
                    style: GoogleFonts.manrope(
                        fontSize: 12.5,
                        color: AppThemeColors.textSecondary(context),
                        height: 1.4)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color:
                  (done ? AppColors.success : _accent).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text('+$xp XP',
                softWrap: false,
                style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: done ? AppColors.success : _accent)),
          ),
        ],
      ),
    );
  }
}

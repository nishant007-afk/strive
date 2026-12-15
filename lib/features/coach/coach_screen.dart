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

const Color _accent = Color(0xFF5B5CFF);

class CoachScreen extends StatelessWidget {
  const CoachScreen({super.key});

  static const _tools = [
    (
      icon: Icons.phone_iphone_rounded,
      title: 'Digital Control',
      description: 'Take the hours back from the feed.',
      page: DigitalControlScreen()
    ),
    (
      icon: Icons.self_improvement_rounded,
      title: 'Confidence',
      description: 'Posture, voice, rejection reps that compound.',
      page: ConfidenceTipsScreen()
    ),
    (
      icon: Icons.groups_rounded,
      title: 'Social Missions',
      description: 'One small social rep a day, logged as proof.',
      page: SocialMissionsScreen()
    ),
    (
      icon: Icons.checkroom_rounded,
      title: 'Appearance',
      description: 'Style and grooming that match your ambition.',
      page: AppearanceHub()
    ),
    (
      icon: Icons.school_rounded,
      title: 'Academic',
      description: 'Focus systems for the work that grades you.',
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
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Coach',
            style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: AppThemeColors.text(context))),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
              horizontal: AppLayout.pageHorizontal,
              vertical: AppLayout.pageVertical),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _NumberedHead('01', 'Start Here'),
              AppSurface(
                showShadow: true,
                borderRadius: 24,
                padding: const EdgeInsets.all(20),
                color: _accent,
                onTap: () => Navigator.push(
                    context, SlideUpRoute(page: const AiCoachScreen())),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.support_agent_rounded,
                          color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Talk to your Coach',
                              softWrap: true,
                              style: GoogleFonts.poppins(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                  color: Colors.white)),
                          const SizedBox(height: 3),
                          Text('Guidance tuned to your goals and struggles.',
                              softWrap: true,
                              style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  height: 1.4,
                                  color: Colors.white.withValues(alpha: 0.82))),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.arrow_forward_rounded,
                          size: 18, color: _accent),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),

              const SizedBox(height: AppLayout.xxl),

              if (recommended.isNotEmpty) ...[
                const _NumberedHead('02', 'Recommended Programs'),
                Column(
                  children: [
                    for (final rec in recommended)
                      AppSurface(
                        showShadow: true,
                        borderRadius: 20,
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(bottom: 12),
                        onTap: () => Navigator.push(context,
                            SlideUpRoute(page: const ExploreScreen())),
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
                                      style: GoogleFonts.poppins(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: AppThemeColors.text(context))),
                                  const SizedBox(height: 3),
                                  Text('${rec.area} · ${rec.days} days',
                                      softWrap: true,
                                      style: GoogleFonts.poppins(
                                          fontSize: 13,
                                          color: AppThemeColors.textTertiary(context))),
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

              _NumberedHead(recommended.isNotEmpty ? '03' : '02', 'Training Ground'),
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
                    showShadow: true,
                    borderRadius: 22,
                    padding: const EdgeInsets.all(16),
                    onTap: () => Navigator.push(
                        context, SlideUpRoute(page: tool.page)),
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
                            style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppThemeColors.text(context))),
                        const SizedBox(height: 4),
                        Text(tool.description,
                            softWrap: true,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                                fontSize: 12,
                                height: 1.4,
                                color: AppThemeColors.textTertiary(context))),
                      ],
                    ),
                  ).animate(delay: (i * 60).ms).fadeIn(duration: 420.ms).slideY(begin: 0.08, end: 0);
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

class _NumberedHead extends StatelessWidget {
  final String index;
  final String title;

  const _NumberedHead(this.index, this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppLayout.md),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _accent.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              index,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: _accent,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              softWrap: false,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
                color: AppThemeColors.text(context),
              ),
            ),
          ),
        ],
      ),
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
            style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppThemeColors.text(context))),
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(
              horizontal: AppLayout.pageHorizontal,
              vertical: AppLayout.pageVertical),
          itemCount: _tips.length * 2 - 1,
          separatorBuilder: (ctx, i) => i.isOdd
              ? const SizedBox(height: 28)
              : Divider(height: 1, thickness: 1, color: AppThemeColors.border(ctx)),
          itemBuilder: (context, i) {
            if (i.isOdd) return const SizedBox.shrink();
            final tip = _tips[i ~/ 2];
            return _TipRow(
              index: i ~/ 2 + 1,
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
  final int index;
  final String title;
  final String description;

  const _TipRow({
    required this.index,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 40,
            child: Text('$index'.padLeft(2, '0'),
                style: GoogleFonts.jetBrainsMono(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                    color: _accent)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    softWrap: true,
                    style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppThemeColors.text(context))),
                const SizedBox(height: 4),
                Text(description,
                    softWrap: true,
                    style: GoogleFonts.poppins(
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
    ('Say hi to someone first', 'Greet one person before they greet you today.', 10),
    ('Give a genuine compliment', 'Make it specific, like their idea, effort or style.', 15),
    ('Ask a question in class', 'Even a small one. Visibility builds confidence.', 15),
    ('Start a 5 minute conversation', 'Small talk counts. Ask, listen, follow up.', 20),
    ('Sit with someone new', 'Lunch or class. One seat change, new circle.', 20),
    ('Invite someone to something', 'Study session, game, walk. Worst case is a no.', 25),
    ('Phone free hangout', 'Spend time with friends without checking your phone.', 15),
    ('Speak up for someone', 'Back a friend or classmate when it matters.', 25),
  ];

  double get _progress => _missions.isEmpty ? 0 : _done.length / _missions.length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeColors.background(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Social Missions',
            style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppThemeColors.text(context))),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppLayout.pageHorizontal,
                  AppLayout.md,
                  AppLayout.pageHorizontal,
                  AppLayout.md),
              child: Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: _progress,
                        minHeight: 7,
                        backgroundColor: AppThemeColors.border(context),
                        valueColor: const AlwaysStoppedAnimation<Color>(_accent),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('${_done.length}/${_missions.length}',
                      softWrap: false,
                      style: GoogleFonts.poppins(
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
                separatorBuilder: (ctx, i) => i.isOdd
                    ? Divider(height: 1, thickness: 1, color: AppThemeColors.border(ctx))
                    : const SizedBox.shrink(),
                itemBuilder: (context, i) {
                  if (i.isOdd) return const SizedBox.shrink();
                  final m = _missions[i ~/ 2];
                  final done = _done.contains(i ~/ 2);
                  return _MissionRow(
                    title: m.$1,
                    description: m.$2,
                    xp: m.$3,
                    done: done,
                    onTap: () => setState(() =>
                        done ? _done.remove(i ~/ 2) : _done.add(i ~/ 2)),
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
    return InkWell(
      onTap: onTap,
      onTapDown: (_) => HapticFeedback.lightImpact(),
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Icon(
              done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              size: 22,
              color: done ? AppColors.success : AppThemeColors.textTertiary(context),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(title,
                      softWrap: true,
                      style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          decoration: done ? TextDecoration.lineThrough : null,
                          color: AppThemeColors.text(context))),
                  const SizedBox(height: 2),
                  Text(description,
                      softWrap: true,
                      style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          color: AppThemeColors.textSecondary(context),
                          height: 1.4)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text('+$xp XP',
                softWrap: false,
                style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: done ? AppColors.success : _accent)),
          ],
        ),
      ),
    );
  }
}

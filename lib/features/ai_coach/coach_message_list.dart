import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../widgets/chat_blocks.dart';

/// Scrollable coach conversation: message bubbles/blocks, day
/// separators, live stream buffer, and the typing indicator.
class CoachMessageList extends StatelessWidget {
  final List<Map<String, String>> messages;
  final ScrollController scrollController;
  final bool isTyping;
  final String streamBuffer;

  const CoachMessageList({
    super.key,
    required this.messages,
    required this.scrollController,
    required this.isTyping,
    required this.streamBuffer,
  });

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String _dayLabel(DateTime d) {
    final now = DateTime.now();
    final diff = DateTime(now.year, now.month, now.day)
        .difference(DateTime(d.year, d.month, d.day))
        .inDays;
    if (diff <= 0) return 'TODAY';
    if (diff == 1) return 'YESTERDAY';
    return DateFormat('MMM d').format(d).toUpperCase();
  }

  Widget? _daySeparatorAfter(BuildContext context, int index) {
    final next = index + 1;
    if (index < 0 || next >= messages.length) return null;
    final prev = DateTime.tryParse(messages[index]['t'] ?? '');
    final curr = DateTime.tryParse(messages[next]['t'] ?? '');
    if (prev == null || curr == null || _sameDay(prev, curr)) return null;
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppThemeColors.surface(context),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          _dayLabel(curr),
          style: GoogleFonts.poppins(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.8,
            color: AppThemeColors.textTertiary(context),
          ),
        ),
      ),
    );
  }

  Widget _typingIndicator() {
    return const Padding(
      padding: EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: Color(0x26145C8A),
            child: Icon(
              Icons.shield_rounded,
              size: 15,
              color: AppColors.primary,
            ),
          ),
          SizedBox(width: 10),
          _ThinkingDots(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(
          horizontal: AppLayout.pageHorizontal, vertical: 16),
      itemCount: messages.length + (isTyping ? 1 : 0),
      separatorBuilder: (context, index) =>
          _daySeparatorAfter(context, index) ?? const SizedBox(height: 10),
      itemBuilder: (context, index) {
        if (index == messages.length) {
          if (streamBuffer.isEmpty) return _typingIndicator();
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: AssistantBlock(text: streamBuffer, showAvatar: true),
          );
        }
        final msg = messages[index];
        final isAssistant = msg['role'] == 'ai';
        final afterAssistant =
            index > 0 && messages[index - 1]['role'] == 'ai';
        return isAssistant
            ? AssistantBlock(
                text: msg['message'] ?? '',
                showAvatar: !afterAssistant,
              )
            : UserBubble(text: msg['message'] ?? '');
      },
    );
  }
}

class _ThinkingDots extends StatefulWidget {
  const _ThinkingDots();

  @override
  State<_ThinkingDots> createState() => _ThinkingDotsState();
}

class _ThinkingDotsState extends State<_ThinkingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final phase = _controller.value * 2 * math.pi - i * 0.9;
            final opacity = (0.35 + 0.65 * (0.5 + 0.5 * math.sin(phase)))
                .clamp(0.0, 1.0);
            return Padding(
              padding: EdgeInsets.only(right: i < 2 ? 4 : 0),
              child: Opacity(
                opacity: opacity,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}

import 'package:flutter/material.dart';
import '../core/theme/app_layout.dart';

class ShimmerSkeleton extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;

  const ShimmerSkeleton({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.borderRadius = AppRadius.sm,
  });

  @override
  State<ShimmerSkeleton> createState() => _ShimmerSkeletonState();

  static Widget line(
      {double width = double.infinity,
      double height = 14,
      double borderRadius = AppRadius.sm}) {
    return ShimmerSkeleton(
        width: width, height: height, borderRadius: borderRadius);
  }

  static Widget circle({required double size}) {
    return ShimmerSkeleton(width: size, height: size, borderRadius: size / 2);
  }

  static Widget card({double height = 80}) {
    return ShimmerSkeleton(
        width: double.infinity, height: height, borderRadius: AppRadius.lg);
  }
}

class _ShimmerSkeletonState extends State<ShimmerSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500));
    _animation = Tween<double>(begin: -2, end: 2)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              colors: [
                isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : Colors.grey.withValues(alpha: 0.15),
                isDark
                    ? Colors.white.withValues(alpha: 0.12)
                    : Colors.grey.withValues(alpha: 0.25),
                isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : Colors.grey.withValues(alpha: 0.15),
              ],
              stops: [
                (_animation.value - 1).clamp(0.0, 1.0),
                _animation.value.clamp(0.0, 1.0),
                (_animation.value + 1).clamp(0.0, 1.0),
              ],
            ),
          ),
        );
      },
    );
  }
}

class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerSkeleton.line(width: 180, height: 28),
                    const SizedBox(height: 8),
                    ShimmerSkeleton.line(width: 100, height: 14),
                  ],
                ),
                Row(
                  children: [
                    ShimmerSkeleton(width: 42, height: 42, borderRadius: AppRadius.md),
                    const SizedBox(width: 8),
                    ShimmerSkeleton(width: 42, height: 42, borderRadius: AppRadius.md),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            ShimmerSkeleton(height: 60, borderRadius: AppRadius.lg),
            const SizedBox(height: 16),
            ShimmerSkeleton(height: 100, borderRadius: 16),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: ShimmerSkeleton(height: 80, borderRadius: 16)),
                const SizedBox(width: 12),
                Expanded(child: ShimmerSkeleton(height: 80, borderRadius: 16)),
              ],
            ),
            const SizedBox(height: 16),
            ShimmerSkeleton(height: 120, borderRadius: 16),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: ShimmerSkeleton(height: 60, borderRadius: 16)),
                const SizedBox(width: 8),
                Expanded(child: ShimmerSkeleton(height: 60, borderRadius: 16)),
                const SizedBox(width: 8),
                Expanded(child: ShimmerSkeleton(height: 60, borderRadius: 16)),
                const SizedBox(width: 8),
                Expanded(child: ShimmerSkeleton(height: 60, borderRadius: 16)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ListSkeleton extends StatelessWidget {
  final int itemCount;
  const ListSkeleton({super.key, this.itemCount = 5});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: itemCount,
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            ShimmerSkeleton(width: 44, height: 44, borderRadius: AppRadius.md),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerSkeleton.line(width: double.infinity, height: 14),
                  const SizedBox(height: 8),
                  ShimmerSkeleton.line(width: 120, height: 10),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AiThinkingAnimation extends StatefulWidget {
  const AiThinkingAnimation({super.key});

  @override
  State<AiThinkingAnimation> createState() => _AiThinkingAnimationState();
}

class _AiThinkingAnimationState extends State<AiThinkingAnimation>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  int _stage = 0;
  final _stages = [
    'Analyzing your data...',
    'Looking for patterns...',
    'Finding insights...',
    'Preparing response...',
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 3000));
    _controller.addListener(() {
      final s = (_controller.value * _stages.length)
          .floor()
          .clamp(0, _stages.length - 1);
      if (s != _stage) setState(() => _stage = s);
    });
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // Animated dots
          ...List.generate(3, (i) {
            return AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final offset = (i * 0.15);
                final opacity =
                    (((_controller.value + offset) % 1.0) - 0.5).abs() * 2;
                return Padding(
                  padding: EdgeInsets.only(right: i < 2 ? 6 : 0),
                  child: Opacity(
                    opacity: opacity.clamp(0.3, 1.0),
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: const Color(0xFF145C8A),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                );
              },
            );
          }),
          const SizedBox(width: 12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Text(
              _stages[_stage],
              key: ValueKey(_stage),
              style: TextStyle(
                fontSize: 13,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.5)
                    : Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ErrorStateWidget extends StatelessWidget {
  final String title;
  final String message;
  final String? actionText;
  final VoidCallback? onAction;
  final IconData icon;

  const ErrorStateWidget({
    super.key,
    required this.title,
    required this.message,
    this.actionText,
    this.onAction,
    this.icon = Icons.wifi_off_rounded,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 64, color: isDark ? Colors.white24 : Colors.grey[300]),
            const SizedBox(height: 20),
            Text(title,
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : Colors.grey[800]),
                textAlign: TextAlign.center),
            const SizedBox(height: 10),
            Text(message,
                style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white54 : Colors.grey[500]),
                textAlign: TextAlign.center),
            if (actionText != null && onAction != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onAction,
                child: Text(actionText!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionText;
  final VoidCallback? onAction;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionText,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 56,
                color: const Color(0xFF145C8A).withValues(alpha: 0.3)),
            const SizedBox(height: 20),
            Text(title,
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.grey[800]),
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(message,
                style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white54 : Colors.grey[500]),
                textAlign: TextAlign.center),
            if (actionText != null && onAction != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(actionText!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class PageSkeletonWrapper extends StatefulWidget {
  final Widget skeleton;
  final Widget child;
  final Duration duration;

  const PageSkeletonWrapper({
    super.key,
    required this.skeleton,
    required this.child,
    this.duration = const Duration(milliseconds: 400),
  });

  @override
  State<PageSkeletonWrapper> createState() => _PageSkeletonWrapperState();
}

class _PageSkeletonWrapperState extends State<PageSkeletonWrapper> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.duration, () {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  Widget build(BuildContext context) =>
      _loading ? widget.skeleton : widget.child;
}

class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Row(
              children: [
                ShimmerSkeleton.circle(size: 80),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerSkeleton.line(width: 140, height: 18),
                      const SizedBox(height: 8),
                      ShimmerSkeleton.line(width: 90, height: 12),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ShimmerSkeleton(height: 70, borderRadius: AppRadius.lg),
            const SizedBox(height: 16),
            Row(
              children: List.generate(
                4,
                (i) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ShimmerSkeleton(height: 44, borderRadius: AppRadius.md),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ...List.generate(
              3,
              (i) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ShimmerSkeleton(height: 52, borderRadius: AppRadius.lg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AnalyticsSkeleton extends StatelessWidget {
  const AnalyticsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ShimmerSkeleton(height: 200, borderRadius: 16),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: ShimmerSkeleton(height: 90, borderRadius: 14)),
                const SizedBox(width: 12),
                Expanded(child: ShimmerSkeleton(height: 90, borderRadius: 14)),
              ],
            ),
            const SizedBox(height: 16),
            const ListSkeleton(itemCount: 4),
          ],
        ),
      ),
    );
  }
}

class AiCoachSkeleton extends StatelessWidget {
  const AiCoachSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: 6,
              itemBuilder: (_, i) {
                final isUser = i % 2 == 0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    mainAxisAlignment: isUser
                        ? MainAxisAlignment.end
                        : MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!isUser) ShimmerSkeleton.circle(size: 32),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ShimmerSkeleton(height: 60, borderRadius: AppRadius.lg),
                            const SizedBox(height: 8),
                            ShimmerSkeleton.line(width: 120, height: 10),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: ShimmerSkeleton(height: 52, borderRadius: AppRadius.xl),
          ),
        ],
      ),
    );
  }
}

class ChallengesSkeleton extends StatelessWidget {
  const ChallengesSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ShimmerSkeleton(height: 130, borderRadius: 16),
            const SizedBox(height: 20),
            ShimmerSkeleton.line(width: 140, height: 16),
            const SizedBox(height: 12),
            const ListSkeleton(itemCount: 4),
          ],
        ),
      ),
    );
  }
}

class FutureMeSkeleton extends StatelessWidget {
  const FutureMeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerSkeleton.line(width: 200, height: 24),
            const SizedBox(height: 20),
            ShimmerSkeleton.line(width: double.infinity, height: 14),
            const SizedBox(height: 10),
            ShimmerSkeleton.line(width: double.infinity, height: 14),
            const SizedBox(height: 10),
            ShimmerSkeleton.line(width: 280, height: 14),
            const SizedBox(height: 10),
            ShimmerSkeleton.line(width: double.infinity, height: 14),
            const SizedBox(height: 10),
            ShimmerSkeleton.line(width: 320, height: 14),
            const SizedBox(height: 10),
            ShimmerSkeleton.line(width: double.infinity, height: 14),
          ],
        ),
      ),
    );
  }
}

class LifeAutopsySkeleton extends StatelessWidget {
  const LifeAutopsySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ShimmerSkeleton(height: 120, borderRadius: 16),
            const SizedBox(height: 16),
            const ListSkeleton(itemCount: 5),
          ],
        ),
      ),
    );
  }
}

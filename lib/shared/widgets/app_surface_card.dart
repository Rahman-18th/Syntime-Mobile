import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class AppSurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? color;
  final Color? borderColor;

  const AppSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = AppRadius.card,
    this.color,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppColors.surface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? AppColors.border,
        ),
        boxShadow: AppShadows.card,
      ),
      child: child,
    );
  }
}

class AppStatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color backgroundColor;

  const AppStatusBadge({
    super.key,
    required this.label,
    required this.color,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class AppPageLoadingView extends StatefulWidget {
  const AppPageLoadingView({super.key});

  @override
  State<AppPageLoadingView> createState() => _AppPageLoadingViewState();
}

class _AppPageLoadingViewState extends State<AppPageLoadingView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final alpha = 0.45 + (_controller.value * 0.4);
        final shimmerColor = Color.lerp(
          AppColors.surfaceAlt,
          AppColors.border,
          alpha,
        )!;

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _box(width: 48, height: 48, radius: 999, color: shimmerColor),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _box(width: 150, height: 16, radius: 8, color: shimmerColor),
                      const SizedBox(height: 8),
                      _box(width: 110, height: 12, radius: 6, color: shimmerColor),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _box(
                width: double.infinity,
                height: 170,
                radius: AppRadius.hero,
                color: shimmerColor,
              ),
              const SizedBox(height: 16),
              _box(
                width: double.infinity,
                height: 92,
                radius: AppRadius.card,
                color: shimmerColor,
              ),
              const SizedBox(height: 16),
              _box(
                width: double.infinity,
                height: 120,
                radius: AppRadius.card,
                color: shimmerColor,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _box({
    required double width,
    required double height,
    required double radius,
    required Color color,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

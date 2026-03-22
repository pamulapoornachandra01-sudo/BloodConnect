import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final bool isUrgent;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.width,
    this.height,
    this.isUrgent = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: AppColors.card.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: isUrgent 
                ? AppColors.accent.withValues(alpha: 0.4) 
                : AppColors.border.withValues(alpha: 0.2),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 32,
                offset: const Offset(0, 8),
              ),
              if (isUrgent)
                BoxShadow(
                  color: AppColors.accent.withValues(alpha: 0.1),
                  blurRadius: 24,
                  spreadRadius: 4,
                ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap != null ? () {
                HapticFeedback.lightImpact();
                onTap!();
              } : null,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              highlightColor: Colors.white10,
              splashColor: Colors.white10,
              child: Padding(
                padding: padding ?? const EdgeInsets.all(20.0),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

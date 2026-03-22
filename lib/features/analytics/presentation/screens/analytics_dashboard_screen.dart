import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../features/auth/providers/user_provider.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/shimmer_loading.dart';

class AnalyticsDashboardScreen extends ConsumerWidget {
  const AnalyticsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(adminStatsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Platform Analytics', style: AppTypography.display)
                  .animate()
                  .fadeIn(duration: 300.ms)
                  .slideY(begin: -0.2),
              const SizedBox(height: AppSpacing.xl),
              statsAsync.when(
                loading: () => GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                  childAspectRatio: 1.3,
                  physics: const NeverScrollableScrollPhysics(),
                  children: List.generate(4, (index) => const ShimmerStatsCard()),
                ),
                error: (e, _) => Text('Error: $e'),
                data: (stats) => GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                  childAspectRatio: 1.3,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _AnalyticsCard(
                      title: 'Total Users',
                      value: stats.totalUsers.toString(),
                      icon: Icons.people,
                      color: AppColors.accent,
                      trend: '+12%',
                      isPositive: true,
                    ).animate().fadeIn(delay: 0.ms).scale(begin: const Offset(0.9, 0.9)),
                    _AnalyticsCard(
                      title: 'Pending',
                      value: stats.pendingVerifications.toString(),
                      icon: Icons.hourglass_empty,
                      color: AppColors.warning,
                      trend: '-5%',
                      isPositive: true,
                    ).animate().fadeIn(delay: 50.ms).scale(begin: const Offset(0.9, 0.9)),
                    _AnalyticsCard(
                      title: 'Verified',
                      value: stats.verifiedUsers.toString(),
                      icon: Icons.verified,
                      color: AppColors.success,
                      trend: '+8%',
                      isPositive: true,
                    ).animate().fadeIn(delay: 100.ms).scale(begin: const Offset(0.9, 0.9)),
                    _AnalyticsCard(
                      title: 'Active Donors',
                      value: stats.activeDonors.toString(),
                      icon: Icons.favorite,
                      color: AppColors.accent,
                      trend: '+15%',
                      isPositive: true,
                    ).animate().fadeIn(delay: 150.ms).scale(begin: const Offset(0.9, 0.9)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Blood Type Distribution', style: AppTypography.title)
                  .animate()
                  .fadeIn(delay: 200.ms),
              const SizedBox(height: AppSpacing.md),
              GlassCard(
                child: Column(
                  children: [
                    _BloodTypeBar(bloodType: 'O+', percentage: 0.35, color: AppColors.error),
                    const SizedBox(height: AppSpacing.md),
                    _BloodTypeBar(bloodType: 'A+', percentage: 0.30, color: AppColors.accent),
                    const SizedBox(height: AppSpacing.md),
                    _BloodTypeBar(bloodType: 'B+', percentage: 0.25, color: AppColors.success),
                    const SizedBox(height: AppSpacing.md),
                    _BloodTypeBar(bloodType: 'AB+', percentage: 0.10, color: AppColors.warning),
                  ],
                ),
              ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.1),
              const SizedBox(height: AppSpacing.xl),
              Text('Quick Stats', style: AppTypography.title)
                  .animate()
                  .fadeIn(delay: 300.ms),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: GlassCard(
                      child: Column(
                        children: [
                          const Icon(Icons.bloodtype, color: AppColors.accent, size: 40),
                          const SizedBox(height: AppSpacing.sm),
                          Text('1,234', style: AppTypography.headline),
                          Text('Requests', style: AppTypography.caption),
                        ],
                      ),
                    ).animate().fadeIn(delay: 350.ms).scale(begin: const Offset(0.9, 0.9)),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: GlassCard(
                      child: Column(
                        children: [
                          const Icon(Icons.check_circle, color: AppColors.success, size: 40),
                          const SizedBox(height: AppSpacing.sm),
                          Text('987', style: AppTypography.headline),
                          Text('Fulfilled', style: AppTypography.caption),
                        ],
                      ),
                    ).animate().fadeIn(delay: 400.ms).scale(begin: const Offset(0.9, 0.9)),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: GlassCard(
                      child: Column(
                        children: [
                          const Icon(Icons.timer, color: AppColors.warning, size: 40),
                          const SizedBox(height: AppSpacing.sm),
                          Text('5m', style: AppTypography.headline),
                          Text('Avg Response', style: AppTypography.caption),
                        ],
                      ),
                    ).animate().fadeIn(delay: 450.ms).scale(begin: const Offset(0.9, 0.9)),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnalyticsCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String trend;
  final bool isPositive;

  const _AnalyticsCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.trend,
    required this.isPositive,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 32),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: (isPositive ? AppColors.success : AppColors.error).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  trend,
                  style: AppTypography.caption.copyWith(
                    color: isPositive ? AppColors.success : AppColors.error,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(value, style: AppTypography.headline),
          Text(title, style: AppTypography.caption),
        ],
      ),
    );
  }
}

class _BloodTypeBar extends StatelessWidget {
  final String bloodType;
  final double percentage;
  final Color color;

  const _BloodTypeBar({
    required this.bloodType,
    required this.percentage,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 40,
          child: Text(bloodType, style: AppTypography.mono),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Stack(
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              FractionallySizedBox(
                widthFactor: percentage,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Text('${(percentage * 100).toStringAsFixed(0)}%', style: AppTypography.caption),
      ],
    );
  }
}

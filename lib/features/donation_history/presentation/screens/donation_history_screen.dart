import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../features/auth/providers/user_provider.dart';
import '../../providers/donation_history_provider.dart';
import '../../models/donation_history_model.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/shimmer_loading.dart';

class DonationHistoryScreen extends ConsumerWidget {
  const DonationHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserId = ref.watch(currentUserIdProvider);

    if (currentUserId == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator(color: AppColors.accent)),
      );
    }

    final historyAsync = ref.watch(donationHistoryProvider(currentUserId));
    final statsAsync = ref.watch(donorStatsProvider(currentUserId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('My Donations', style: AppTypography.display)
                  .animate()
                  .fadeIn(duration: 300.ms)
                  .slideY(begin: -0.2),
              const SizedBox(height: AppSpacing.lg),
              statsAsync.when(
                loading: () => Row(
                  children: [
                    Expanded(child: const ShimmerStatsCard()),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: const ShimmerStatsCard()),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: const ShimmerStatsCard()),
                  ],
                ),
                error: (e, _) => Text('Error: $e'),
                data: (stats) => Row(
                  children: [
                    _StatItem(
                      icon: Icons.bloodtype,
                      value: stats.totalDonations.toString(),
                      label: 'Donations',
                      color: AppColors.accent,
                    ).animate().fadeIn(delay: 100.ms).scale(begin: const Offset(0.9, 0.9)),
                    const SizedBox(width: AppSpacing.md),
                    _StatItem(
                      icon: Icons.water_drop,
                      value: stats.totalUnits.toString(),
                      label: 'Units',
                      color: AppColors.success,
                    ).animate().fadeIn(delay: 150.ms).scale(begin: const Offset(0.9, 0.9)),
                    const SizedBox(width: AppSpacing.md),
                    _StatItem(
                      icon: Icons.favorite,
                      value: stats.livesSaved.toString(),
                      label: 'Lives Saved',
                      color: AppColors.warning,
                    ).animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.9, 0.9)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Expanded(
                child: historyAsync.when(
                  loading: () => ListView.builder(
                    itemCount: 3,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: const ShimmerCard(),
                    ),
                  ),
                  error: (e, _) => Center(child: Text('Error: $e', style: AppTypography.body)),
                  data: (history) {
                    if (history.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.history, size: 64, color: AppColors.textSecondary.withValues(alpha: 0.5)),
                            const SizedBox(height: AppSpacing.md),
                            Text('No donation history yet', style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
                            const SizedBox(height: AppSpacing.sm),
                            Text('Your donations will appear here', style: AppTypography.caption),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: history.length,
                      itemBuilder: (context, index) {
                        final donation = history[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: _DonationCard(donation: donation)
                              .animate()
                              .fadeIn(delay: (50 * index).ms)
                              .slideX(begin: 0.1),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GlassCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: AppSpacing.sm),
            Text(value, style: AppTypography.headline),
            Text(label, style: AppTypography.caption),
          ],
        ),
      ),
    );
  }
}

class _DonationCard extends StatelessWidget {
  final DonationHistoryModel donation;

  const _DonationCard({required this.donation});

  Color _getStatusColor() {
    switch (donation.status) {
      case DonationStatus.completed:
        return AppColors.success;
      case DonationStatus.pledged:
        return AppColors.warning;
      case DonationStatus.cancelled:
        return AppColors.error;
    }
  }

  String _getStatusText() {
    switch (donation.status) {
      case DonationStatus.completed:
        return 'Completed';
      case DonationStatus.pledged:
        return 'Pledged';
      case DonationStatus.cancelled:
        return 'Cancelled';
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(donation.bloodType, style: AppTypography.mono),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor().withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(_getStatusText(), style: AppTypography.caption.copyWith(color: _getStatusColor())),
              ),
              const Spacer(),
              Text('${donation.units} unit${donation.units > 1 ? 's' : ''}', style: AppTypography.body),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text('For: ${donation.receiverName}', style: AppTypography.title),
          const SizedBox(height: 4),
          Text(donation.hospitalName, style: AppTypography.body),
          Text(donation.location, style: AppTypography.caption),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Icon(Icons.calendar_today, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(
                DateFormat('MMM d, yyyy').format(donation.createdAt),
                style: AppTypography.caption,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

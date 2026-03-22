import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../providers/leaderboard_provider.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/shimmer_loading.dart';

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaderboardAsync = ref.watch(leaderboardProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Donor Leaderboard', style: AppTypography.display)
                  .animate()
                  .fadeIn(duration: 300.ms)
                  .slideY(begin: -0.2),
              const SizedBox(height: AppSpacing.sm),
              Text('Top heroes saving lives', style: AppTypography.caption),
              const SizedBox(height: AppSpacing.xl),
              leaderboardAsync.when(
                loading: () => Expanded(
                  child: ListView.builder(
                    itemCount: 10,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: const ShimmerUserCard(),
                    ),
                  ),
                ),
                error: (e, _) => Center(child: Text('Error: $e', style: AppTypography.body)),
                data: (entries) {
                  if (entries.isEmpty) {
                    return Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.emoji_events, size: 64, color: AppColors.warning.withValues(alpha: 0.5)),
                            const SizedBox(height: AppSpacing.md),
                            Text('No donations yet', style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    );
                  }

                  return Expanded(
                    child: ListView.builder(
                      itemCount: entries.length,
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: _LeaderboardCard(entry: entry)
                              .animate()
                              .fadeIn(delay: (30 * index).ms)
                              .slideX(begin: 0.1),
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LeaderboardCard extends StatelessWidget {
  final LeaderboardEntry entry;

  const _LeaderboardCard({required this.entry});

  Color _getRankColor() {
    switch (entry.rank) {
      case 1: return const Color(0xFFFFD700);
      case 2: return const Color(0xFFC0C0C0);
      case 3: return const Color(0xFFCD7F32);
      default: return AppColors.textSecondary;
    }
  }

  IconData _getRankIcon() {
    switch (entry.rank) {
      case 1: return Icons.emoji_events;
      case 2: return Icons.workspace_premium;
      case 3: return Icons.military_tech;
      default: return Icons.favorite;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _getRankColor().withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Center(
              child: entry.rank <= 3
                  ? Icon(_getRankIcon(), color: _getRankColor(), size: 24)
                  : Text('#${entry.rank}', style: AppTypography.mono.copyWith(color: _getRankColor())),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          CircleAvatar(
            backgroundColor: AppColors.accent,
            child: Text(
              entry.name.isNotEmpty ? entry.name[0].toUpperCase() : '?',
              style: const TextStyle(color: Colors.white),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.name, style: AppTypography.body),
                Text(entry.bloodType, style: AppTypography.caption),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${entry.donationCount}',
                style: AppTypography.headline.copyWith(color: AppColors.accent),
              ),
              Text('donations', style: AppTypography.caption),
            ],
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../features/auth/providers/user_provider.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/shimmer_loading.dart';
import '../../../../shared/widgets/primary_button.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(adminStatsProvider);
    final usersAsync = ref.watch(allUsersProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(adminStatsProvider);
            ref.invalidate(allUsersProvider);
            await ref.read(adminStatsProvider.future);
            await ref.read(allUsersProvider.future);
          },
          color: AppColors.accent,
          backgroundColor: AppColors.card,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Admin Dashboard', style: AppTypography.display)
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
                    childAspectRatio: 1.2,
                    physics: const NeverScrollableScrollPhysics(),
                    children: List.generate(4, (index) => const ShimmerStatsCard()),
                  ),
                  error: (e, _) => Text('Error: $e', style: AppTypography.body),
                  data: (stats) => GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    crossAxisSpacing: AppSpacing.md,
                    mainAxisSpacing: AppSpacing.md,
                    childAspectRatio: 1.2,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _StatCard(
                        title: 'Total Users',
                        value: stats.totalUsers.toString(),
                        icon: Icons.people,
                        color: AppColors.accent,
                      ).animate().fadeIn(delay: 0.ms).scale(begin: const Offset(0.9, 0.9)),
                      _StatCard(
                        title: 'Pending',
                        value: stats.pendingVerifications.toString(),
                        icon: Icons.hourglass_empty,
                        color: AppColors.warning,
                      ).animate().fadeIn(delay: 50.ms).scale(begin: const Offset(0.9, 0.9)),
                      _StatCard(
                        title: 'Verified',
                        value: stats.verifiedUsers.toString(),
                        icon: Icons.verified,
                        color: AppColors.success,
                      ).animate().fadeIn(delay: 100.ms).scale(begin: const Offset(0.9, 0.9)),
                      _StatCard(
                        title: 'Active Donors',
                        value: stats.activeDonors.toString(),
                        icon: Icons.favorite,
                        color: AppColors.accent,
                      ).animate().fadeIn(delay: 150.ms).scale(begin: const Offset(0.9, 0.9)),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  text: 'View Analytics',
                  onPressed: () => context.push(AppRoutes.analytics),
                ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
                const SizedBox(height: AppSpacing.xl),
                Text('Recent Users', style: AppTypography.title),
                const SizedBox(height: AppSpacing.md),
                usersAsync.when(
                  loading: () => ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 5,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: const ShimmerUserCard(),
                    ),
                  ),
                  error: (e, _) => Center(child: Text('Error: $e', style: AppTypography.body)),
                  data: (users) => ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: users.length > 10 ? 10 : users.length,
                    itemBuilder: (context, index) {
                      final user = users[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: _UserCard(
                          name: user.name ?? 'Unknown',
                          role: user.role.name,
                          status: user.verificationStatus.name,
                          isBanned: user.isBanned,
                          onBan: () async {
                            await ref.read(userNotifierProvider(user.uid).notifier).toggleBan(!user.isBanned);
                            ref.invalidate(allUsersProvider);
                            ref.invalidate(adminStatsProvider);
                          },
                        ).animate()
                            .fadeIn(delay: (30 * index).ms)
                            .slideX(begin: 0.1),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    this.color = AppColors.accent,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: AppSpacing.sm),
          Text(value, style: AppTypography.headline),
          Text(title, style: AppTypography.caption),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final String name;
  final String role;
  final String status;
  final bool isBanned;
  final VoidCallback onBan;

  const _UserCard({
    required this.name,
    required this.role,
    required this.status,
    required this.isBanned,
    required this.onBan,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.accent,
            child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?', style: const TextStyle(color: Colors.white)),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppTypography.body),
                Text(
                  '$role - ${status.toUpperCase()}',
                  style: AppTypography.caption.copyWith(
                    color: isBanned ? AppColors.error : AppColors.success,
                  ),
                ),
              ],
            ),
          ),
          if (isBanned)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Text('BANNED', style: AppTypography.caption.copyWith(color: AppColors.error)),
            ),
          IconButton(
            icon: Icon(Icons.block, color: isBanned ? AppColors.success : AppColors.error),
            onPressed: onBan,
          ),
        ],
      ),
    );
  }
}

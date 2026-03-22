import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../features/auth/providers/user_provider.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/shimmer_loading.dart';

class VerifierDashboardScreen extends ConsumerWidget {
  const VerifierDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingAsync = ref.watch(pendingVerificationsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Verifier Dashboard', style: AppTypography.display)
                  .animate()
                  .fadeIn(duration: 300.ms)
                  .slideY(begin: -0.2),
              const SizedBox(height: AppSpacing.xl),
              pendingAsync.when(
                loading: () => const ShimmerCard(),
                error: (e, _) => Text('Error: $e', style: AppTypography.body),
                data: (pending) => GlassCard(
                  child: Row(
                    children: [
                      Icon(Icons.pending_actions, color: AppColors.warning, size: 48),
                      const SizedBox(width: AppSpacing.md),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Pending Reviews', style: AppTypography.title),
                          Text(
                            '${pending.length} users awaiting verification',
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                    ],
                  ),
                ).animate().fadeIn().scale(begin: const Offset(0.95, 0.95)),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Review Queue', style: AppTypography.title),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: pendingAsync.when(
                  loading: () => ListView.builder(
                    itemCount: 5,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: const ShimmerUserCard(),
                    ),
                  ),
                  error: (e, _) => Center(child: Text('Error: $e', style: AppTypography.body)),
                  data: (users) {
                    if (users.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_circle, size: 64, color: AppColors.success.withValues(alpha: 0.5)),
                            const SizedBox(height: AppSpacing.md),
                            Text('All caught up!', style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: users.length,
                      itemBuilder: (context, index) {
                        final user = users[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: _ReviewCard(
                            name: user.name ?? 'Unknown',
                            bloodType: user.bloodType ?? 'Not set',
                            phone: user.phone ?? 'N/A',
                            onApprove: () async {
                              await ref.read(userNotifierProvider(user.uid).notifier)
                                  .updateVerificationStatus('verified');
                              ref.invalidate(pendingVerificationsProvider);
                            },
                            onReject: () async {
                              await ref.read(userNotifierProvider(user.uid).notifier)
                                  .updateVerificationStatus('rejected', rejectionReason: 'Documents not valid');
                              ref.invalidate(pendingVerificationsProvider);
                            },
                            onViewDetails: () => context.push('/verification-review/${user.uid}'),
                          ).animate()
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

class _ReviewCard extends StatelessWidget {
  final String name;
  final String bloodType;
  final String phone;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onViewDetails;

  const _ReviewCard({
    required this.name,
    required this.bloodType,
    required this.phone,
    required this.onApprove,
    required this.onReject,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onViewDetails,
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.accent,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: const TextStyle(color: Colors.white),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppTypography.body),
                Text('$bloodType - $phone', style: AppTypography.caption),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.check_circle, color: AppColors.success),
            onPressed: onApprove,
          ),
          IconButton(
            icon: const Icon(Icons.cancel, color: AppColors.error),
            onPressed: onReject,
          ),
        ],
      ),
    );
  }
}

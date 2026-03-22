import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../features/auth/providers/user_provider.dart';
import '../../../../features/blood_requests/providers/blood_request_provider.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/shimmer_loading.dart';

class ReceiverDashboardScreen extends ConsumerWidget {
  const ReceiverDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserId = ref.watch(currentUserIdProvider);

    if (currentUserId == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator(color: AppColors.accent)),
      );
    }

    final userAsync = ref.watch(userNotifierProvider(currentUserId));
    final requestsAsync = ref.watch(myRequestsProvider(currentUserId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              userAsync.when(
                loading: () => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ShimmerLoading(width: 100, height: 16),
                    const SizedBox(height: AppSpacing.sm),
                    const ShimmerLoading(width: 200, height: 32),
                  ],
                ),
                error: (e, _) => Text('Error: $e', style: AppTypography.body),
                data: (user) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hello,', style: AppTypography.label),
                    Text(user?.name ?? 'Receiver', style: AppTypography.display),
                  ],
                ),
              ).animate().fadeIn().slideX(begin: -0.2),
              userAsync.when(
                loading: () => const ShimmerLoading(width: 100, height: 16),
                error: (e, _) => const SizedBox.shrink(),
                data: (user) {
                  final isVerified = user?.isVerified ?? false;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PrimaryButton(
                        text: '+ Post New Request',
                        height: 60,
                        onPressed: isVerified ? () => context.go(AppRoutes.postRequest) : null,
                      ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2),
                      if (!isVerified)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.sm),
                          child: Center(
                            child: Text(
                              'Account verification required to post requests.',
                              style: AppTypography.caption.copyWith(color: AppColors.error),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('My Requests', style: AppTypography.title),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: requestsAsync.when(
                  loading: () => ListView.builder(
                    itemCount: 3,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: const ShimmerCard(),
                    ),
                  ),
                  error: (e, _) => Center(child: Text('Error: $e', style: AppTypography.body)),
                  data: (requests) {
                    if (requests.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inbox, size: 64, color: AppColors.textSecondary.withValues(alpha: 0.5)),
                            const SizedBox(height: AppSpacing.md),
                            Text('No requests yet', style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
                            const SizedBox(height: AppSpacing.md),
                            Text('Tap "Post New Request" to get started', style: AppTypography.caption),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: requests.length,
                      itemBuilder: (context, index) {
                        final request = requests[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: _RequestCard(
                            bloodType: request.bloodType,
                            patientName: request.receiverName,
                            location: request.location,
                            units: request.unitsNeeded,
                            status: request.status.name,
                            pledges: request.pledgedDonors.length,
                            onTap: () => context.push('/blood-request/${request.id}'),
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

class _RequestCard extends StatelessWidget {
  final String bloodType;
  final String patientName;
  final String location;
  final int units;
  final String status;
  final int pledges;
  final VoidCallback? onTap;

  const _RequestCard({
    required this.bloodType,
    required this.patientName,
    required this.location,
    required this.units,
    required this.status,
    required this.pledges,
    this.onTap,
  });

  Color _getStatusColor() {
    switch (status) {
      case 'open':
        return AppColors.success;
      case 'fulfilled':
        return AppColors.success;
      case 'expired':
        return AppColors.error;
      default:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOpen = status == 'open';
    return GlassCard(
      onTap: onTap,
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
                child: Text(bloodType, style: AppTypography.mono),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor().withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: AppTypography.caption.copyWith(color: _getStatusColor()),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(patientName, style: AppTypography.title),
          const SizedBox(height: 4),
          Text('$location - $units unit${units > 1 ? 's' : ''}', style: AppTypography.caption),
          if (isOpen) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Icon(Icons.people, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text('$pledges donors pledged', style: AppTypography.caption),
                const Spacer(),
                TextButton(
                  onPressed: onTap,
                  child: Text('View', style: AppTypography.label.copyWith(color: AppColors.accent)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

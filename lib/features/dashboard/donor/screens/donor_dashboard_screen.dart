import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../features/auth/providers/user_provider.dart';
import '../../../../features/blood_requests/providers/blood_request_provider.dart';
import '../../../../core/models/user_model.dart';
import '../../../../shared/services/blood_request_model.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/blood_type_badge.dart';
import '../../../../shared/widgets/urgent_badge.dart';
import '../../../../shared/widgets/shimmer_loading.dart';

class DonorDashboardScreen extends ConsumerStatefulWidget {
  const DonorDashboardScreen({super.key});
  @override
  ConsumerState<DonorDashboardScreen> createState() => _DonorDashboardScreenState();
}

class _DonorDashboardScreenState extends ConsumerState<DonorDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final currentUserId = ref.watch(currentUserIdProvider);

    if (currentUserId == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator(color: AppColors.accent)),
      );
    }

    final userAsync = ref.watch(userNotifierProvider(currentUserId));
    final requestsAsync = ref.watch(bloodRequestsProvider(20));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: userAsync.when(
          loading: () => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
          error: (e, _) => Center(child: Text('Error: $e', style: AppTypography.body)),
          data: (user) {
            if (user == null) return const Center(child: Text('User not found'));

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Welcome back,', style: AppTypography.label),
                          Text(user.name ?? 'Donor', style: AppTypography.headline.copyWith(fontSize: 28)),
                        ],
                      ).animate().fadeIn().slideX(begin: -0.2),
                      if (user.bloodType != null)
                        BloodTypeBadge(bloodType: user.bloodType!)
                            .animate().fadeIn().scale(begin: const Offset(0.8, 0.8)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  GlassCard(
                    isUrgent: user.isAvailable,
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => _toggleAvailability(user),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: user.isAvailable 
                                  ? AppColors.success.withValues(alpha: 0.2) 
                                  : AppColors.unselected.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.favorite, 
                              size: 36, 
                              color: user.isAvailable ? AppColors.success : AppColors.unselected,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Availability', style: AppTypography.title),
                              Text(
                                user.isAvailable ? 'You are available' : 'You are unavailable',
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: user.isAvailable,
                          onChanged: (v) => _toggleAvailability(user),
                          activeTrackColor: AppColors.success,
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      _buildStatCard(
                        icon: Icons.bloodtype,
                        label: 'Blood Type',
                        value: user.bloodType ?? 'N/A',
                        color: AppColors.accent,
                      ).animate().fadeIn(delay: 150.ms).scale(begin: const Offset(0.9, 0.9)),
                      const SizedBox(width: AppSpacing.md),
                      _buildStatCard(
                        icon: Icons.verified,
                        label: 'Status',
                        value: user.verificationStatus.name.toUpperCase(),
                        color: user.isVerified ? AppColors.success : AppColors.warning,
                      ).animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.9, 0.9)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    children: [
                      Text('Active Requests Nearby', style: AppTypography.title),
                      const Spacer(),
                      TextButton(
                        onPressed: () => context.go(AppRoutes.bloodRequests),
                        child: Text('View All', style: AppTypography.label.copyWith(color: AppColors.accent)),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  requestsAsync.when(
                    loading: () => SizedBox(
                      height: 160,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: 2,
                        itemBuilder: (context, index) => Padding(
                          padding: EdgeInsets.only(right: index < 1 ? AppSpacing.md : 0),
                          child: const SizedBox(width: 200, child: ShimmerCard()),
                        ),
                      ),
                    ),
                    error: (e, _) => Text('Error: $e'),
                    data: (requests) {
                      final urgentRequests = requests.where((r) => r.urgency == Urgency.urgent).take(5).toList();
                      
                      if (urgentRequests.isEmpty) {
                        return Center(
                          child: Text('No urgent requests nearby', style: AppTypography.caption),
                        );
                      }

                      return SizedBox(
                        height: 160,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: urgentRequests.length,
                          itemBuilder: (context, index) {
                            final request = urgentRequests[index];
                            return Padding(
                              padding: EdgeInsets.only(right: index < urgentRequests.length - 1 ? AppSpacing.md : 0),
                              child: _buildRequestCard(
                                bloodType: request.bloodType,
                                patientName: request.receiverName,
                                location: request.location,
                                units: request.unitsNeeded,
                                isUrgent: request.urgency == Urgency.urgent,
                                onTap: () => context.push('/blood-request/${request.id}'),
                              ).animate().fadeIn(delay: (100 * index).ms).slideX(begin: 0.1),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _toggleAvailability(UserModel user) async {
    final currentUserId = ref.read(currentUserIdProvider);
    if (currentUserId == null) return;

    HapticFeedback.mediumImpact();
    await ref.read(userNotifierProvider(currentUserId).notifier).updateUser(
      isAvailable: !user.isAvailable,
    );
  }

  Widget _buildStatCard({required IconData icon, required String label, required String value, required Color color}) {
    return Expanded(
      child: GlassCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: AppSpacing.sm),
            Text(value, style: AppTypography.title),
            Text(label, style: AppTypography.caption),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestCard({
    required String bloodType,
    required String patientName,
    required String location,
    required int units,
    required bool isUrgent,
    VoidCallback? onTap,
  }) {
    return GlassCard(
      isUrgent: isUrgent,
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: SizedBox(
        width: 200,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                BloodTypeBadge(bloodType: bloodType),
                const Spacer(),
                if (isUrgent) const UrgentBadge(),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(patientName, style: AppTypography.title),
            Text(location, style: AppTypography.caption),
            const Spacer(),
            Row(
              children: [
                Text('$units unit needed', style: AppTypography.caption),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('Pledge', style: AppTypography.caption.copyWith(color: Colors.white)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

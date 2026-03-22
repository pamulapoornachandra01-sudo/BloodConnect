import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/blood_type_badge.dart';
import '../../../../shared/widgets/urgent_badge.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/services/blood_request_model.dart';
import '../../providers/blood_request_provider.dart';
import '../../../auth/providers/user_provider.dart';

class BloodRequestDetailScreen extends ConsumerWidget {
  final String requestId;

  const BloodRequestDetailScreen({super.key, required this.requestId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestAsync = ref.watch(singleBloodRequestProvider(requestId));
    final currentUserId = ref.watch(currentUserIdProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Request Details', style: AppTypography.title),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary), onPressed: () => Navigator.pop(context)),
      ),
      body: requestAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (request) {
          final isPledged = currentUserId != null && request.pledgedDonors.contains(currentUserId);
          final isUrgent = request.urgency == Urgency.urgent;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GlassCard(
                  isUrgent: isUrgent,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          BloodTypeBadge(bloodType: request.bloodType, fontSize: 16),
                          const SizedBox(width: AppSpacing.md),
                          if (isUrgent) const UrgentBadge(),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _InfoRow(label: 'Patient', value: request.receiverName),
                      _InfoRow(label: 'Hospital', value: request.hospitalName),
                      _InfoRow(label: 'Location', value: request.location),
                      _InfoRow(label: 'Units Needed', value: '${request.unitsNeeded} units'),
                      _InfoRow(label: 'Contact', value: request.contactPhone),
                      _InfoRow(label: 'Status', value: request.status.name.toUpperCase()),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Pledged Donors (${request.pledgedDonors.length})', style: AppTypography.title),
                const SizedBox(height: AppSpacing.md),
                if (request.pledgedDonors.isEmpty)
                  const Center(child: Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: Text('No donors have pledged yet', style: TextStyle(color: AppColors.textSecondary)),
                  ))
                else
                  ...request.pledgedDonors.map((uid) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _DonorPledgeTile(uid: uid),
                  )),
                const SizedBox(height: AppSpacing.xl),
                if (currentUserId != request.receiverId)
                  Consumer(
                    builder: (context, ref, child) {
                      final currentUserAsync = ref.watch(userNotifierProvider(currentUserId!));
                      return currentUserAsync.when(
                        loading: () => const CircularProgressIndicator(),
                        error: (_, _) => const SizedBox.shrink(),
                        data: (currentUser) {
                          final isVerified = currentUser?.isVerified ?? false;
                          
                          return Column(
                            children: [
                              CustomButton(
                                text: isPledged ? 'Withdraw Pledge' : 'Pledge to Donate',
                                color: isPledged ? AppColors.unselected : AppColors.accent,
                                onPressed: !isVerified && !isPledged
                                    ? null 
                                    : () => _handlePledge(context, ref, request, currentUserId, isPledged),
                              ),
                              if (!isVerified)
                                Padding(
                                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                                  child: Text(
                                    'Account verification required to pledge.',
                                    style: AppTypography.caption.copyWith(color: AppColors.error),
                                  ),
                                ),
                            ],
                          );
                        },
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _handlePledge(BuildContext context, WidgetRef ref, BloodRequestModel request, String? userId, bool isPledged) async {
    if (userId == null) return;

    final notifier = ref.read(bloodRequestNotifierProvider.notifier);
    bool success;
    
    if (isPledged) {
      success = await notifier.unpledgeFromRequest(request.id, userId);
    } else {
      success = await notifier.pledgeToRequest(request.id, userId);
    }

    if (success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isPledged ? 'Pledge withdrawn' : 'Pledge successful!'),
          backgroundColor: isPledged ? AppColors.warning : AppColors.success,
        ),
      );
    }
  }
}

class _DonorPledgeTile extends ConsumerWidget {
  final String uid;
  const _DonorPledgeTile({required this.uid});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userNotifierProvider(uid));
    return userAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (user) => GlassCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppColors.accent.withValues(alpha: 0.2),
              child: Text(user?.name?[0] ?? '?', style: const TextStyle(color: AppColors.accent)),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user?.name ?? 'Anonymous Donor', style: AppTypography.body),
                Text('${user?.bloodType ?? '??'} - Verified Donor', style: AppTypography.caption),
              ],
            )),
            const Icon(Icons.check_circle, color: AppColors.success, size: 20),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100, child: Text(label, style: AppTypography.caption)),
          Expanded(child: Text(value, style: AppTypography.body)),
        ],
      ),
    );
  }
}

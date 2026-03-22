import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../features/auth/providers/user_provider.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../core/models/user_model.dart';

class VerificationReviewScreen extends ConsumerStatefulWidget {
  final String uid;

  const VerificationReviewScreen({super.key, required this.uid});

  @override
  ConsumerState<VerificationReviewScreen> createState() => _VerificationReviewScreenState();
}

class _VerificationReviewScreenState extends ConsumerState<VerificationReviewScreen> {
  bool _isProcessing = false;

  void _handleImageTap(String path, String title) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
      );

      final signedUrl = await ref.read(signedUrlProvider(path).future);
      
      if (mounted) {
        Navigator.pop(context); // Close loading
        _showImagePreview(signedUrl, title);
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to get secure link: $e')),
        );
      }
    }
  }

  void _showImagePreview(String url, String title) {
    showDialog(
      context: context,
      useSafeArea: false,
      builder: (context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: Text(title, style: const TextStyle(color: Colors.white)),
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: InteractiveViewer(
            minScale: 0.5,
            maxScale: 4.0,
            child: Image.network(
              url,
              fit: BoxFit.contain,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                );
              },
              errorBuilder: (context, error, stackTrace) => const Center(
                child: Icon(Icons.error, color: Colors.white, size: 64),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _approveUser() async {
    setState(() => _isProcessing = true);
    try {
      await ref.read(userNotifierProvider(widget.uid).notifier)
          .updateVerificationStatus('verified');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('User approved successfully'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _rejectUser(String reason) async {
    setState(() => _isProcessing = true);
    try {
      await ref.read(userNotifierProvider(widget.uid).notifier)
          .updateVerificationStatus('rejected', rejectionReason: reason);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('User rejected'),
            backgroundColor: AppColors.warning,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _showRejectDialog() {
    final reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Reject User', style: AppTypography.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Please provide a reason for rejection:', style: AppTypography.body),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Enter reason...',
                hintStyle: AppTypography.caption,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  borderSide: const BorderSide(color: AppColors.accent),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _rejectUser(reasonController.text.isNotEmpty 
                  ? reasonController.text 
                  : 'Documents not valid');
            },
            child: Text('Reject', style: AppTypography.body.copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userNotifierProvider(widget.uid));
    final currentUserRole = ref.watch(currentUserRoleProvider);

    // Security Guard: Only Admins and Verifiers can access this screen
    if (currentUserRole != null && 
        currentUserRole != AppRole.admin && 
        currentUserRole != AppRole.superAdmin && 
        currentUserRole != AppRole.verifier) {
      return Scaffold(
        body: Center(
          child: Text('Unauthorized: Verifier access required', style: AppTypography.title),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text('Review Verification', style: AppTypography.title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
      ),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 48),
              const SizedBox(height: AppSpacing.md),
              Text('Error: $e', style: AppTypography.body),
            ],
          ),
        ),
        data: (user) {
          if (user == null) {
            return Center(
              child: Text('User not found', style: AppTypography.body),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GlassCard(
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: AppColors.accent,
                        child: Text(
                          user.name?.isNotEmpty == true 
                              ? user.name![0].toUpperCase() 
                              : '?',
                          style: AppTypography.display.copyWith(color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.name ?? 'Unknown', style: AppTypography.headline),
                            const SizedBox(height: AppSpacing.xs),
                            Text(user.phone ?? 'No phone', style: AppTypography.body),
                            const SizedBox(height: AppSpacing.xs),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8, 
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.accent.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(AppRadius.sm),
                                  ),
                                  child: Text(
                                    user.bloodType ?? 'Not set',
                                    style: AppTypography.mono.copyWith(color: AppColors.accent),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8, 
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getRoleColor(user.role.name).withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(AppRadius.sm),
                                  ),
                                  child: Text(
                                    user.role.name.toUpperCase(),
                                    style: AppTypography.caption.copyWith(
                                      color: _getRoleColor(user.role.name),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn().slideY(begin: -0.1),
                const SizedBox(height: AppSpacing.xl),
                Text('Verification Documents', style: AppTypography.title)
                    .animate().fadeIn(delay: 100.ms),
                const SizedBox(height: AppSpacing.md),
                if (user.idCardUrl != null && user.idCardUrl!.isNotEmpty)
                  GlassCard(
                    onTap: () => _handleImageTap(user.idCardUrl!, 'ID Card'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.sm),
                              decoration: BoxDecoration(
                                color: AppColors.accent.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(AppRadius.sm),
                              ),
                              child: const Icon(
                                Icons.badge,
                                color: AppColors.accent,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('ID Card', style: AppTypography.body),
                                  Text(
                                    'Tap to view securely',
                                    style: AppTypography.caption,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right,
                              color: AppColors.textSecondary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 150.ms).slideX(begin: 0.1),
                if (user.selfieUrl != null && user.selfieUrl!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  GlassCard(
                    onTap: () => _handleImageTap(user.selfieUrl!, 'Selfie'),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: const Icon(
                            Icons.face,
                            color: AppColors.accent,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Selfie', style: AppTypography.body),
                              Text(
                                'Tap to view securely',
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 180.ms).slideX(begin: 0.1),
                ] else
                  GlassCard(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: const Icon(
                            Icons.warning,
                            color: AppColors.warning,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            'No documents uploaded',
                            style: AppTypography.body,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 150.ms),
                const SizedBox(height: AppSpacing.xl),
                Text('Status', style: AppTypography.title)
                    .animate().fadeIn(delay: 200.ms),
                const SizedBox(height: AppSpacing.md),
                GlassCard(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: _getStatusColor(user.verificationStatus).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Icon(
                          _getStatusIcon(user.verificationStatus),
                          color: _getStatusColor(user.verificationStatus),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getStatusText(user.verificationStatus),
                              style: AppTypography.body,
                            ),
                            if (user.verificationStatus == VerificationStatus.rejected && 
                                user.rejectionReason != null)
                              Text(
                                'Reason: ${user.rejectionReason}',
                                style: AppTypography.caption.copyWith(color: AppColors.error),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 250.ms),
                const SizedBox(height: AppSpacing.xl),
                if (user.verificationStatus == VerificationStatus.pending || 
                    user.verificationStatus == VerificationStatus.inReview) ...[
                  PrimaryButton(
                    text: _isProcessing ? 'Processing...' : 'Approve User',
                    onPressed: _isProcessing ? null : _approveUser,
                  ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2),
                  const SizedBox(height: AppSpacing.md),
                  GestureDetector(
                    onTap: _isProcessing ? null : _showRejectDialog,
                    child: Container(
                      height: 52,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.error, width: 1),
                      ),
                      child: Center(
                        child: Text(
                          'Reject User',
                          style: AppTypography.body.copyWith(color: AppColors.error),
                        ),
                      ),
                    ),
                  ).animate().fadeIn(delay: 350.ms).slideY(begin: 0.2),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'donor':
        return AppColors.accent;
      case 'receiver':
        return AppColors.success;
      case 'verifier':
        return AppColors.warning;
      case 'admin':
      case 'superAdmin':
        return const Color(0xFF9C27B0);
      default:
        return AppColors.textSecondary;
    }
  }

  Color _getStatusColor(VerificationStatus status) {
    switch (status) {
      case VerificationStatus.verified:
        return AppColors.success;
      case VerificationStatus.rejected:
        return AppColors.error;
      case VerificationStatus.pending:
      case VerificationStatus.inReview:
        return AppColors.warning;
    }
  }

  IconData _getStatusIcon(VerificationStatus status) {
    switch (status) {
      case VerificationStatus.verified:
        return Icons.check_circle;
      case VerificationStatus.rejected:
        return Icons.cancel;
      case VerificationStatus.pending:
      case VerificationStatus.inReview:
        return Icons.hourglass_empty;
    }
  }

  String _getStatusText(VerificationStatus status) {
    switch (status) {
      case VerificationStatus.verified:
        return 'Verified';
      case VerificationStatus.rejected:
        return 'Rejected';
      case VerificationStatus.pending:
        return 'Pending Review';
      case VerificationStatus.inReview:
        return 'Under Review';
    }
  }
}

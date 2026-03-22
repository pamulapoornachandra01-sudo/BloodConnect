import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/models/user_model.dart';
import '../../../../rbac/rbac_service.dart';
import '../../../auth/providers/user_provider.dart';

class VerificationPendingScreen extends ConsumerStatefulWidget {
  const VerificationPendingScreen({super.key});

  @override
  ConsumerState<VerificationPendingScreen> createState() => _VerificationPendingScreenState();
}

class _VerificationPendingScreenState extends ConsumerState<VerificationPendingScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isSigningOut = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(seconds: 2), vsync: this)..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleSignOut() async {
    if (_isSigningOut) return;
    
    setState(() => _isSigningOut = true);
    
    try {
      await Supabase.instance.client.auth.signOut();
      if (mounted) {
        context.go(AppRoutes.login);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sign out failed: ${e.toString()}')),
        );
        setState(() => _isSigningOut = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = ref.watch(currentUserIdProvider);
    if (uid == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final userAsync = ref.watch(userStreamProvider(uid));

    return userAsync.when(
      loading: () => const Scaffold(backgroundColor: AppColors.background, body: Center(child: CircularProgressIndicator(color: AppColors.accent))),
      error: (e, _) => Scaffold(backgroundColor: AppColors.background, body: Center(child: Text('Error: $e'))),
      data: (user) {
        if (user == null) return const Scaffold(body: Center(child: Text('User not found')));

        // AUTO-NAVIGATE if verified
        if (user.verificationStatus == VerificationStatus.verified) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            context.go(RbacService.getHomeRoute(user.role));
          });
        }

        final isRejected = user.verificationStatus == VerificationStatus.rejected;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  _buildStatusIcon(isRejected),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    isRejected ? 'Verification Rejected' : 'Verification Pending',
                    style: AppTypography.headline.copyWith(
                      color: isRejected ? AppColors.error : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    isRejected 
                        ? (user.rejectionReason ?? 'Your documents did not meet our verification standards.')
                        : 'Your documents are being reviewed by our team. This usually takes 24-48 hours.',
                    textAlign: TextAlign.center,
                    style: AppTypography.body.copyWith(color: AppColors.textSecondary),
                  ),
                  const Spacer(),
                  if (isRejected)
                    _buildReuploadButton()
                  else
                    _buildStatusBanner(),
                  const SizedBox(height: AppSpacing.lg),
                  TextButton(
                    onPressed: _handleSignOut,
                    child: _isSigningOut
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text('Sign Out', style: AppTypography.body.copyWith(color: AppColors.accent)),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusIcon(bool isRejected) {
    if (isRejected) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.error_outline, size: 64, color: AppColors.error),
      ).animate().shake(duration: 500.ms);
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(color: AppColors.warning.withValues(alpha: 0.1), shape: BoxShape.circle),
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 100,
                height: 100,
                child: CircularProgressIndicator(
                  value: _controller.value, 
                  strokeWidth: 3, 
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.warning),
                ),
              ),
              const Icon(Icons.hourglass_empty, size: 48, color: AppColors.warning),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusBanner() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.card, 
        borderRadius: BorderRadius.circular(AppRadius.lg), 
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              'You will be notified once your account is verified.', 
              style: AppTypography.caption,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms);
  }

  Widget _buildReuploadButton() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: () => context.push(AppRoutes.verificationUpload),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
            ),
            child: Text(
              'RE-UPLOAD DOCUMENTS',
              style: AppTypography.label.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Please ensure all information is clear and matches your government ID.',
          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ),
      ],
    ).animate().slideY(begin: 0.2, duration: 400.ms).fadeIn();
  }
}

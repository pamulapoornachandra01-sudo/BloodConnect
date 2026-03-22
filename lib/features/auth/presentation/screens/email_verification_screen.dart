import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../providers/auth_provider.dart';
import '../../../../shared/widgets/custom_button.dart';

class EmailVerificationScreen extends ConsumerStatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  ConsumerState<EmailVerificationScreen> createState() => _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends ConsumerState<EmailVerificationScreen> {
  bool _isChecking = false;
  Timer? _timer;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _sendVerification();
    // Auto check every 3 seconds
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      _checkStatus();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

   Future<void> _sendVerification() async {
    try {
      setState(() => _errorMessage = null);
      await ref.read(authProvider.notifier).sendEmailVerification();
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.toString());
      }
    }
  }

   Future<void> _checkStatus() async {
     try {
       final isVerified = await ref.read(authProvider.notifier).checkEmailVerificationStatus();
       if (isVerified && mounted) {
         _timer?.cancel();
         // After email verification, go to role selection to choose role
         context.go(AppRoutes.roleSelection);
       }
     } catch (e) {
       debugPrint('Error checking verification status: $e');
     }
   }

  Future<void> _handleManualCheck() async {
    setState(() => _isChecking = true);
    await _checkStatus();
    if (mounted) setState(() => _isChecking = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.mark_email_unread_outlined, size: 64, color: AppColors.accent),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Text('Verify your email', style: AppTypography.display.copyWith(fontSize: 28)),
              const SizedBox(height: AppSpacing.md),
              Text(
                'We\'ve sent a verification link to your email. Please click the link to continue.',
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(color: AppColors.textSecondary),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: AppSpacing.lg),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: AppTypography.caption.copyWith(color: AppColors.error),
                ),
              ],
              const SizedBox(height: AppSpacing.xxl),
              CustomButton(
                text: 'I\'ve verified my email',
                isLoading: _isChecking,
                onPressed: _handleManualCheck,
              ),
              const SizedBox(height: AppSpacing.lg),
              TextButton(
                onPressed: _sendVerification,
                child: Text('Resend email', style: AppTypography.label.copyWith(color: AppColors.accent)),
              ),
              const SizedBox(height: AppSpacing.xl),
              const CircularProgressIndicator(strokeWidth: 2, color: AppColors.accent),
              const SizedBox(height: AppSpacing.md),
              Text('Waiting for verification...', style: AppTypography.caption),
            ],
          ),
        ),
      ),
    );
  }
}

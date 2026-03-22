import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _hasError = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      setState(() {
        _hasError = false;
        _errorMessage = '';
      });
      
      // Minimum display time for splash screen for premium feel
      await Future.delayed(const Duration(milliseconds: 2500));
      
      if (!mounted) return;
      await _navigateToNextScreen();
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = e.toString();
        });
      }
    }
  }

  Future<void> _navigateToNextScreen() async {
    final user = Supabase.instance.client.auth.currentUser;
    
    if (user == null) {
      if (mounted) context.go(AppRoutes.welcome);
      return;
    }

    final isEmailVerified = user.emailConfirmedAt != null;

    if (!isEmailVerified) {
      if (mounted) context.go(AppRoutes.emailVerification);
      return;
    }

    try {
      final userId = user.id;
      final supabase = Supabase.instance.client;
      
      final response = await supabase.from('users').select().eq('uid', userId).maybeSingle().timeout(
        const Duration(seconds: 8),
      );
      
      if (!mounted) return;

      if (response == null) {
        context.go(AppRoutes.roleSelection);
        return;
      }

      final role = response['role'] as String? ?? 'donor';
      final verificationStatus = response['verification_status'] as String?;

      if (role == 'donor' || role == 'receiver') {
        if (verificationStatus == null) {
          context.go(AppRoutes.verificationUpload);
          return;
        }
        if (verificationStatus == 'pending' || 
            verificationStatus == 'inReview' || 
            verificationStatus == 'rejected') {
          context.go(AppRoutes.verificationPending);
          return;
        }
      }

      _navigateByRole(role);
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = 'Connection error. Please check your internet.';
        });
      }
    }
  }

  void _navigateByRole(String role) {
    switch (role) {
      case 'donor':
        context.go(AppRoutes.donorDashboard);
        break;
      case 'receiver':
        context.go(AppRoutes.receiverDashboard);
        break;
      case 'admin':
      case 'superAdmin':
        context.go(AppRoutes.adminDashboard);
        break;
      case 'verifier':
        context.go(AppRoutes.verifierDashboard);
        break;
      default:
        context.go(AppRoutes.donorDashboard);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [
              AppColors.accent.withValues(alpha: 0.1),
              AppColors.background,
            ],
            center: Alignment.center,
            radius: 0.8,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Premium Brand Mark - Simplified
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.accent, Color(0xFFC62828)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.3),
                    blurRadius: 25,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(
                Icons.bloodtype,
                size: 38,
                color: Colors.white,
              ),
            ).animate().fadeIn(duration: 1000.ms).scale(begin: const Offset(0.9, 0.9), end: const Offset(1, 1), curve: Curves.easeOutBack),
            
            const SizedBox(height: 48),
            
            Text(
              'BLOOD CONNECT',
              style: AppTypography.display.copyWith(
                fontSize: 28,
                letterSpacing: 10,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ).animate().fadeIn(delay: 500.ms, duration: 800.ms).slideY(begin: 0.1, end: 0),
            
            const SizedBox(height: 16),
            
            Container(
              height: 1,
              width: 30,
              color: AppColors.accent.withValues(alpha: 0.5),
            ).animate().fadeIn(delay: 900.ms).scaleX(begin: 0, end: 1, duration: 800.ms),
            
            const SizedBox(height: 16),
            
            Text(
              'ELITE DONOR NETWORK',
              style: AppTypography.label.copyWith(
                letterSpacing: 5,
                color: AppColors.textSecondary.withValues(alpha: 0.7),
                fontSize: 9,
                fontWeight: FontWeight.w300,
              ),
            ).animate().fadeIn(delay: 1100.ms),
            
            const SizedBox(height: 100),
            
            if (!_hasError)
              SizedBox(
                width: 32,
                child: LinearProgressIndicator(
                  minHeight: 2,
                  backgroundColor: Colors.white.withValues(alpha: 0.05),
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent.withValues(alpha: 0.5)),
                ),
              ).animate().fadeIn(delay: 1300.ms)
            else ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  _errorMessage,
                  textAlign: TextAlign.center,
                  style: AppTypography.body.copyWith(color: AppColors.error, fontSize: 13),
                ),
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: _initializeApp,
                child: Text(
                  'RETRY CONNECTION',
                  style: AppTypography.label.copyWith(color: AppColors.accent, letterSpacing: 2),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

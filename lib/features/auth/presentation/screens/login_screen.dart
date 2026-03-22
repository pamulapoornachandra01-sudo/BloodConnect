import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _errorText;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

   Future<void> _handleLogin() async {
     final email = _emailController.text.trim();
     final password = _passwordController.text.trim();

     if (email.isEmpty || password.isEmpty) {
       setState(() {
         _errorText = 'Please enter email and password';
       });
       return;
     }

     setState(() {
       _errorText = null;
       _isLoading = true;
     });

     try {
       final user = await ref.read(authProvider.notifier).signInWithEmail(email, password);
       if (!mounted) return;

       if (user == null) {
         setState(() {
           _errorText = 'Login failed - no user returned';
           _isLoading = false;
         });
         return;
       }

       if (user.emailConfirmedAt == null) {
         context.go(AppRoutes.emailVerification);
       } else {
         // Check if user exists in users table and get their role
         final supabase = Supabase.instance.client;
         final userData = await supabase
             .from('users')
             .select('role')
             .eq('uid', user.id)
             .single();
         
         if (!mounted) return;

         if (userData != null && userData['role'] != null) {
           final role = userData['role'] as String;
           // Navigate directly to appropriate dashboard based on role
           if (role == 'admin') {
             context.go(AppRoutes.adminDashboard);
           } else if (role == 'verifier') {
             context.go(AppRoutes.verifierDashboard);
           } else if (role == 'donor') {
             context.go(AppRoutes.donorDashboard);
           } else if (role == 'receiver') {
             context.go(AppRoutes.receiverDashboard);
           } else {
             // Default to role selection if role is not recognized
             context.go(AppRoutes.roleSelection);
           }
         } else {
           // If user doesn't exist in users table, go to role selection
           context.go(AppRoutes.roleSelection);
         }
       }
     } catch (e) {
       if (mounted) {
         setState(() {
           _errorText = e.toString();
           _isLoading = false;
         });
       }
     }
   }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 60),
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.bloodtype,
                      size: 64,
                      color: AppColors.accent,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Center(
                  child: Text(
                    'Blood Connect',
                    style: AppTypography.display,
                  ),
                ),
                const SizedBox(height: 60),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.4),
                        blurRadius: 24,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Welcome Back', style: AppTypography.title),
                      const SizedBox(height: AppSpacing.md),
                      _buildTextField(
                        controller: _emailController,
                        hint: 'Email Address',
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _buildTextField(
                        controller: _passwordController,
                        hint: 'Password',
                        icon: Icons.lock_outline,
                        obscureText: true,
                      ),
                      if (_errorText != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(_errorText!, style: AppTypography.caption.copyWith(color: AppColors.error)),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      _buildLoginButton(),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Center(
                  child: TextButton(
                    onPressed: () => context.go(AppRoutes.register),
                    child: RichText(
                      text: TextSpan(
                        text: "Don't have an account? ",
                        style: AppTypography.label,
                        children: [
                          TextSpan(
                            text: 'Register',
                            style: AppTypography.label.copyWith(
                              color: AppColors.accent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
            decoration: const BoxDecoration(border: Border(right: BorderSide(color: AppColors.border))),
            child: Icon(icon, color: AppColors.textSecondary, size: 20),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              obscureText: obscureText,
              style: AppTypography.body,
              decoration: InputDecoration(
                hintText: hint,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginButton() {
    return GestureDetector(
      onTap: _isLoading ? null : _handleLogin,
      child: Container(
        height: 52,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [AppColors.accent, Color(0xFFC62828)]),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Center(
          child: _isLoading
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Text('Login', style: AppTypography.body.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}

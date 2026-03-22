import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';

class RoleSelectionScreen extends ConsumerStatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  ConsumerState<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends ConsumerState<RoleSelectionScreen> {
  String? _selectedRole;
  bool _isLoading = false;

  Future<void> _continue() async {
    if (_selectedRole == null) return;

    setState(() => _isLoading = true);

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please login first')),
          );
        }
        setState(() => _isLoading = false);
        return;
      }

      final supabase = Supabase.instance.client;
      
      final userData = {
        'uid': user.id,
        'email': user.email ?? '',
        'name': user.userMetadata?['full_name'] ?? '',
        'role': _selectedRole,
        'is_banned': false,
        'verification_status': 'pending',
        'updated_at': DateTime.now().toIso8601String(),
      };

      await supabase.from('users').upsert(
        userData,
        onConflict: 'uid',
      );

      if (mounted) {
        if (_selectedRole == 'donor' || _selectedRole == 'receiver') {
          context.go(AppRoutes.verificationUpload);
        } else {
          _navigateToDashboard(_selectedRole!);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _navigateToDashboard(String role) {
    switch (role) {
      case 'donor':
        context.go(AppRoutes.donorDashboard);
        break;
      case 'receiver':
        context.go(AppRoutes.receiverDashboard);
        break;
      case 'admin':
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
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              Text(
                'Choose Your Role',
                style: AppTypography.headline,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Select how you want to use Blood Connect',
                style: AppTypography.label,
              ),
              const SizedBox(height: AppSpacing.xxl),
              _RoleCard(
                icon: Icons.bloodtype,
                iconColor: AppColors.accent,
                title: 'Donor',
                description: 'I want to donate blood and help save lives in emergencies',
                isSelected: _selectedRole == 'donor',
                onTap: () => setState(() => _selectedRole = 'donor'),
              ),
              const SizedBox(height: AppSpacing.md),
              _RoleCard(
                icon: Icons.personal_injury,
                iconColor: AppColors.warning,
                title: 'Receiver',
                description: 'I need blood for a patient or represent someone who does',
                isSelected: _selectedRole == 'receiver',
                onTap: () => setState(() => _selectedRole = 'receiver'),
              ),
              const SizedBox(height: AppSpacing.md),
              _RoleCard(
                icon: Icons.admin_panel_settings,
                iconColor: Colors.purple,
                title: 'Admin',
                description: 'I manage the platform and users',
                isSelected: _selectedRole == 'admin',
                onTap: () => setState(() => _selectedRole = 'admin'),
              ),
              const SizedBox(height: AppSpacing.md),
              _RoleCard(
                icon: Icons.verified_user,
                iconColor: Colors.blue,
                title: 'Verifier',
                description: 'I verify donor and receiver documents',
                isSelected: _selectedRole == 'verifier',
                onTap: () => setState(() => _selectedRole = 'verifier'),
              ),
              const Spacer(),
              GestureDetector(
                onTap: _selectedRole != null && !_isLoading ? _continue : null,
                child: Container(
                  height: 52,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: _selectedRole != null
                        ? const LinearGradient(
                            colors: [AppColors.accent, Color(0xFFC62828)],
                          )
                        : null,
                    color: _selectedRole == null ? AppColors.surface : null,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    boxShadow: _selectedRole != null
                        ? [
                            BoxShadow(
                              color: AppColors.accent.withValues(alpha: 0.35),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            'Continue',
                            style: AppTypography.body.copyWith(
                              color: _selectedRole != null ? Colors.white : AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: isSelected ? AppColors.accent : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.accentGlow,
                    blurRadius: 20,
                    spreadRadius: 0,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, color: iconColor, size: 32),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.title),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: AppColors.accent,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }
}

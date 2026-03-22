import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../features/auth/providers/user_provider.dart';
import '../../../../features/auth/providers/auth_provider.dart';
import '../../../../core/models/user_model.dart';
import '../../../../shared/widgets/glass_card.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Logout', style: AppTypography.title),
        content: Text('Are you sure you want to logout?', style: AppTypography.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: AppTypography.label),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Logout', style: AppTypography.label.copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await ref.read(authProvider.notifier).signOut();
      if (mounted) {
        context.go(AppRoutes.login);
      }
    }
  }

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

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: userAsync.when(
          loading: () => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
          error: (e, _) => Center(child: Text('Error: $e', style: AppTypography.body)),
          data: (user) {
            if (user == null) {
              return const Center(child: Text('User not found', style: TextStyle(color: AppColors.textPrimary)));
            }
            return _ProfileContent(user: user, onLogout: _handleLogout);
          },
        ),
      ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  final UserModel user;
  final VoidCallback onLogout;

  const _ProfileContent({required this.user, required this.onLogout});

  String _getInitials(String? name) {
    if (name == null || name.isEmpty) return '?';
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }

  String _formatDate(DateTime date) {
    return DateFormat('MMM yyyy').format(date);
  }

  Color _getStatusColor() {
    switch (user.verificationStatus) {
      case VerificationStatus.verified:
        return AppColors.success;
      case VerificationStatus.pending:
      case VerificationStatus.inReview:
        return AppColors.warning;
      case VerificationStatus.rejected:
        return AppColors.error;
    }
  }

  String _getStatusText() {
    switch (user.verificationStatus) {
      case VerificationStatus.verified:
        return 'Verified';
      case VerificationStatus.pending:
        return 'Pending';
      case VerificationStatus.inReview:
        return 'In Review';
      case VerificationStatus.rejected:
        return 'Rejected';
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.xl),
          // Profile Image with Animation
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.accent.withValues(alpha: 0.5), width: 2),
            ),
            child: CircleAvatar(
              radius: 54,
              backgroundColor: AppColors.card,
              backgroundImage: user.photoUrl != null ? NetworkImage(user.photoUrl!) : null,
              child: user.photoUrl == null
                  ? Text(
                      _getInitials(user.name),
                      style: AppTypography.display.copyWith(fontSize: 32),
                    )
                  : null,
            ),
          ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
          
          const SizedBox(height: AppSpacing.lg),
          Text(user.name ?? 'No Name', style: AppTypography.headline),
          Text(user.email, style: AppTypography.label),
          
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (user.bloodType != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    border: Border.all(color: AppColors.accent.withValues(alpha: 0.2)),
                  ),
                  child: Text(user.bloodType!, style: AppTypography.mono.copyWith(color: AppColors.accent, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor().withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(color: _getStatusColor().withValues(alpha: 0.2)),
                ),
                child: Text(_getStatusText(), style: AppTypography.caption.copyWith(color: _getStatusColor(), fontWeight: FontWeight.w600)),
              ),
            ],
          ).animate().fadeIn(delay: 200.ms),
          
          const SizedBox(height: AppSpacing.xl),
          
          // Stats Card
          GlassCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatItem(label: 'Points', value: user.points.toString(), color: AppColors.warning),
                Container(width: 1, height: 40, color: AppColors.border),
                _StatItem(label: 'Rank', value: user.donorRank ?? 'Novice', color: AppColors.accent),
              ],
            ),
          ).animate().slideY(begin: 0.1, duration: 400.ms).fadeIn(),
          
          const SizedBox(height: AppSpacing.lg),
          
          GlassCard(
            child: Column(
              children: [
                _ProfileRow(icon: Icons.calendar_today, label: 'Member Since', value: _formatDate(user.createdAt)),
                const Divider(color: AppColors.border, height: 1),
                _ProfileRow(icon: Icons.work_outline, label: 'Account Role', value: user.role.name.toUpperCase()),
                if (user.phone != null) ...[
                  const Divider(color: AppColors.border, height: 1),
                  _ProfileRow(icon: Icons.phone_outlined, label: 'Contact', value: user.phone!),
                ],
              ],
            ),
          ).animate().slideY(begin: 0.1, delay: 100.ms, duration: 400.ms).fadeIn(),
          
          const SizedBox(height: AppSpacing.lg),
          
          if (user.role == AppRole.donor) ...[
            GlassCard(
              child: Column(
                children: [
                  _MenuItem(icon: Icons.history, label: 'Donation History', onTap: () => context.push(AppRoutes.donationHistory)),
                  const Divider(color: AppColors.border, height: 1),
                  _MenuItem(icon: Icons.leaderboard, label: 'Elite Leaderboard', onTap: () => context.push(AppRoutes.leaderboard)),
                ],
              ),
            ).animate().slideY(begin: 0.1, delay: 200.ms, duration: 400.ms).fadeIn(),
            const SizedBox(height: AppSpacing.lg),
          ],
          
          GlassCard(
            child: Column(
              children: [
                _MenuItem(icon: Icons.edit_outlined, label: 'Edit Account Details', onTap: () => context.push(AppRoutes.editProfile)),
                const Divider(color: AppColors.border, height: 1),
                _MenuItem(icon: Icons.map_outlined, label: 'Nearby Requests Map', onTap: () => context.push(AppRoutes.nearbyMap)),
                const Divider(color: AppColors.border, height: 1),
                _MenuItem(icon: Icons.help_outline, label: 'Help & Support Center', onTap: () => context.push(AppRoutes.help)),
                const Divider(color: AppColors.border, height: 1),
                _MenuItem(icon: Icons.logout, label: 'Secure Logout', onTap: onLogout, isDestructive: true),
              ],
            ),
          ).animate().slideY(begin: 0.1, delay: 300.ms, duration: 400.ms).fadeIn(),
          
          const SizedBox(height: AppSpacing.xxl),
          Text('V 1.0.0 — SECURE', style: AppTypography.caption.copyWith(letterSpacing: 2)),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatItem({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: AppTypography.headline.copyWith(color: color, fontSize: 20)),
        Text(label, style: AppTypography.caption),
      ],
    );
  }
}

class _ProfileRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary.withValues(alpha: 0.5), size: 18),
          const SizedBox(width: AppSpacing.md),
          Text(label, style: AppTypography.body.copyWith(fontSize: 14, color: AppColors.textSecondary)),
          const Spacer(),
          Text(value, style: AppTypography.mono.copyWith(fontSize: 13, color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  const _MenuItem({required this.icon, required this.label, required this.onTap, this.isDestructive = false});

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? AppColors.error : AppColors.textPrimary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.xs),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: AppSpacing.md),
            Text(label, style: AppTypography.body.copyWith(color: color, fontSize: 15, fontWeight: FontWeight.w500)),
            const Spacer(),
            Icon(Icons.chevron_right, color: AppColors.textSecondary.withValues(alpha: 0.3), size: 18),
          ],
        ),
      ),
    );
  }
}

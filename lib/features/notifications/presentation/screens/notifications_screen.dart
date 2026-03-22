import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../features/auth/providers/user_provider.dart';
import '../../../../features/notifications/providers/notification_provider.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/shimmer_loading.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserId = ref.watch(currentUserIdProvider);

    if (currentUserId == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ShimmerNotificationCard(),
                SizedBox(height: AppSpacing.md),
                ShimmerNotificationCard(),
                SizedBox(height: AppSpacing.md),
                ShimmerNotificationCard(),
              ],
            ),
          ),
        ),
      );
    }

    final notificationsAsync = ref.watch(notificationsProvider(currentUserId));
    final unreadCount = ref.watch(unreadNotificationCountProvider(currentUserId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Notifications', style: AppTypography.display),
                  const Spacer(),
                  if (unreadCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        unreadCount.toString(),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  if (unreadCount > 0) ...[
                    const SizedBox(width: AppSpacing.sm),
                    TextButton(
                      onPressed: () {
                        ref.read(notificationNotifierProvider.notifier).markAllAsRead(currentUserId);
                      },
                      child: Text('Mark all read', style: AppTypography.caption.copyWith(color: AppColors.accent)),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Expanded(
                child: notificationsAsync.when(
                  loading: () => ListView.builder(
                    itemCount: 6,
                    itemBuilder: (context, index) => const Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.md),
                      child: ShimmerNotificationCard(),
                    ),
                  ),
                  error: (e, _) => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: AppColors.error),
                        const SizedBox(height: AppSpacing.md),
                        Text('Failed to load notifications', style: AppTypography.body),
                        TextButton(
                          onPressed: () => ref.invalidate(notificationsProvider(currentUserId)),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                  data: (notifications) {
                    if (notifications.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.xl),
                              decoration: BoxDecoration(
                                color: AppColors.card.withValues(alpha: 0.5),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.notifications_none_rounded,
                                size: 80,
                                color: AppColors.textSecondary.withValues(alpha: 0.2),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            Text(
                              'All caught up!',
                              style: AppTypography.title.copyWith(color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                              child: Text(
                                'You don\'t have any notifications at the moment. We\'ll notify you when something important happens.',
                                style: AppTypography.body.copyWith(color: AppColors.textSecondary),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ).animate().fadeIn(duration: 600.ms).scale(begin: const Offset(0.9, 0.9)),
                      );
                    }

                    return ListView.builder(
                      itemCount: notifications.length,
                      itemBuilder: (context, index) {
                        final notification = notifications[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: _NotificationCard(
                            notification: notification,
                            onTap: () {
                              if (!notification.isRead) {
                                ref.read(notificationNotifierProvider.notifier)
                                    .markAsRead(currentUserId, notification.id);
                              }
                            },
                          ).animate().fadeIn(delay: (50 * index).ms, duration: 300.ms).slideX(begin: 0.1),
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

class _NotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;

  const _NotificationCard({required this.notification, required this.onTap});

  IconData _getIcon() {
    switch (notification.type) {
      case 'new_request':
        return Icons.bloodtype;
      case 'pledge':
        return Icons.favorite;
      case 'verified':
        return Icons.verified;
      case 'rejected':
        return Icons.cancel;
      case 'fulfilled':
        return Icons.check_circle;
      default:
        return Icons.notifications;
    }
  }

  Color _getIconColor() {
    switch (notification.type) {
      case 'new_request':
        return AppColors.accent;
      case 'pledge':
        return AppColors.success;
      case 'verified':
        return AppColors.success;
      case 'rejected':
        return AppColors.error;
      case 'fulfilled':
        return AppColors.success;
      default:
        return AppColors.textSecondary;
    }
  }

  String _getTimeAgo() {
    final now = DateTime.now();
    final diff = now.difference(notification.createdAt);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${(diff.inDays / 7).floor()}w ago';
  }

  @override
  Widget build(BuildContext context) {
    final iconColor = _getIconColor();

    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(_getIcon(), color: iconColor, size: 24),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (!notification.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                        ),
                      if (!notification.isRead) const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          notification.title,
                          style: AppTypography.body.copyWith(
                            fontWeight: notification.isRead ? FontWeight.w400 : FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.body,
                    style: AppTypography.caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _getTimeAgo(),
                    style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

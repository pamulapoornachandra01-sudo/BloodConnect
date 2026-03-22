import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/user_provider.dart';

class NotificationModel {
  final String id;
  final String uid;
  final String title;
  final String body;
  final String type;
  final bool isRead;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.uid,
    required this.title,
    required this.body,
    required this.type,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> data) {
    return NotificationModel(
      id: data['id']?.toString() ?? '',
      uid: data['uid'] ?? '',
      title: data['title'] ?? '',
      body: data['body'] ?? '',
      type: data['type'] ?? '',
      isRead: data['is_read'] ?? data['isRead'] ?? false,
      createdAt: data['created_at'] != null 
          ? DateTime.parse(data['created_at']) 
          : (data['createdAt'] != null ? DateTime.parse(data['createdAt']) : DateTime.now()),
    );
  }
}

Stream<List<NotificationModel>> notificationsStream(String uid, SupabaseClient supabase) {
  return supabase
      .from('notifications')
      .stream(primaryKey: ['id'])
      .eq('uid', uid)
      .order('createdAt')
      .map((data) => data
          .map((item) => NotificationModel.fromJson(item))
          .toList());
}

final notificationsProvider = StreamProvider.family<List<NotificationModel>, String>((ref, uid) {
  final supabase = ref.watch(supabaseProvider);
  return notificationsStream(uid, supabase);
});

final unreadNotificationCountProvider = Provider.family<int, String>((ref, uid) {
  final notifications = ref.watch(notificationsProvider(uid));
  return notifications.when(
    data: (list) => list.where((n) => !n.isRead).length,
    loading: () => 0,
    error: (_, _) => 0,
  );
});

class NotificationNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref ref;

  NotificationNotifier(this.ref) : super(const AsyncValue.data(null));

  Future<void> createNotification({
    required String uid,
    required String title,
    required String body,
    required String type,
  }) async {
    state = const AsyncValue.loading();
    try {
      final supabase = ref.read(supabaseProvider);
      await supabase.from('notifications').insert({
        'uid': uid,
        'title': title,
        'body': body,
        'type': type,
        'isRead': false,
        'createdAt': DateTime.now().toIso8601String(),
      });
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> markAsRead(String uid, String notificationId) async {
    state = const AsyncValue.loading();
    try {
      final supabase = ref.read(supabaseProvider);
      await supabase.from('notifications')
          .update({'isRead': true})
          .match({'id': notificationId, 'uid': uid});
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> markAllAsRead(String uid) async {
    state = const AsyncValue.loading();
    try {
      final supabase = ref.read(supabaseProvider);
      await supabase.from('notifications')
          .update({'isRead': true})
          .match({'uid': uid, 'isRead': false});
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteNotification(String uid, String notificationId) async {
    state = const AsyncValue.loading();
    try {
      final supabase = ref.read(supabaseProvider);
      await supabase.from('notifications')
          .delete()
          .match({'id': notificationId, 'uid': uid});
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final notificationNotifierProvider = StateNotifierProvider<NotificationNotifier, AsyncValue<void>>((ref) {
  return NotificationNotifier(ref);
});


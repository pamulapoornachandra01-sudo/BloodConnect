import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/providers/user_provider.dart';
import '../../features/notifications/providers/notification_provider.dart';

class PushNotificationService {
  final Ref ref;
  
  PushNotificationService(this.ref);

  Future<void> initialize() async {
    // In Supabase, notifications are often handled via Edge Functions + FCM/OneSignal.
    // For now, we will setup token registration logic.
    
    // final token = await getDeviceToken(); 
    // if (token != null) await _saveTokenToUser(token);
  }

  Future<void> subscribeToBloodType(String bloodType) async {
    final supabase = ref.read(supabaseProvider);
    final uid = ref.read(currentUserIdProvider);
    if (uid != null) {
      await supabase.from('subscriptions').upsert({
        'uid': uid,
        'topic': 'blood_$bloodType',
      });
    }
  }

  Future<void> unsubscribeFromBloodType(String bloodType) async {
    final supabase = ref.read(supabaseProvider);
    final uid = ref.read(currentUserIdProvider);
    if (uid != null) {
      await supabase.from('subscriptions').delete().match({
        'uid': uid,
        'topic': 'blood_$bloodType',
      });
    }
  }

  Future<void> sendNotificationToUser({
    required String uid,
    required String title,
    required String body,
    required String type,
  }) async {
    ref.read(notificationNotifierProvider.notifier).createNotification(
      uid: uid,
      title: title,
      body: body,
      type: type,
    );
  }

  Future<void> notifyNearbyDonors({
    required String bloodType,
    required String requestId,
    required String location,
  }) async {
    final supabase = ref.read(supabaseProvider);
    final uid = ref.read(currentUserIdProvider);
    if (uid != null) {
      await supabase.from('subscriptions').upsert({
        'uid': uid,
        'topic': 'request_$requestId',
      });
    }
  }
}

final pushNotificationServiceProvider = Provider<PushNotificationService>((ref) {
  return PushNotificationService(ref);
});


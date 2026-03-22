import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/user_model.dart';
import '../../../core/services/points_service.dart';
import '../repositories/user_repository.dart';

// Low-level providers
final supabaseProvider = Provider<SupabaseClient>((ref) => Supabase.instance.client);
final goTrueAuthProvider = Provider<GoTrueClient>((ref) => ref.watch(supabaseProvider).auth);

// State-based providers
final currentUserIdProvider = Provider<String?>((ref) => ref.watch(goTrueAuthProvider).currentUser?.id);

final currentUserRoleProvider = Provider<AppRole?>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return null;
  final userAsync = ref.watch(userStreamProvider(uid));
  return userAsync.valueOrNull?.role;
});

final userStreamProvider = StreamProvider.family<UserModel?, String>((ref, uid) {
  return ref.watch(userRepositoryProvider).watchUser(uid);
});

final pendingVerificationsProvider = FutureProvider<List<UserModel>>((ref) async {
  return ref.watch(userRepositoryProvider).getUsersWithStatus(['pending', 'inReview']);
});

final allUsersProvider = FutureProvider<List<UserModel>>((ref) async {
  final supabase = ref.watch(supabaseProvider);
  // Optimization: Don't fetch ALL users at once as the app grows
  final response = await supabase.from('users').select().limit(50).order('created_at', ascending: false);
  return (response as List).map((data) => UserModel.fromJson(data)).toList();
});

final signedUrlProvider = FutureProvider.family<String, String>((ref, path) async {
  final supabase = ref.watch(supabaseProvider);
  // Get a signed URL valid for 10 minutes
  final response = await supabase.storage.from('verification').createSignedUrl(path, 600);
  return response;
});

final statsAggregateProvider = FutureProvider<AdminStats>((ref) async {
  final supabase = ref.watch(supabaseProvider);
  
  try {
    // Optimization: Call the RPC to get all counts in a single network trip
    final response = await supabase.rpc('get_admin_stats_v2');
    
    return AdminStats(
      totalUsers: response['totalUsers'] ?? 0,
      pendingVerifications: response['pendingVerifications'] ?? 0,
      verifiedUsers: response['verifiedUsers'] ?? 0,
      activeDonors: response['activeDonors'] ?? 0,
    );
  } catch (e) {
    // Fallback or rethrow
    throw Exception('Failed to fetch admin stats: $e');
  }
});

// The refined "Lean" Notifier
class UserNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  final Ref ref;
  final String uid;
  final UserRepository _repository;

  UserNotifier(this.ref, this.uid) 
    : _repository = ref.read(userRepositoryProvider),
      super(const AsyncValue.loading()) {
    _init();
  }

  void _init() {
    ref.listen(userStreamProvider(uid), (previous, next) {
      state = next;
    });
  }

  Future<void> submitVerification({
    required String name,
    required String bloodType,
    required File idImage,
    required File selfieImage,
  }) async {
    state = const AsyncValue.loading();
    try {
      final supabase = ref.read(supabaseProvider);

      // 1. Upload ID Image
      final idPath = 'verification/$uid/id_card.jpg';
      await supabase.storage.from('verification').upload(
        idPath, 
        idImage,
        fileOptions: const FileOptions(upsert: true),
      );

      // 2. Upload Selfie Image
      final selfiePath = 'verification/$uid/selfie.jpg';
      await supabase.storage.from('verification').upload(
        selfiePath, 
        selfieImage,
        fileOptions: const FileOptions(upsert: true),
      );

      // 3. Update User Document via Repository
      await _repository.updateUser(uid, {
        'name': name,
        'blood_type': bloodType,
        'verification_status': 'inReview',
        'id_card_url': idPath, // Store path instead of public URL
        'selfie_url': selfiePath, 
      });
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> updateVerificationStatus(String status, {String? rejectionReason}) async {
    try {
      final updateData = <String, dynamic>{
        'verification_status': status,
      };
      if (rejectionReason != null) {
        updateData['rejection_reason'] = rejectionReason;
      }

      await _repository.updateUser(uid, updateData);

      // Award points if verified for the first time
      if (status == 'verified') {
        final currentUser = state.value;
        if (currentUser != null && currentUser.points == 0) {
          await ref.read(pointsServiceProvider).awardPoints(
            uid: uid, 
            amount: 50, 
            reason: 'Verification Bonus',
          );
        }
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggleBan(bool isBanned) async {
    await _repository.updateUser(uid, {'is_banned': isBanned});
  }

  Future<void> updateUser({
    String? name,
    String? bloodType,
    bool? isAvailable,
    String? photoUrl,
  }) async {
    try {
      final updateData = <String, dynamic>{};
      if (name != null) updateData['name'] = name;
      if (bloodType != null) updateData['blood_type'] = bloodType;
      if (isAvailable != null) updateData['is_available'] = isAvailable;
      if (photoUrl != null) updateData['photo_url'] = photoUrl;

      if (updateData.isNotEmpty) {
        await _repository.updateUser(uid, updateData);
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final userNotifierProvider = StateNotifierProvider.family<UserNotifier, AsyncValue<UserModel?>, String>((ref, uid) {
  return UserNotifier(ref, uid);
});

// Statistics
final adminStatsProvider = FutureProvider<AdminStats>((ref) async {
  return ref.watch(statsAggregateProvider.future);
});

class AdminStats {
  final int totalUsers;
  final int pendingVerifications;
  final int verifiedUsers;
  final int activeDonors;

  AdminStats({
    required this.totalUsers,
    required this.pendingVerifications,
    required this.verifiedUsers,
    required this.activeDonors,
  });
}


import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/user_model.dart';

class UserRepository {
  final SupabaseClient _supabase;

  UserRepository(this._supabase);

  Stream<UserModel?> watchUser(String uid) {
    return _supabase
        .from('users')
        .stream(primaryKey: ['uid'])
        .eq('uid', uid)
        .map((data) {
          if (data.isEmpty) return null;
          return UserModel.fromJson(data.first);
        });
  }

  Future<UserModel?> getUser(String uid) async {
    final response = await _supabase
        .from('users')
        .select()
        .eq('uid', uid)
        .maybeSingle();
    
    if (response != null) {
      return UserModel.fromJson(response);
    }
    return null;
  }

  Future<void> createUser(UserModel user) async {
    try {
      await _supabase.from('users').insert(user.toJson());
    } catch (e) {
      throw Exception('Failed to create user: $e');
    }
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    try {
      await _supabase.from('users').update({
        ...data,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('uid', uid);
    } catch (e) {
      throw Exception('Failed to update user: $e');
    }
  }

  Future<List<UserModel>> getUsersWithStatus(List<String> statuses) async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .inFilter('verification_status', statuses);
      
      return (response as List).map((data) => UserModel.fromJson(data)).toList();
    } catch (e) {
      throw Exception('Failed to fetch users: $e');
    }
  }
}

final userRepositoryProvider = Provider<UserRepository>((ref) {
  final supabase = Supabase.instance.client;
  return UserRepository(supabase);
});


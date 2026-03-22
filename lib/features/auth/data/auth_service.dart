import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

class AuthService {
  final _supabase = Supabase.instance.client;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Email/Password Methods
  Future<User?> signUpWithEmail(String email, String password, String name) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': name},
      );
      
      final user = response.user;
      if (user != null) {
        await _storage.write(key: 'uid', value: user.id);
      }
      return user;
    } on AuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('An unexpected error occurred during signup');
    }
  }

  Future<User?> signInWithEmail(String email, String password) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      
      final user = response.user;
      if (user != null) {
        await _storage.write(key: 'uid', value: user.id);
      }
      return user;
    } on AuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('An unexpected error occurred during signin');
    }
  }

  // Email Verification Methods (Supabase handles this differently, often automatic or via deep links)
  Future<void> sendEmailVerification() async {
    final user = _supabase.auth.currentUser;
    if (user != null && user.emailConfirmedAt == null) {
      await _supabase.auth.resend(type: OtpType.signup, email: user.email);
    } else if (user == null) {
      throw Exception('No user logged in to verify');
    }
  }

  Future<bool> checkEmailVerified() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return false;
    // Refresh session to get latest user data
    final response = await _supabase.auth.refreshSession();
    return response.user?.emailConfirmedAt != null;
  }

  Future<User?> getCurrentUser() async {
    return _supabase.auth.currentUser;
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
    await _storage.delete(key: 'uid');
  }

  Future<String?> getStoredUid() async {
    return _storage.read(key: 'uid');
  }
}

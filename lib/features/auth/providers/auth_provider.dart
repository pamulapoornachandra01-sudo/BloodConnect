import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

// demoModeProvider removed as we're standardizing on email/password auth

class AuthState {
  final User? user;
  final bool isLoading;
  final String? error;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.error,
  });

  AuthState copyWith({
    User? user,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final _supabase = Supabase.instance.client;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  AuthNotifier() : super(const AuthState()) {
    _checkCurrentUser();
  }

  Future<void> _checkCurrentUser() async {
    state = state.copyWith(isLoading: true);
    final user = _supabase.auth.currentUser;
    if (user != null) {
      await _storage.write(key: 'uid', value: user.id);
    }
    state = state.copyWith(user: user, isLoading: false);
  }

   Future<User?> signUpWithEmail(String email, String password, String name) async {
     state = state.copyWith(isLoading: true, error: null);
     try {
       final response = await _supabase.auth.signUp(
         email: email,
         password: password,
         data: {'full_name': name},
       );

       final user = response.user;
       if (user != null) {
         await _storage.write(key: 'uid', value: user.id);
         
         // Create initial user profile in users table
         final supabase = Supabase.instance.client;
         await supabase.from('users').insert({
           'uid': user.id,
           'email': email,
           'name': name,
           'role': 'donor', // Default role, will be updated in role selection
           'is_banned': false,
           'verification_status': 'pending',
           'created_at': DateTime.now().toIso8601String(),
           'updated_at': DateTime.now().toIso8601String(),
         });
       }
       state = state.copyWith(isLoading: false);
       return user;
     } on AuthException catch (e) {
       state = state.copyWith(isLoading: false, error: e.message);
       return null;
     } catch (e) {
       state = state.copyWith(isLoading: false, error: 'An unexpected error occurred during signup');
       return null;
     }
   }

  Future<User?> signInWithEmail(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = response.user;
      if (user != null) {
        await _storage.write(key: 'uid', value: user.id);
      }
      state = state.copyWith(isLoading: false);
      return user;
    } on AuthException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      return null;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'An unexpected error occurred during signin');
      return null;
    }
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
    await _storage.delete(key: 'uid');
    state = const AuthState();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  Future<void> refreshUser() async {
    final response = await _supabase.auth.refreshSession();
    if (response.user != null) {
      state = state.copyWith(user: response.user);
    }
  }

  Future<bool> checkEmailVerificationStatus() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return false;
    // Refresh session to get latest user data
    final response = await _supabase.auth.refreshSession();
    return response.user?.emailConfirmedAt != null;
  }

  Future<User?> getCurrentUser() async {
    return _supabase.auth.currentUser;
  }

  Future<void> sendEmailVerification() async {
    final user = _supabase.auth.currentUser;
    if (user != null && user.emailConfirmedAt == null) {
      await _supabase.auth.resend(type: OtpType.signup, email: user.email);
    } else if (user == null) {
      throw Exception('No user logged in to verify');
    }
  }
}

final currentUserProvider = StreamProvider<User?>((ref) {
  return Supabase.instance.client.auth.onAuthStateChange.map((event) => event.session?.user);
});

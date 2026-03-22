import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/providers/user_provider.dart';

class PointsService {
  final SupabaseClient _supabase;

  PointsService(this._supabase);

  /// Awards points to a user and updates their rank if necessary
  Future<void> awardPoints({
    required String uid,
    required int amount,
    required String reason,
  }) async {
    // In Supabase, we can use a simple RPC or sequential calls.
    // To maintain "transactional" integrity in a simple way:
    
    final userResponse = await _supabase
        .from('users')
        .select('points')
        .eq('uid', uid)
        .single();
    
    final currentPoints = userResponse['points'] as int? ?? 0;
    final newPoints = currentPoints + amount;
    final newRank = _calculateRank(newPoints);

    await _supabase.from('users').update({
      'points': newPoints,
      'donor_rank': newRank,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('uid', uid);

    // Log the point transaction for audit
    await _supabase.from('points_history').insert({
      'user_id': uid,
      'amount': amount,
      'reason': reason,
      'awarded_at': DateTime.now().toIso8601String(),
    });
  }

  String _calculateRank(int points) {
    if (points >= 1000) return 'Legendary Donor';
    if (points >= 500) return 'Elite Donor';
    if (points >= 250) return 'Champion';
    if (points >= 100) return 'ProDonor';
    return 'Novice';
  }
}

final pointsServiceProvider = Provider<PointsService>((ref) {
  final supabase = ref.watch(supabaseProvider);
  return PointsService(supabase);
});


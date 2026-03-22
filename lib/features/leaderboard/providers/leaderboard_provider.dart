import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/user_provider.dart';

class LeaderboardEntry {
  final String uid;
  final String name;
  final String bloodType;
  final int donationCount;
  final int rank;

  LeaderboardEntry({
    required this.uid,
    required this.name,
    required this.bloodType,
    required this.donationCount,
    required this.rank,
  });
}

final leaderboardProvider = FutureProvider<List<LeaderboardEntry>>((ref) async {
  final supabase = ref.watch(supabaseProvider);
  
  // Directly query users sorted by points - production-ready and performant
  final response = await supabase.from('users')
      .select()
      .eq('role', 'donor')
      .order('points', ascending: false)
      .limit(50);

  final List<dynamic> data = response as List<dynamic>;

  final List<LeaderboardEntry> leaderboard = [];
  for (int i = 0; i < data.length; i++) {
    final userData = data[i];
    
    leaderboard.add(LeaderboardEntry(
      uid: userData['uid'] ?? '',
      name: userData['name'] ?? 'Anonymous',
      bloodType: userData['blood_type'] ?? 'N/A',
      donationCount: userData['points'] ?? 0, // Using points as the display metric
      rank: i + 1,
    ));
  }

  return leaderboard;
});

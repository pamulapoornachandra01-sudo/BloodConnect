import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/donation_history_model.dart';

Stream<List<DonationHistoryModel>> donationHistoryStream(String donorId, SupabaseClient supabase) {
  return supabase.from('donation_history')
      .stream(primaryKey: ['id'])
      .eq('donor_id', donorId)
      .order('created_at', ascending: false)
      .map((data) => data
          .map((item) => DonationHistoryModel.fromSupabase(item))
          .toList());
}

final donationHistoryProvider = StreamProvider.family<List<DonationHistoryModel>, String>((ref, donorId) {
  final supabase = Supabase.instance.client;
  return donationHistoryStream(donorId, supabase);
});

final donorStatsProvider = FutureProvider.family<DonorStats, String>((ref, donorId) async {
  final supabase = Supabase.instance.client;
  
  final response = await supabase.from('donation_history')
      .select()
      .eq('donor_id', donorId)
      .eq('status', 'completed');

  final List<dynamic> data = response as List<dynamic>;

  return DonorStats(
    totalDonations: data.length,
    totalUnits: data.fold(0, (sum, item) => sum + (item['units'] as int? ?? 0)),
    livesSaved: data.length * 3,
  );
});

class DonorStats {
  final int totalDonations;
  final int totalUnits;
  final int livesSaved;

  DonorStats({
    required this.totalDonations,
    required this.totalUnits,
    required this.livesSaved,
  });
}

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/services/blood_request_model.dart';

Stream<List<BloodRequestModel>> bloodRequestsStream(SupabaseClient supabase, {int limit = 20}) {
  return supabase.from('blood_requests')
      .stream(primaryKey: ['id'])
      .order('created_at', ascending: false)
      .limit(limit)
      .map((data) => data
          .map((item) => BloodRequestModel.fromSupabase(item))
          .toList());
}

final bloodRequestsProvider = StreamProvider.family<List<BloodRequestModel>, int>((ref, limit) {
  final supabase = Supabase.instance.client;
  return bloodRequestsStream(supabase, limit: limit);
});

Stream<List<BloodRequestModel>> myRequestsStream(String receiverId, SupabaseClient supabase) {
  return supabase.from('blood_requests')
      .stream(primaryKey: ['id'])
      .eq('receiver_id', receiverId)
      .order('created_at', ascending: false)
      .map((data) => data
          .map((item) => BloodRequestModel.fromSupabase(item))
          .toList());
}

final myRequestsProvider = StreamProvider.family<List<BloodRequestModel>, String>((ref, receiverId) {
  final supabase = Supabase.instance.client;
  return myRequestsStream(receiverId, supabase);
});

Stream<List<BloodRequestModel>> compatibleRequestsStream(String bloodType, SupabaseClient supabase) {
  final compatibleTypes = _getCompatibleBloodTypes(bloodType);
  return supabase.from('blood_requests')
      .stream(primaryKey: ['id'])
      .eq('status', 'open')
      .order('created_at', ascending: false)
      .map((data) => data
          .map((item) => BloodRequestModel.fromSupabase(item))
          .where((item) => compatibleTypes.contains(item.bloodType))
          .toList());
}

final compatibleRequestsProvider = StreamProvider.family<List<BloodRequestModel>, String>((ref, bloodType) {
  final supabase = Supabase.instance.client;
  return compatibleRequestsStream(bloodType, supabase);
});

List<String> _getCompatibleBloodTypes(String bloodType) {
  final compatibilityMap = {
    'A+': ['A+', 'A-', 'AB+', 'AB-'],
    'A-': ['A-', 'AB-'],
    'B+': ['B+', 'B-', 'AB+', 'AB-'],
    'B-': ['B-', 'AB-'],
    'O+': ['O+', 'A+', 'B+', 'AB+'],
    'O-': ['O-', 'O+', 'A-', 'A+', 'B-', 'B+', 'AB-', 'AB+'],
    'AB+': ['AB+', 'AB-'],
    'AB-': ['AB-'],
  };
  return compatibilityMap[bloodType] ?? [bloodType];
}

class BloodRequestNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref ref;
  final _supabase = Supabase.instance.client;

  BloodRequestNotifier(this.ref) : super(const AsyncValue.data(null));

  Future<String?> createRequest({
    required String receiverId,
    required String receiverName,
    required String bloodType,
    required int unitsNeeded,
    required String location,
    required String hospitalName,
    required String contactPhone,
    required String urgency,
  }) async {
    state = const AsyncValue.loading();
    try {
      final uid = _supabase.auth.currentUser?.id;
      if (uid == null) throw Exception('User not authenticated');

      final response = await _supabase.from('blood_requests').insert({
        'receiver_id': uid, // Security: Always use authenticated UID
        'receiver_name': receiverName,
        'blood_type': bloodType,
        'units_needed': unitsNeeded,
        'location': location,
        'hospital_name': hospitalName,
        'contact_phone': contactPhone,
        'urgency': urgency,
        'status': 'open',
        'pledged_donors': <String>[],
        'created_at': DateTime.now().toIso8601String(),
        'request_id': 'REQ-${DateTime.now().millisecondsSinceEpoch}',
      }).select().single();
      
      state = const AsyncValue.data(null);
      return response['id'].toString();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  Future<bool> pledgeToRequest(String requestId, String donorId) async {
    state = const AsyncValue.loading();
    try {
      await _supabase.rpc('pledge_to_request', params: {
        'p_request_id': requestId,
      });
      
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> unpledgeFromRequest(String requestId, String donorId) async {
    state = const AsyncValue.loading();
    try {
      await _supabase.rpc('unpledge_from_request', params: {
        'p_request_id': requestId,
      });
      
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> markAsFulfilled(String requestId) async {
    state = const AsyncValue.loading();
    try {
      await _supabase.from('blood_requests').update({
        'status': 'fulfilled',
      }).eq('id', requestId);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> deleteRequest(String requestId) async {
    state = const AsyncValue.loading();
    try {
      await _supabase.from('blood_requests').delete().eq('id', requestId);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

final singleBloodRequestProvider = StreamProvider.family<BloodRequestModel, String>((ref, id) {
  final supabase = Supabase.instance.client;
  return supabase
      .from('blood_requests')
      .stream(primaryKey: ['id'])
      .eq('id', id)
      .limit(1)
      .map((data) {
        if (data.isEmpty) throw Exception('Request not found');
        return BloodRequestModel.fromSupabase(data.first);
      });
});

final bloodRequestNotifierProvider = StateNotifierProvider<BloodRequestNotifier, AsyncValue<void>>((ref) {
  return BloodRequestNotifier(ref);
});

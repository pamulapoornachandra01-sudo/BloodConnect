import 'package:equatable/equatable.dart';

enum DonationStatus { pledged, completed, cancelled }

class DonationHistoryModel extends Equatable {
  final String id;
  final String donorId;
  final String donorName;
  final String receiverId;
  final String receiverName;
  final String bloodType;
  final int units;
  final String hospitalName;
  final String location;
  final DonationStatus status;
  final DateTime createdAt;
  final DateTime? completedAt;

  const DonationHistoryModel({
    required this.id,
    required this.donorId,
    required this.donorName,
    required this.receiverId,
    required this.receiverName,
    required this.bloodType,
    required this.units,
    required this.hospitalName,
    required this.location,
    required this.status,
    required this.createdAt,
    this.completedAt,
  });

  factory DonationHistoryModel.fromSupabase(Map<String, dynamic> data) {
    return DonationHistoryModel(
      id: data['id']?.toString() ?? '',
      donorId: data['donor_id'] ?? '',
      donorName: data['donor_name'] ?? '',
      receiverId: data['receiver_id'] ?? '',
      receiverName: data['receiver_name'] ?? '',
      bloodType: data['blood_type'] ?? '',
      units: data['units'] ?? 1,
      hospitalName: data['hospital_name'] ?? '',
      location: data['location'] ?? '',
      status: _statusFromString(data['status']),
      createdAt: data['created_at'] != null ? DateTime.parse(data['created_at']) : DateTime.now(),
      completedAt: data['completed_at'] != null ? DateTime.parse(data['completed_at']) : null,
    );
  }

  Map<String, dynamic> toSupabase() {
    return {
      'donor_id': donorId,
      'donor_name': donorName,
      'receiver_id': receiverId,
      'receiver_name': receiverName,
      'blood_type': bloodType,
      'units': units,
      'hospital_name': hospitalName,
      'location': location,
      'status': status.name,
      'created_at': createdAt.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
    };
  }

  static DonationStatus _statusFromString(String? status) {
    switch (status) {
      case 'pledged': return DonationStatus.pledged;
      case 'completed': return DonationStatus.completed;
      case 'cancelled': return DonationStatus.cancelled;
      default: return DonationStatus.pledged;
    }
  }

  @override
  List<Object?> get props => [id, donorId, receiverId, bloodType, units, status, createdAt];
}

import 'package:equatable/equatable.dart';

enum RequestStatus { open, fulfilled, expired }
enum Urgency { normal, urgent }

class BloodRequestModel extends Equatable {
  final String id;
  final String receiverId;
  final String receiverName;
  final String bloodType;
  final int unitsNeeded;
  final String location;
  final String hospitalName;
  final String contactPhone;
  final Urgency urgency;
  final RequestStatus status;
  final List<String> pledgedDonors;
  final DateTime createdAt;

  const BloodRequestModel({
    required this.id,
    required this.receiverId,
    required this.receiverName,
    required this.bloodType,
    required this.unitsNeeded,
    required this.location,
    required this.hospitalName,
    required this.contactPhone,
    required this.urgency,
    required this.status,
    required this.pledgedDonors,
    required this.createdAt,
  });

  factory BloodRequestModel.fromSupabase(Map<String, dynamic> data) {
    return BloodRequestModel(
      id: data['id']?.toString() ?? '',
      receiverId: data['receiver_id'] ?? '',
      receiverName: data['receiver_name'] ?? '',
      bloodType: data['blood_type'] ?? '',
      unitsNeeded: data['units_needed'] ?? 1,
      location: data['location'] ?? '',
      hospitalName: data['hospital_name'] ?? '',
      contactPhone: data['contact_phone'] ?? '',
      urgency: data['urgency'] == 'urgent' ? Urgency.urgent : Urgency.normal,
      status: _statusFromString(data['status']),
      pledgedDonors: List<String>.from(data['pledged_donors'] ?? []),
      createdAt: data['created_at'] != null ? DateTime.parse(data['created_at']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toSupabase() {
    return {
      'receiver_id': receiverId,
      'receiver_name': receiverName,
      'blood_type': bloodType,
      'units_needed': unitsNeeded,
      'location': location,
      'hospital_name': hospitalName,
      'contact_phone': contactPhone,
      'urgency': urgency.name,
      'status': status.name,
      'pledged_donors': pledgedDonors,
      'created_at': createdAt.toIso8601String(),
    };
  }

  static RequestStatus _statusFromString(String? status) {
    switch (status) {
      case 'open': return RequestStatus.open;
      case 'fulfilled': return RequestStatus.fulfilled;
      case 'expired': return RequestStatus.expired;
      default: return RequestStatus.open;
    }
  }

  bool get isUrgent => urgency == Urgency.urgent;
  bool get isOpen => status == RequestStatus.open;
  int get pledgeCount => pledgedDonors.length;

  @override
  List<Object?> get props => [id, receiverId, receiverName, bloodType, unitsNeeded, location, hospitalName, contactPhone, urgency, status, pledgedDonors, createdAt];
}

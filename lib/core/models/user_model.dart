import 'package:equatable/equatable.dart';

enum AppRole { donor, receiver, verifier, admin, superAdmin }

enum VerificationStatus { pending, inReview, verified, rejected }

class UserModel extends Equatable {
  final String uid;
  final String email;
  final String? phone;
  final String? name;
  final AppRole role;
  final String? bloodType;
  final bool isAvailable;
  final bool isBanned;
  final VerificationStatus verificationStatus;
  final String? rejectionReason;
  final String? idCardUrl;
  final String? selfieUrl;
  final String? photoUrl;
  final int points;
  final String? donorRank;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? avatarUrl;
  final String? location;
  final int? age;
  final DateTime? lastDonationDate;
  final DateTime? verifiedAt;
  final String? verifiedBy;

    const UserModel({
      required this.uid,
      required this.email,
      this.phone,
      this.name,
      required this.role,
      this.bloodType,
      this.isAvailable = false,
      this.isBanned = false,
      this.verificationStatus = VerificationStatus.pending,
      this.rejectionReason,
      this.idCardUrl,
      this.selfieUrl,
      this.photoUrl,
      this.points = 0,
      this.donorRank = 'Novice',
      this.avatarUrl,
      this.location,
      this.age,
      this.lastDonationDate,
      this.verifiedAt,
      this.verifiedBy,
      required this.createdAt,
      required this.updatedAt,
    });

    factory UserModel.fromJson(Map<String, dynamic> data) {
      return UserModel(
        uid: data['uid'] ?? '',
        email: data['email'] ?? '',
        phone: data['phone'],
        name: data['name'],
        role: _roleFromString(data['role']),
        bloodType: data['blood_type'],
        isAvailable: data['is_available'] ?? false,
        isBanned: data['is_banned'] ?? false,
        verificationStatus: _statusFromString(data['verification_status']),
        rejectionReason: data['rejection_reason'],
        idCardUrl: data['id_card_url'],
        selfieUrl: data['selfie_url'],
        photoUrl: data['photo_url'],
        points: data['points'] ?? 0,
        donorRank: data['donor_rank'] ?? 'Novice',
        avatarUrl: data['avatar_url'],
        location: data['location'],
        age: data['age'] != null ? int.parse(data['age'].toString()) : null,
        lastDonationDate: data['last_donation_date'] != null 
            ? DateTime.parse(data['last_donation_date']) 
            : null,
        verifiedAt: data['verified_at'] != null 
            ? DateTime.parse(data['verified_at']) 
            : null,
        verifiedBy: data['verified_by'],
        createdAt: data['created_at'] != null 
            ? DateTime.parse(data['created_at']) 
            : DateTime.now(),
        updatedAt: data['updated_at'] != null 
            ? DateTime.parse(data['updated_at']) 
            : DateTime.now(),
      );
    }

    Map<String, dynamic> toJson() {
      return {
        'uid': uid,
        'email': email,
        'phone': phone,
        'name': name,
        'role': role.name,
        'blood_type': bloodType,
        'is_available': isAvailable,
        'is_banned': isBanned,
        'verification_status': verificationStatus.name,
        'rejection_reason': rejectionReason,
        'id_card_url': idCardUrl,
        'selfie_url': selfieUrl,
        'photo_url': photoUrl,
        'points': points,
        'donor_rank': donorRank,
        'avatar_url': avatarUrl,
        'location': location,
        'age': age,
        'last_donation_date': lastDonationDate?.toIso8601String(),
        'verified_at': verifiedAt?.toIso8601String(),
        'verified_by': verifiedBy,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };
    }


  static AppRole _roleFromString(String? role) {
    switch (role) {
      case 'donor': return AppRole.donor;
      case 'receiver': return AppRole.receiver;
      case 'verifier': return AppRole.verifier;
      case 'admin': return AppRole.admin;
      case 'superAdmin': return AppRole.superAdmin;
      default: return AppRole.donor;
    }
  }

  static VerificationStatus _statusFromString(String? status) {
    switch (status) {
      case 'pending': return VerificationStatus.pending;
      case 'inReview': return VerificationStatus.inReview;
      case 'verified': return VerificationStatus.verified;
      case 'rejected': return VerificationStatus.rejected;
      default: return VerificationStatus.pending;
    }
  }

  bool get isVerified => verificationStatus == VerificationStatus.verified;
  bool get canAccessApp => !isBanned && isVerified;

   @override
   List<Object?> get props => [
     uid, email, phone, name, role, bloodType, isAvailable, isBanned, 
     verificationStatus, rejectionReason, idCardUrl, selfieUrl, photoUrl,
     points, donorRank, avatarUrl, location, age, lastDonationDate,
     verifiedAt, verifiedBy,
     createdAt, updatedAt
   ];
}


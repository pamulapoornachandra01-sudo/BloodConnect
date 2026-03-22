import '../core/models/user_model.dart';

class RbacService {
  RbacService._();

  static bool canViewBloodRequests(AppRole role) {
    return role == AppRole.donor || 
           role == AppRole.receiver ||
           role == AppRole.admin ||
           role == AppRole.superAdmin;
  }

  static bool canPostBloodRequest(AppRole role) {
    return role == AppRole.receiver;
  }

  static bool canPledgeBlood(AppRole role) {
    return role == AppRole.donor;
  }

  static bool canViewAllUsers(AppRole role) {
    return role == AppRole.admin || 
           role == AppRole.superAdmin ||
           role == AppRole.verifier;
  }

  static bool canBanUser(AppRole role) {
    return role == AppRole.admin || role == AppRole.superAdmin;
  }

  static bool canVerifyUsers(AppRole role) {
    return role == AppRole.verifier || 
           role == AppRole.admin || 
           role == AppRole.superAdmin;
  }

  static bool canManageRequests(AppRole role) {
    return role == AppRole.admin || 
           role == AppRole.superAdmin ||
           role == AppRole.receiver;
  }

  static bool canToggleAvailability(AppRole role) {
    return role == AppRole.donor;
  }

  static bool canAccessDashboard(AppRole role) {
    return true;
  }

  static bool canViewAdminStats(AppRole role) {
    return role == AppRole.admin || role == AppRole.superAdmin;
  }

  static void checkRole(AppRole? role, List<AppRole> allowedRoles) {
    if (role == null || !allowedRoles.contains(role)) {
      throw PermissionException('Unauthorized access: This role does not have the required permissions.');
    }
  }

  static String getHomeRoute(AppRole role) {
    switch (role) {
      case AppRole.donor:
        return '/donor-dashboard';
      case AppRole.receiver:
        return '/receiver-dashboard';
      case AppRole.admin:
      case AppRole.superAdmin:
        return '/admin-dashboard';
      case AppRole.verifier:
        return '/verifier-dashboard';
    }
  }

  static String getDashboardRoute(AppRole role) {
    return getHomeRoute(role);
  }
}

class PermissionException implements Exception {
  final String message;
  PermissionException(this.message);
  
  @override
  String toString() => 'PermissionException: $message';
}

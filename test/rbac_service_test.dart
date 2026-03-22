import 'package:flutter_test/flutter_test.dart';
import 'package:blood_connect/core/models/user_model.dart';
import 'package:blood_connect/rbac/rbac_service.dart';

void main() {
  group('RbacService', () {
    group('canViewBloodRequests', () {
      test('allows donors, receivers, admins to view', () {
        expect(RbacService.canViewBloodRequests(AppRole.donor), true);
        expect(RbacService.canViewBloodRequests(AppRole.receiver), true);
        expect(RbacService.canViewBloodRequests(AppRole.admin), true);
        expect(RbacService.canViewBloodRequests(AppRole.superAdmin), true);
      });

      test('does not allow verifiers to view', () {
        expect(RbacService.canViewBloodRequests(AppRole.verifier), false);
      });
    });

    group('canPostBloodRequest', () {
      test('only allows receivers to post', () {
        expect(RbacService.canPostBloodRequest(AppRole.receiver), true);
        expect(RbacService.canPostBloodRequest(AppRole.donor), false);
        expect(RbacService.canPostBloodRequest(AppRole.admin), false);
        expect(RbacService.canPostBloodRequest(AppRole.verifier), false);
      });
    });

    group('canPledgeBlood', () {
      test('only allows donors to pledge', () {
        expect(RbacService.canPledgeBlood(AppRole.donor), true);
        expect(RbacService.canPledgeBlood(AppRole.receiver), false);
        expect(RbacService.canPledgeBlood(AppRole.admin), false);
      });
    });

    group('canViewAllUsers', () {
      test('allows admins and verifiers to view all users', () {
        expect(RbacService.canViewAllUsers(AppRole.admin), true);
        expect(RbacService.canViewAllUsers(AppRole.superAdmin), true);
        expect(RbacService.canViewAllUsers(AppRole.verifier), true);
      });

      test('does not allow donors and receivers to view all users', () {
        expect(RbacService.canViewAllUsers(AppRole.donor), false);
        expect(RbacService.canViewAllUsers(AppRole.receiver), false);
      });
    });

    group('canBanUser', () {
      test('only allows admins to ban users', () {
        expect(RbacService.canBanUser(AppRole.admin), true);
        expect(RbacService.canBanUser(AppRole.superAdmin), true);
        expect(RbacService.canBanUser(AppRole.donor), false);
        expect(RbacService.canBanUser(AppRole.receiver), false);
        expect(RbacService.canBanUser(AppRole.verifier), false);
      });
    });

    group('canVerifyUsers', () {
      test('allows verifiers and admins to verify users', () {
        expect(RbacService.canVerifyUsers(AppRole.verifier), true);
        expect(RbacService.canVerifyUsers(AppRole.admin), true);
        expect(RbacService.canVerifyUsers(AppRole.superAdmin), true);
      });

      test('does not allow donors and receivers to verify users', () {
        expect(RbacService.canVerifyUsers(AppRole.donor), false);
        expect(RbacService.canVerifyUsers(AppRole.receiver), false);
      });
    });

    group('canToggleAvailability', () {
      test('only allows donors to toggle availability', () {
        expect(RbacService.canToggleAvailability(AppRole.donor), true);
        expect(RbacService.canToggleAvailability(AppRole.receiver), false);
        expect(RbacService.canToggleAvailability(AppRole.admin), false);
      });
    });

    group('canViewAdminStats', () {
      test('only allows admins to view admin stats', () {
        expect(RbacService.canViewAdminStats(AppRole.admin), true);
        expect(RbacService.canViewAdminStats(AppRole.superAdmin), true);
        expect(RbacService.canViewAdminStats(AppRole.donor), false);
        expect(RbacService.canViewAdminStats(AppRole.receiver), false);
        expect(RbacService.canViewAdminStats(AppRole.verifier), false);
      });
    });

    group('getDashboardRoute', () {
      test('returns correct dashboard for each role', () {
        expect(RbacService.getDashboardRoute(AppRole.donor), '/donor-dashboard');
        expect(RbacService.getDashboardRoute(AppRole.receiver), '/receiver-dashboard');
        expect(RbacService.getDashboardRoute(AppRole.admin), '/admin-dashboard');
        expect(RbacService.getDashboardRoute(AppRole.superAdmin), '/admin-dashboard');
        expect(RbacService.getDashboardRoute(AppRole.verifier), '/verifier-dashboard');
      });
    });
  });
}

import 'package:aidbridge/app/router/app_permissions.dart';
import 'package:aidbridge/core/models/app_user.dart';

bool roleCanAccessPath(UserRole role, String location) {
  // Use permissions for more granular control
  if (location.startsWith('/users')) {
    return RolePermissions.hasPermission(role, AppPermission.viewUsers);
  }

  if (location.startsWith('/responders/assign')) {
    return RolePermissions.hasPermission(role, AppPermission.assignResponder);
  }

  if (location.startsWith('/alerts/new') ||
      (location.startsWith('/alerts/') && location.endsWith('/edit'))) {
    return RolePermissions.hasPermission(role, AppPermission.createAlert) ||
        RolePermissions.hasPermission(role, AppPermission.editAlert);
  }

  if (location.startsWith('/shelters/new') ||
      (location.startsWith('/shelters/') && location.endsWith('/edit'))) {
    return RolePermissions.hasPermission(role, AppPermission.createShelter) ||
        RolePermissions.hasPermission(role, AppPermission.editShelter);
  }

  if (location.startsWith('/incidents/new')) {
    return RolePermissions.hasPermission(role, AppPermission.createIncident);
  }

  if (location.startsWith('/incidents/') && location.endsWith('/edit')) {
    return RolePermissions.hasPermission(role, AppPermission.editIncident);
  }

  if (location.startsWith('/sos')) {
    return RolePermissions.hasPermission(role, AppPermission.viewSos);
  }

  if (location.startsWith('/contacts')) {
    return RolePermissions.hasPermission(role, AppPermission.viewContacts);
  }

  if (location.startsWith('/checklist')) {
    return RolePermissions.hasPermission(role, AppPermission.viewChecklist);
  }

  if (location.startsWith('/responders')) {
    return RolePermissions.hasPermission(role, AppPermission.viewResponders);
  }

  if (location.startsWith('/history')) {
    return RolePermissions.hasPermission(role, AppPermission.viewHistory);
  }

  return true;
}

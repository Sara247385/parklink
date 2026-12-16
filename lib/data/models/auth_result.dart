enum UserRole { owner, police, lotAdmin }

/// Result of login / account refresh. `pendingRole` is a police or lot-admin
/// request waiting for manual approval by a platform admin (FR-5, FR-45).
/// Until approved the person keeps using the app as an owner.
class AuthResult {
  const AuthResult({required this.session, this.role = UserRole.owner, this.pendingRole, this.officerId});
  final String session;
  final UserRole role;
  final UserRole? pendingRole;
  final String? officerId;
}

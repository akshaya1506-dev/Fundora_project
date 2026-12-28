/// Active authenticated session for a signed-in Fundora user.
class AuthSession {
  final String token;
  final String userId;
  final String fullName;
  final String email;
  final String communityName;
  final bool rememberMe;
  final DateTime createdAt;
  final DateTime expiresAt;

  const AuthSession({
    required this.token,
    required this.userId,
    required this.fullName,
    required this.email,
    required this.communityName,
    required this.rememberMe,
    required this.createdAt,
    required this.expiresAt,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

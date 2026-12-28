/// Stored community member account.
///
/// Password hashes and salts are kept private to authentication storage and
/// omitted from [toPublicMap].
class UserAccount {
  final String id;
  final String fullName;
  final String email;
  final String communityName;
  final String role;
  final String passwordSalt;
  final String passwordHash;
  final DateTime createdAt;

  const UserAccount({
    required this.id,
    required this.fullName,
    required this.email,
    required this.communityName,
    required this.role,
    required this.passwordSalt,
    required this.passwordHash,
    required this.createdAt,
  });

  /// Returns a safe representation without sensitive credential material.
  Map<String, Object> toPublicMap() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'communityName': communityName,
        'role': role,
        'createdAt': createdAt.toIso8601String(),
      };
}

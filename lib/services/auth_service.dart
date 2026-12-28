import '../core/utils/hash_helper.dart';
import '../core/utils/validators.dart';
import '../models/auth_session.dart';
import '../models/user_account.dart';

/// Typed result returned by authentication operations.
class AuthResult {
  final bool success;
  final AuthSession? session;
  final String? errorMessage;

  const AuthResult._({
    required this.success,
    this.session,
    this.errorMessage,
  });

  const AuthResult.ok(AuthSession session)
      : this._(success: true, session: session);

  const AuthResult.error(String message)
      : this._(success: false, errorMessage: message);
}

/// Offline-first authentication and session manager for Fundora.
///
/// Handles input validation, salted key-stretched password hashing,
/// constant-time verification, temporary lockout after repeated failures,
/// CSPRNG session tokens, and automatic session expiration.
///
/// For production multi-device sync, delegate authentication to the C++
/// backend over TLS using Argon2id/bcrypt and store tokens via platform
/// secure storage (`flutter_secure_storage`).
class AuthService {
  static const int maxFailedAttempts = 5;
  static const Duration lockoutDuration = Duration(seconds: 30);
  static const Duration standardSessionDuration = Duration(hours: 24);
  static const Duration rememberMeSessionDuration = Duration(days: 30);

  final Map<String, UserAccount> _accountsByEmail = {};
  final Map<String, int> _failedAttemptsByEmail = {};
  final Map<String, DateTime> _lockoutUntilByEmail = {};

  AuthSession? _activeSession;

  /// Returns the active session if valid and unexpired, otherwise clears it.
  AuthSession? get currentSession {
    final session = _activeSession;
    if (session == null) return null;
    if (session.isExpired) {
      _activeSession = null;
      return null;
    }
    return session;
  }

  bool get isAuthenticated => currentSession != null;

  /// Registers a new community member account and starts an authenticated session.
  AuthResult register({
    required String fullName,
    required String email,
    required String communityName,
    required String password,
    required String confirmPassword,
    bool rememberMe = true,
  }) {
    final nameError = Validators.validateName(fullName);
    if (nameError != null) return AuthResult.error(nameError);

    final emailError = Validators.validateEmail(email);
    if (emailError != null) return AuthResult.error(emailError);

    final communityError = Validators.validateCommunityName(communityName);
    if (communityError != null) return AuthResult.error(communityError);

    final passwordError = Validators.validateNewPassword(password);
    if (passwordError != null) return AuthResult.error(passwordError);

    final confirmError =
        Validators.validateConfirmPassword(confirmPassword, password);
    if (confirmError != null) return AuthResult.error(confirmError);

    final normalizedEmail = email.trim().toLowerCase();
    if (_accountsByEmail.containsKey(normalizedEmail)) {
      return const AuthResult.error(
        'An account with this email already exists. Please log in instead.',
      );
    }

    final salt = HashHelper.generateSecureToken(byteLength: 16);
    final passwordHash = HashHelper.hashPassword(
      password: password,
      salt: salt,
    );

    final account = UserAccount(
      id: 'usr_${HashHelper.generateSecureToken(byteLength: 8)}',
      fullName: fullName.trim(),
      email: normalizedEmail,
      communityName: communityName.trim(),
      role: 'member',
      passwordSalt: salt,
      passwordHash: passwordHash,
      createdAt: DateTime.now(),
    );

    _accountsByEmail[normalizedEmail] = account;
    final session = _createSession(account, rememberMe: rememberMe);
    return AuthResult.ok(session);
  }

  /// Authenticates an existing user and starts a new session token.
  AuthResult login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) {
    final emailError = Validators.validateEmail(email);
    if (emailError != null) return AuthResult.error(emailError);

    final passwordError = Validators.validateLoginPassword(password);
    if (passwordError != null) return AuthResult.error(passwordError);

    final normalizedEmail = email.trim().toLowerCase();

    final lockoutUntil = _lockoutUntilByEmail[normalizedEmail];
    if (lockoutUntil != null && DateTime.now().isBefore(lockoutUntil)) {
      final remaining = lockoutUntil.difference(DateTime.now()).inSeconds + 1;
      return AuthResult.error(
        'Too many failed attempts. Please wait ${remaining}s before trying again.',
      );
    }

    final account = _accountsByEmail[normalizedEmail];
    if (account == null) {
      _recordFailure(normalizedEmail);
      return const AuthResult.error('Invalid email or password.');
    }

    final computedHash = HashHelper.hashPassword(
      password: password,
      salt: account.passwordSalt,
    );

    final isValid =
        HashHelper.constantTimeEquals(computedHash, account.passwordHash);
    if (!isValid) {
      _recordFailure(normalizedEmail);
      return const AuthResult.error('Invalid email or password.');
    }

    _failedAttemptsByEmail.remove(normalizedEmail);
    _lockoutUntilByEmail.remove(normalizedEmail);

    final session = _createSession(account, rememberMe: rememberMe);
    return AuthResult.ok(session);
  }

  /// Clears the active session and invalidates the current in-memory token.
  void logout() {
    _activeSession = null;
  }

  AuthSession _createSession(UserAccount account, {required bool rememberMe}) {
    final now = DateTime.now();
    final ttl =
        rememberMe ? rememberMeSessionDuration : standardSessionDuration;
    final session = AuthSession(
      token: HashHelper.generateSecureToken(byteLength: 32),
      userId: account.id,
      fullName: account.fullName,
      email: account.email,
      communityName: account.communityName,
      rememberMe: rememberMe,
      createdAt: now,
      expiresAt: now.add(ttl),
    );
    _activeSession = session;
    return session;
  }

  void _recordFailure(String normalizedEmail) {
    final nextCount = (_failedAttemptsByEmail[normalizedEmail] ?? 0) + 1;
    _failedAttemptsByEmail[normalizedEmail] = nextCount;
    if (nextCount >= maxFailedAttempts) {
      _lockoutUntilByEmail[normalizedEmail] =
          DateTime.now().add(lockoutDuration);
      _failedAttemptsByEmail[normalizedEmail] = 0;
    }
  }
}

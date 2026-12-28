import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';

/// Cryptographic hashing and token utilities using `package:crypto` and
/// `Random.secure()`.
class HashHelper {
  HashHelper._();

  static const int _hashRounds = 12000;
  static final Random _secureRandom = Random.secure();

  /// Generates a URL-safe random token or salt using a CSPRNG.
  static String generateSecureToken({int byteLength = 32}) {
    final bytes = List<int>.generate(
      byteLength,
      (_) => _secureRandom.nextInt(256),
    );
    return base64UrlEncode(bytes).replaceAll('=', '');
  }

  /// Derives a salted, key-stretched SHA-256 hash for local credential checks.
  ///
  /// For production multi-device deployments, perform hashing server-side in
  /// the C++ backend using Argon2id or bcrypt over TLS.
  static String hashPassword({
    required String password,
    required String salt,
  }) {
    final saltBytes = utf8.encode(salt);
    var digest = Hmac(sha256, saltBytes).convert(utf8.encode(password)).bytes;
    for (var i = 0; i < _hashRounds; i++) {
      digest = Hmac(sha256, saltBytes).convert(digest).bytes;
    }
    return base64UrlEncode(digest);
  }

  /// Constant-time comparison to reduce timing side-channel leaks.
  static bool constantTimeEquals(String a, String b) {
    final bytesA = utf8.encode(a);
    final bytesB = utf8.encode(b);
    if (bytesA.length != bytesB.length) return false;
    var diff = 0;
    for (var i = 0; i < bytesA.length; i++) {
      diff |= bytesA[i] ^ bytesB[i];
    }
    return diff == 0;
  }

  /// Short SHA-256 chain hash helper mirroring the C++ ledger backend.
  static String ledgerEntryHash({
    required String prevHash,
    required String payload,
  }) {
    final digest = sha256.convert(utf8.encode('$prevHash|$payload'));
    return digest.toString().substring(0, 12);
  }
}

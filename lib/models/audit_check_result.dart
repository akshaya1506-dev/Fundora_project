/// Result returned by the hash-chain audit integrity verifier.
class AuditCheckResult {
  final bool isValid;
  final int checkedEntries;
  final DateTime checkedAt;
  final String headHash;

  const AuditCheckResult({
    required this.isValid,
    required this.checkedEntries,
    required this.checkedAt,
    required this.headHash,
  });
}

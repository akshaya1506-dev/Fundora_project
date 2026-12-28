enum TransactionType { contribution, expense }

enum VerificationStatus { verified, pending, flagged }

/// Immutable ledger record for every contribution or expense.
class FundTransaction {
  final String id;
  final String fundId;
  final TransactionType type;
  final String title;
  final String description;
  final String category;
  final int amountCents;
  final String actorName;
  final String receiptRef;
  final DateTime createdAt;
  final String prevHash;
  final String entryHash;
  final VerificationStatus status;

  const FundTransaction({
    required this.id,
    required this.fundId,
    required this.type,
    required this.title,
    required this.description,
    required this.category,
    required this.amountCents,
    required this.actorName,
    required this.receiptRef,
    required this.createdAt,
    required this.prevHash,
    required this.entryHash,
    required this.status,
  });
}

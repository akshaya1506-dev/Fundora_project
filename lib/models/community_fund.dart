/// Summary model representing the active community fund.
class CommunityFund {
  final String id;
  final String name;
  final String description;
  final String currencySymbol;
  final int balanceCents;
  final int totalInflowCents;
  final int totalOutflowCents;
  final int memberCount;
  final DateTime lastVerifiedAt;

  const CommunityFund({
    required this.id,
    required this.name,
    required this.description,
    required this.currencySymbol,
    required this.balanceCents,
    required this.totalInflowCents,
    required this.totalOutflowCents,
    required this.memberCount,
    required this.lastVerifiedAt,
  });
}

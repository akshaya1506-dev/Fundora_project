enum ProposalStatus { open, approved, rejected }

/// Community funding proposal subject to member voting and quorum.
class FundingProposal {
  final String id;
  final String fundId;
  final String title;
  final String description;
  final String category;
  final int requestedAmountCents;
  final String proposerName;
  final int approvals;
  final int rejections;
  final int quorumRequired;
  final ProposalStatus status;
  final DateTime deadline;

  const FundingProposal({
    required this.id,
    required this.fundId,
    required this.title,
    required this.description,
    required this.category,
    required this.requestedAmountCents,
    required this.proposerName,
    required this.approvals,
    required this.rejections,
    required this.quorumRequired,
    required this.status,
    required this.deadline,
  });

  int get totalVotes => approvals + rejections;

  double get quorumProgress {
    if (quorumRequired <= 0) return 0;
    final ratio = totalVotes / quorumRequired;
    return ratio > 1.0 ? 1.0 : ratio;
  }
}

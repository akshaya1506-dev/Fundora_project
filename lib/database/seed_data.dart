import '../models/audit_check_result.dart';
import '../models/community_fund.dart';
import '../models/fund_transaction.dart';
import '../models/funding_proposal.dart';

/// Curated sample data for Fundora UI preview and offline-first launch.
class SeedData {
  SeedData._();

  static final CommunityFund fund = CommunityFund(
    id: 'fund-civic-01',
    name: 'Oakridge Community Fund',
    description: 'Shared neighborhood reserve for civic projects & relief',
    currencySymbol: '\$',
    balanceCents: 4825000,
    totalInflowCents: 7140000,
    totalOutflowCents: 2315000,
    memberCount: 184,
    lastVerifiedAt: DateTime(2026, 12, 24, 12, 40),
  );

  static final List<FundTransaction> transactions = [
    FundTransaction(
      id: 'TX-1048',
      fundId: 'fund-civic-01',
      type: TransactionType.contribution,
      title: 'Annual Civic Dues — Batch #12',
      description: 'Monthly dues collected from 42 verified household members.',
      category: 'Dues',
      amountCents: 840000,
      actorName: 'Elena Vance',
      receiptRef: 'RCPT-2026-1048',
      createdAt: DateTime(2026, 12, 22),
      prevHash: '9a1d7c4f',
      entryHash: '4f8e2b19',
      status: VerificationStatus.verified,
    ),
    FundTransaction(
      id: 'TX-1047',
      fundId: 'fund-civic-01',
      type: TransactionType.expense,
      title: 'Solar Pathway Lighting Install',
      description: 'Vendor payment for 16 LED solar bollards along West Park.',
      category: 'Infrastructure',
      amountCents: 560000,
      actorName: 'Marcus Chen',
      receiptRef: 'INV-8834-SL',
      createdAt: DateTime(2026, 12, 19),
      prevHash: '2c5b8e11',
      entryHash: '9a1d7c4f',
      status: VerificationStatus.verified,
    ),
    FundTransaction(
      id: 'TX-1046',
      fundId: 'fund-civic-01',
      type: TransactionType.contribution,
      title: 'Local Business Matching Grant',
      description: 'Year-end matching contribution from Harbor Credit Union.',
      category: 'Grants',
      amountCents: 1200000,
      actorName: 'Priya Nair',
      receiptRef: 'GRNT-2026-09',
      createdAt: DateTime(2026, 12, 15),
      prevHash: '7e0a4d32',
      entryHash: '2c5b8e11',
      status: VerificationStatus.verified,
    ),
    FundTransaction(
      id: 'TX-1045',
      fundId: 'fund-civic-01',
      type: TransactionType.expense,
      title: 'Winter Food Drive Supplies',
      description: 'Bulk pantry kits delivered to 65 registered households.',
      category: 'Relief',
      amountCents: 315000,
      actorName: 'David Okafor',
      receiptRef: 'INV-8812-FD',
      createdAt: DateTime(2026, 12, 11),
      prevHash: '5d4f1a8c',
      entryHash: '7e0a4d32',
      status: VerificationStatus.pending,
    ),
    FundTransaction(
      id: 'TX-1044',
      fundId: 'fund-civic-01',
      type: TransactionType.expense,
      title: 'Youth Coding Lab Laptops',
      description: 'Four refurbished laptops for the community center library.',
      category: 'Education',
      amountCents: 440000,
      actorName: 'Sofia Patel',
      receiptRef: 'INV-8790-ED',
      createdAt: DateTime(2026, 12, 6),
      prevHash: '00000000',
      entryHash: '5d4f1a8c',
      status: VerificationStatus.verified,
    ),
  ];

  static final List<FundingProposal> proposals = [
    FundingProposal(
      id: 'PR-209',
      fundId: 'fund-civic-01',
      title: 'Neighborhood Rainwater Harvesting',
      description:
          'Install two shared 2,500L cisterns behind the civic hall to reduce summer park irrigation costs.',
      category: 'Infrastructure',
      requestedAmountCents: 680000,
      proposerName: 'Liam Morales',
      approvals: 88,
      rejections: 12,
      quorumRequired: 120,
      status: ProposalStatus.open,
      deadline: DateTime(2027, 1, 14),
    ),
    FundingProposal(
      id: 'PR-208',
      fundId: 'fund-civic-01',
      title: 'Senior Tech Literacy Workshops',
      description:
          'Fund 8 weekend workshops covering online banking safety, digital health portals, and scam prevention.',
      category: 'Education',
      requestedAmountCents: 240000,
      proposerName: 'Amara Brooks',
      approvals: 112,
      rejections: 8,
      quorumRequired: 120,
      status: ProposalStatus.approved,
      deadline: DateTime(2026, 12, 20),
    ),
    FundingProposal(
      id: 'PR-207',
      fundId: 'fund-civic-01',
      title: 'Emergency Heating Relief Stipend',
      description:
          'Short-term utility assistance reserve for low-income seniors during January cold snaps.',
      category: 'Relief',
      requestedAmountCents: 450000,
      proposerName: 'Hannah Kim',
      approvals: 71,
      rejections: 14,
      quorumRequired: 120,
      status: ProposalStatus.open,
      deadline: DateTime(2027, 1, 8),
    ),
  ];

  static final AuditCheckResult latestAudit = AuditCheckResult(
    isValid: true,
    checkedEntries: transactions.length,
    checkedAt: DateTime(2026, 12, 24, 12, 40),
    headHash: '4f8e2b19',
  );
}

import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/currency_formatter.dart';
import '../core/utils/date_formatter.dart';
import '../database/seed_data.dart';
import '../models/funding_proposal.dart';
import '../widgets/responsive_layout.dart';

/// Responsive community funding proposals and democratic quorum voting screen.
class ProposalsScreen extends StatelessWidget {
  const ProposalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = !ResponsiveLayout.isMobile(context);
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 14, bottom: 28),
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Community Proposals', style: textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(
                'Review requests and track live quorum votes.',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (!isWide) {
                    return Column(
                      children: [
                        for (final proposal in SeedData.proposals) ...[
                          _ProposalCard(proposal: proposal),
                          const SizedBox(height: 14),
                        ],
                      ],
                    );
                  }
                  const spacing = 16.0;
                  final itemWidth = (constraints.maxWidth - spacing) / 2;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final proposal in SeedData.proposals)
                        SizedBox(
                          width: itemWidth,
                          child: _ProposalCard(proposal: proposal),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProposalCard extends StatelessWidget {
  final FundingProposal proposal;

  const _ProposalCard({required this.proposal});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textTheme = Theme.of(context).textTheme;

    final isApproved = proposal.status == ProposalStatus.approved;
    final statusColor = isApproved ? AppColors.inflow : AppColors.azure;
    final statusBg = isApproved
        ? (isDark ? AppColors.inflowBgDark : AppColors.inflowBgLight)
        : (isDark ? const Color(0xFF103052) : AppColors.skyTint);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isApproved ? 'Approved' : 'Open Vote',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: isApproved
                        ? AppColors.inflow
                        : (isDark ? AppColors.skyBright : AppColors.azure),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(proposal.category, style: textTheme.labelSmall),
              const Spacer(),
              Text(
                CurrencyFormatter.formatCents(proposal.requestedAmountCents),
                style: textTheme.titleMedium?.copyWith(
                  color: isDark ? AppColors.skyBright : AppColors.navy,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(proposal.title, style: textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(proposal.description, style: textTheme.bodySmall),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: proposal.quorumProgress,
              minHeight: 8,
              backgroundColor:
                  isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurfaceAlt,
              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${proposal.approvals} approve  •  ${proposal.rejections} decline',
                style: textTheme.labelSmall,
              ),
              Text(
                '${proposal.totalVotes}/${proposal.quorumRequired} quorum',
                style: textTheme.labelSmall?.copyWith(
                  color: isDark ? AppColors.skyBright : AppColors.navy,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('By ${proposal.proposerName}', style: textTheme.bodySmall),
              Text(
                'Due ${DateFormatter.shortDate(proposal.deadline)}',
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

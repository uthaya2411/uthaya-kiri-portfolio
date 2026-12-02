import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/portfolio_tokens.dart';
import '../../../domain/entities/portfolio_entities.dart';
import '../../viewmodels/portfolio_content_viewmodel.dart';
import '../common/brand_icons.dart';

/// Statement band and chronological career timeline driven by Riverpod ViewModels.
class StatementSection extends ConsumerWidget {
  const StatementSection({
    super.key,
    required this.u,
    required this.isMobile,
    this.fillProgress = 0.0,
    this.fillListenable,
    required this.onScrollDownTap,
  });

  final double u;
  final bool isMobile;
  final double fillProgress;
  final ValueListenable<double>? fillListenable;
  final VoidCallback onScrollDownTap;

  static const List<List<String>> _statementLines = [
    ['I', 'engineer', 'resilient', 'mobile', 'apps'],
    ['built', 'on', 'clean', 'MVVM', 'architecture,'],
    ['native', 'Android', 'bridges,', 'and', 'Flutter'],
    ['velocity—turning', 'complex', 'enterprise'],
    ['workflows', 'into', 'effortless', 'scale.'],
  ];

  Widget _buildStatementText(double progress, TextStyle statementStyle) {
    final totalWords = _statementLines.fold<int>(
      0,
      (sum, line) => sum + line.length,
    );
    const softEdgeWords = 3.0;
    final clamped = progress.clamp(0.0, 1.0);
    final cursor = clamped * (totalWords + softEdgeWords);

    final spans = <InlineSpan>[];
    int wordIndex = 0;

    for (int l = 0; l < _statementLines.length; l++) {
      final words = _statementLines[l];
      for (int w = 0; w < words.length; w++) {
        final wordT = ((cursor - wordIndex) / softEdgeWords).clamp(0.0, 1.0);
        final color = Color.lerp(
          PortfolioColors.statementGrey,
          PortfolioColors.textLight,
          wordT,
        )!;
        final suffix = (w < words.length - 1)
            ? ' '
            : (l < _statementLines.length - 1 ? '\n' : '');
        spans.add(
          TextSpan(
            text: '${words[w]}$suffix',
            style: statementStyle.copyWith(color: color),
          ),
        );
        wordIndex++;
      }
    }

    return Transform.scale(
      scale: 1.05 - 0.05 * clamped,
      alignment: Alignment.centerLeft,
      child: RichText(text: TextSpan(children: spans)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statementFontSize = isMobile ? 28 * u : 52 * u;
    final statementStyle = PortfolioType.interTight(
      size: statementFontSize,
      weight: 500,
      height: 1.33,
      letterSpacing: -0.028 * statementFontSize,
    );

    return ColoredBox(
      color: PortfolioColors.pureBlack,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: PortfolioColors.burgundy.withValues(alpha: 0.55),
                  width: 1,
                ),
              ),
            ),
            child: Center(
              child: SizedBox(
                width: isMobile ? double.infinity : 1440 * u,
                height: 111 * u,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 16 * u : 82 * u,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: RichText(
                            text: TextSpan(
                              style: PortfolioType.archivo(
                                size: (isMobile ? 11.5 : 14) * u,
                                weight: 600,
                                width: 115,
                                letterSpacing: 0.03 * 14 * u,
                              ),
                              children: const [
                                TextSpan(
                                  text: 'EXP ',
                                  style: TextStyle(
                                    color: PortfolioColors.textLight,
                                  ),
                                ),
                                TextSpan(
                                  text: '2022–2026',
                                  style: TextStyle(
                                    color: PortfolioColors.statementGrey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8 * u),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: GestureDetector(
                              onTap: onScrollDownTap,
                              behavior: HitTestBehavior.opaque,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'SCROLL DOWN',
                                    style: PortfolioType.archivo(
                                      size: (isMobile ? 11.5 : 14) * u,
                                      weight: 600,
                                      width: 115,
                                      color: PortfolioColors.textLight,
                                      letterSpacing: 0.03 * 14 * u,
                                    ),
                                  ),
                                  SizedBox(width: (isMobile ? 8 : 12) * u),
                                  Container(
                                    width: (isMobile ? 22 : 26) * u,
                                    height: (isMobile ? 22 : 26) * u,
                                    decoration: const BoxDecoration(
                                      color: PortfolioColors.burgundy,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text(
                                        '↓',
                                        style: PortfolioType.interTight(
                                          size: (isMobile ? 12 : 13.5) * u,
                                          weight: 700,
                                          color: PortfolioColors.textLight,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8 * u),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            isMobile ? 'BLR · IN' : 'BENGALURU · IN',
                            style: PortfolioType.archivo(
                              size: (isMobile ? 11.5 : 14) * u,
                              weight: 600,
                              width: 115,
                              color: PortfolioColors.statementGrey,
                              letterSpacing: 0.03 * (isMobile ? 11.5 : 14) * u,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                isMobile ? 16 * u : 0,
                (isMobile ? 76 : 140) * u,
                isMobile ? 16 * u : 0,
                (isMobile ? 84 : 150) * u,
              ),
              child: SizedBox(
                width: isMobile ? double.infinity : 1060 * u,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: SizedBox(
                        width: isMobile ? double.infinity : 860 * u,
                        child: RepaintBoundary(
                          child: fillListenable != null
                              ? ValueListenableBuilder<double>(
                                  valueListenable: fillListenable!,
                                  builder: (_, liveFill, _) =>
                                      _buildStatementText(
                                    liveFill,
                                    statementStyle,
                                  ),
                                )
                              : _buildStatementText(
                                  fillProgress,
                                  statementStyle,
                                ),
                        ),
                      ),
                    ),
                    SizedBox(height: (isMobile ? 64 : 110) * u),
                    _CareerTimelineBlock(u: u, isMobile: isMobile),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CareerTimelineBlock extends ConsumerWidget {
  const _CareerTimelineBlock({required this.u, required this.isMobile});

  final double u;
  final bool isMobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timeline = ref.watch(experienceTimelineProvider);
    final profile = ref.watch(portfolioProfileProvider);
    final actions = ref.read(portfolioActionsProvider.notifier);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all((isMobile ? 20 : 36) * u),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A0A),
        borderRadius: BorderRadius.circular(18 * u),
        border: Border.all(
          color: PortfolioColors.burgundy.withValues(alpha: 0.55),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12 * u,
            runSpacing: 14 * u,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CAREER TIMELINE · 3.5+ YEARS PRODUCTION',
                    style: PortfolioType.archivo(
                      size: (isMobile ? 10.5 : 12) * u,
                      weight: 640,
                      width: 112,
                      color: PortfolioColors.burgundyAccent,
                      letterSpacing: 0.05 * 12 * u,
                    ),
                  ),
                  SizedBox(height: 6 * u),
                  Text(
                    'Professional Experience & Credentials',
                    style: PortfolioType.interTight(
                      size: (isMobile ? 20 : 28) * u,
                      weight: 600,
                      color: PortfolioColors.textLight,
                      letterSpacing: -0.02 * 28 * u,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 8 * u,
                runSpacing: 8 * u,
                children: [
                  _TimelineActionChip(
                    u: u,
                    leadingIcon: Icons.download_rounded,
                    label: 'Download Resume (PDF)',
                    filled: true,
                    onTap: () => actions.downloadResume(),
                  ),
                  _TimelineActionChip(
                    u: u,
                    brandKind: SocialBrandKind.whatsApp,
                    label: 'WhatsApp ↗',
                    onTap: () => actions.openWhatsAppChat(),
                  ),
                  _TimelineActionChip(
                    u: u,
                    brandKind: SocialBrandKind.linkedIn,
                    label: 'LinkedIn ↗',
                    onTap: () => actions.openExternalUrl(profile.linkedInUrl),
                  ),
                  _TimelineActionChip(
                    u: u,
                    brandKind: SocialBrandKind.gitHub,
                    label: 'GitHub ↗',
                    onTap: () => actions.openExternalUrl(profile.gitHubUrl),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: (isMobile ? 22 : 28) * u),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.12)),
          SizedBox(height: (isMobile ? 22 : 28) * u),
          ...List.generate(timeline.length, (i) {
            return _TimelineEntryRow(
              u: u,
              isMobile: isMobile,
              entry: timeline[i],
              isLast: i == timeline.length - 1,
            );
          }),
          SizedBox(height: (isMobile ? 12 : 16) * u),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.12)),
          SizedBox(height: (isMobile ? 18 : 22) * u),
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 9 * u,
                  vertical: 4 * u,
                ),
                decoration: BoxDecoration(
                  color: PortfolioColors.burgundy.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(6 * u),
                  border: Border.all(
                    color: PortfolioColors.burgundyAccent.withValues(alpha: 0.5),
                  ),
                ),
                child: Text(
                  'EDUCATION',
                  style: PortfolioType.archivo(
                    size: 10 * u,
                    weight: 640,
                    width: 112,
                    color: PortfolioColors.textLight,
                  ),
                ),
              ),
              SizedBox(width: 12 * u),
              Expanded(
                child: Text(
                  profile.educationSummary,
                  style: PortfolioType.interTight(
                    size: (isMobile ? 12 : 13.5) * u,
                    weight: 500,
                    color: PortfolioColors.textLight.withValues(alpha: 0.85),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimelineEntryRow extends StatelessWidget {
  const _TimelineEntryRow({
    required this.u,
    required this.isMobile,
    required this.entry,
    required this.isLast,
  });

  final double u;
  final bool isMobile;
  final ExperienceEntry entry;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final header = _TimelineHeaderInfo(u: u, isMobile: isMobile, entry: entry);
    final summary = _TimelineImpactColumn(u: u, isMobile: isMobile, entry: entry);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: (isMobile ? 22 : 28) * u,
            child: Column(
              children: [
                SizedBox(height: 5 * u),
                Container(
                  width: 11 * u,
                  height: 11 * u,
                  decoration: BoxDecoration(
                    color: PortfolioColors.burgundy,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: PortfolioColors.burgundyAccent,
                      width: 1.5,
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      margin: EdgeInsets.symmetric(vertical: 6 * u),
                      color: PortfolioColors.burgundy.withValues(alpha: 0.5),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: (isMobile ? 10 : 18) * u),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 4 * u : 24 * u),
              child: isMobile
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        header,
                        SizedBox(height: 8 * u),
                        summary,
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 280 * u, child: header),
                        SizedBox(width: 28 * u),
                        Expanded(child: summary),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineHeaderInfo extends StatelessWidget {
  const _TimelineHeaderInfo({
    required this.u,
    required this.isMobile,
    required this.entry,
  });

  final double u;
  final bool isMobile;
  final ExperienceEntry entry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${entry.index}  ·  ${entry.period.toUpperCase()}',
          style: PortfolioType.archivo(
            size: (isMobile ? 10.5 : 11) * u,
            weight: 640,
            width: 110,
            color: PortfolioColors.burgundyAccent,
          ),
        ),
        SizedBox(height: (isMobile ? 4 : 5) * u),
        Text(
          entry.company,
          style: PortfolioType.interTight(
            size: (isMobile ? 16.5 : 18) * u,
            weight: 600,
            color: PortfolioColors.textLight,
          ),
        ),
        SizedBox(height: 2 * u),
        Text(
          '${entry.role} · ${entry.location}',
          style: PortfolioType.interTight(
            size: (isMobile ? 12 : 12.5) * u,
            weight: 500,
            color: PortfolioColors.statementGrey,
          ),
        ),
      ],
    );
  }
}

class _TimelineImpactColumn extends StatelessWidget {
  const _TimelineImpactColumn({
    required this.u,
    required this.isMobile,
    required this.entry,
  });

  final double u;
  final bool isMobile;
  final ExperienceEntry entry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          entry.summary,
          style: PortfolioType.interTight(
            size: (isMobile ? 13 : 13.5) * u,
            weight: 400,
            color: PortfolioColors.textLight.withValues(alpha: 0.84),
            height: 1.48,
          ),
        ),
        SizedBox(height: 10 * u),
        Wrap(
          spacing: (isMobile ? 6 : 7) * u,
          runSpacing: (isMobile ? 6 : 7) * u,
          children: entry.metrics.map((m) {
            return Container(
              padding: EdgeInsets.symmetric(
                horizontal: (isMobile ? 9 : 10) * u,
                vertical: 4 * u,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.12),
                ),
              ),
              child: Text(
                m,
                style: PortfolioType.interTight(
                  size: (isMobile ? 10.5 : 11) * u,
                  weight: 600,
                  color: PortfolioColors.textLight,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _TimelineActionChip extends StatefulWidget {
  const _TimelineActionChip({
    required this.u,
    required this.label,
    required this.onTap,
    this.leadingIcon,
    this.brandKind,
    this.filled = false,
  });

  final double u;
  final String label;
  final VoidCallback onTap;
  final IconData? leadingIcon;
  final SocialBrandKind? brandKind;
  final bool filled;

  @override
  State<_TimelineActionChip> createState() => _TimelineActionChipState();
}

class _TimelineActionChipState extends State<_TimelineActionChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final u = widget.u;
    final bg = widget.filled
        ? (_hovered ? PortfolioColors.burgundyAccent : PortfolioColors.burgundy)
        : (_hovered
              ? PortfolioColors.burgundy.withValues(alpha: 0.35)
              : Colors.white.withValues(alpha: 0.06));

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.symmetric(horizontal: 13 * u, vertical: 8 * u),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: widget.filled || _hovered
                  ? PortfolioColors.burgundyAccent
                  : Colors.white.withValues(alpha: 0.18),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.brandKind != null) ...[
                BrandIcon(
                  kind: widget.brandKind!,
                  size: 13.5 * u,
                  color: PortfolioColors.textLight,
                ),
                SizedBox(width: 6 * u),
              ] else if (widget.leadingIcon != null) ...[
                Icon(
                  widget.leadingIcon,
                  size: 14 * u,
                  color: PortfolioColors.textLight,
                ),
                SizedBox(width: 6 * u),
              ],
              Text(
                widget.label,
                style: PortfolioType.interTight(
                  size: 12 * u,
                  weight: 600,
                  color: PortfolioColors.textLight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

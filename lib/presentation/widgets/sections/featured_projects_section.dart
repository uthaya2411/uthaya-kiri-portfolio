import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/portfolio_tokens.dart';
import '../../../domain/entities/portfolio_entities.dart';
import '../../viewmodels/featured_projects_viewmodel.dart';
import '../../viewmodels/portfolio_content_viewmodel.dart';
import '../common/brand_icons.dart';
import '../common/scroll_fx.dart';
import '../modals/case_study_modal.dart';

/// Engineering case studies section with interactive Riverpod category filters.
class FeaturedProjectsSection extends ConsumerWidget {
  const FeaturedProjectsSection({
    super.key,
    required this.u,
    required this.isMobile,
    required this.reducedMotion,
    required this.scrollListenable,
    this.recorderProgress,
  });

  final double u;
  final bool isMobile;
  final bool reducedMotion;
  final Listenable scrollListenable;
  final double? recorderProgress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeFilter = ref.watch(selectedProjectFilterProvider);
    final projects = ref.watch(filteredProjectsProvider);
    final totalCountLabel =
        '0${projects.length} ${activeFilter == ProjectFilterCategory.all ? "PRODUCTION" : activeFilter.label.toUpperCase()} CASE ${projects.length == 1 ? "STUDY" : "STUDIES"}';

    return ColoredBox(
      color: PortfolioColors.pureBlack,
      child: Center(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            isMobile ? 16 * u : 0,
            0,
            isMobile ? 16 * u : 0,
            (isMobile ? 84 : 140) * u,
          ),
          child: SizedBox(
            width: isMobile ? double.infinity : 1276 * u,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ScrollMotionFX(
                  scrollListenable: scrollListenable,
                  reducedMotion: reducedMotion,
                  recorderProgress: recorderProgress,
                  startViewportFraction: 0.96,
                  endViewportFraction: 0.55,
                  beginOffset: Offset(0, 26 * u),
                  beginScale: 0.97,
                  beginOpacity: 0.25,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '(01) SELECTED WORK',
                              style: PortfolioType.archivo(
                                size: (isMobile ? 11.5 : 13) * u,
                                weight: 600,
                                width: 112,
                                color: PortfolioColors.burgundyAccent,
                                letterSpacing: 0.06 * 13 * u,
                              ),
                            ),
                            SizedBox(height: 12 * u),
                            Text(
                              'Engineering\nCase Studies',
                              style: PortfolioType.interTight(
                                size: (isMobile ? 38 : 58) * u,
                                weight: 500,
                                color: PortfolioColors.textLight,
                                height: 0.96,
                                letterSpacing: -0.035 * 58 * u,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!isMobile)
                        SizedBox(
                          width: 400 * u,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                totalCountLabel,
                                style: PortfolioType.archivo(
                                  size: 11 * u,
                                  weight: 640,
                                  width: 112,
                                  color: PortfolioColors.statementGrey,
                                  letterSpacing: 0.05 * 11 * u,
                                ),
                              ),
                              SizedBox(height: 8 * u),
                              Text(
                                'Crafted for enterprise reliability, native performance, and measurable outcomes. Select any project card to open its full 5-part blueprint ↗',
                                textAlign: TextAlign.right,
                                style: PortfolioType.interTight(
                                  size: 14.5 * u,
                                  weight: 400,
                                  color: PortfolioColors.textLight.withValues(
                                    alpha: 0.72,
                                  ),
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),

                if (isMobile) ...[
                  SizedBox(height: 10 * u),
                  Text(
                    'Tap any project card below to inspect its 5-part architecture & live stack ↗',
                    style: PortfolioType.interTight(
                      size: 13 * u,
                      weight: 400,
                      color: PortfolioColors.textLight.withValues(alpha: 0.7),
                      height: 1.4,
                    ),
                  ),
                ],

                SizedBox(height: (isMobile ? 20 : 28) * u),

                // Interactive Riverpod Case Study Filter Bar
                Wrap(
                  spacing: 8 * u,
                  runSpacing: 8 * u,
                  children: ProjectFilterCategory.values.map((category) {
                    final selected = category == activeFilter;
                    final count = ref.watch(projectFilterCountProvider(category));
                    return _ProjectFilterPill(
                      u: u,
                      isMobile: isMobile,
                      label: '${category.label} ($count)',
                      selected: selected,
                      reducedMotion: reducedMotion,
                      onTap: () => ref
                          .read(selectedProjectFilterProvider.notifier)
                          .selectFilter(category),
                    );
                  }).toList(),
                ),

                SizedBox(height: (isMobile ? 22 : 36) * u),

                ...List.generate(projects.length, (i) {
                  final project = projects[i];
                  final rotSign = i.isEven ? -1.0 : 1.0;
                  final card = _ModernCaseStudyCard(
                    key: ValueKey('case_card_${project.index}'),
                    u: u,
                    isMobile: isMobile,
                    reducedMotion: reducedMotion,
                    project: project,
                  );

                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: i < projects.length - 1
                          ? (isMobile ? 20 : 28) * u
                          : 0,
                    ),
                    child: activeFilter == ProjectFilterCategory.all
                        ? ScrollMotionFX(
                            key: ValueKey('scroll_fx_${project.index}'),
                            scrollListenable: scrollListenable,
                            reducedMotion: reducedMotion,
                            recorderProgress: recorderProgress,
                            startViewportFraction: 0.96,
                            endViewportFraction: 0.48,
                            beginOffset: Offset(0, 36 * u),
                            beginScale: 0.95,
                            beginRotateZ: isMobile ? 0.0 : rotSign * 0.018,
                            beginOpacity: 0.25,
                            child: card,
                          )
                        : card,
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProjectFilterPill extends StatefulWidget {
  const _ProjectFilterPill({
    required this.u,
    required this.isMobile,
    required this.label,
    required this.selected,
    required this.reducedMotion,
    required this.onTap,
  });

  final double u;
  final bool isMobile;
  final String label;
  final bool selected;
  final bool reducedMotion;
  final VoidCallback onTap;

  @override
  State<_ProjectFilterPill> createState() => _ProjectFilterPillState();
}

class _ProjectFilterPillState extends State<_ProjectFilterPill> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final u = widget.u;
    final active = widget.selected || _hovered;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: widget.reducedMotion
              ? Duration.zero
              : const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(
            horizontal: (widget.isMobile ? 12 : 16) * u,
            vertical: (widget.isMobile ? 7 : 9) * u,
          ),
          decoration: BoxDecoration(
            color: widget.selected
                ? PortfolioColors.burgundy
                : (_hovered
                      ? PortfolioColors.burgundy.withValues(alpha: 0.28)
                      : Colors.white.withValues(alpha: 0.05)),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: active
                  ? PortfolioColors.burgundyAccent
                  : Colors.white.withValues(alpha: 0.16),
            ),
          ),
          child: Text(
            widget.label,
            style: PortfolioType.interTight(
              size: (widget.isMobile ? 12 : 13) * u,
              weight: widget.selected ? 600 : 500,
              color: PortfolioColors.textLight,
            ),
          ),
        ),
      ),
    );
  }
}

class _ModernCaseStudyCard extends ConsumerStatefulWidget {
  const _ModernCaseStudyCard({
    super.key,
    required this.u,
    required this.isMobile,
    required this.reducedMotion,
    required this.project,
  });

  final double u;
  final bool isMobile;
  final bool reducedMotion;
  final CaseStudyProject project;

  @override
  ConsumerState<_ModernCaseStudyCard> createState() =>
      _ModernCaseStudyCardState();
}

class _ModernCaseStudyCardState extends ConsumerState<_ModernCaseStudyCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final u = widget.u;
    final project = widget.project;
    final active = _hovered && !widget.reducedMotion;

    return RepaintBoundary(
      child: Semantics(
        button: true,
        label: 'Open ${project.title} engineering case study',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            onTap: () => showCaseStudyModal(context, project),
            child: AnimatedContainer(
              duration: widget.reducedMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              transform: Matrix4.translationValues(0, active ? -4 * u : 0, 0),
              padding: EdgeInsets.all((widget.isMobile ? 22 : 36) * u),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: active
                      ? [
                          const Color(0xFF1A040A),
                          const Color(0xFF0A0A0A),
                          const Color(0xFF060606),
                        ]
                      : [
                          const Color(0xFF0D0D0D),
                          const Color(0xFF070707),
                        ],
                ),
                borderRadius: BorderRadius.circular(20 * u),
                border: Border.all(
                  color: active
                      ? PortfolioColors.burgundyAccent.withValues(alpha: 0.9)
                      : Colors.white.withValues(alpha: 0.18),
                  width: 1.2,
                ),
                boxShadow: active
                    ? [
                        BoxShadow(
                          color: PortfolioColors.burgundy.withValues(alpha: 0.25),
                          blurRadius: 36,
                          offset: const Offset(0, 16),
                        ),
                      ]
                    : const [],
              ),
              child: widget.isMobile
                  ? _buildMobileContent(u, project, active)
                  : _buildDesktopContent(u, project, active),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopContent(
    double u,
    CaseStudyProject project,
    bool active,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 11,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  spacing: 10 * u,
                  runSpacing: 8 * u,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Wrap(
                      spacing: 10 * u,
                      runSpacing: 8 * u,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10 * u,
                            vertical: 4 * u,
                          ),
                          decoration: BoxDecoration(
                            color: PortfolioColors.burgundy,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            project.index,
                            style: PortfolioType.archivo(
                              size: 11 * u,
                              weight: 700,
                              width: 110,
                              color: PortfolioColors.textLight,
                            ),
                          ),
                        ),
                        Text(
                          '${project.client.toUpperCase()}  ·  ${project.period}',
                          style: PortfolioType.archivo(
                            size: 11 * u,
                            weight: 600,
                            width: 110,
                            color: PortfolioColors.statementGrey,
                            letterSpacing: 0.04 * 11 * u,
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 11 * u,
                            vertical: 4 * u,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.07),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.14),
                            ),
                          ),
                          child: Text(
                            project.headlineMetric,
                            style: PortfolioType.interTight(
                              size: 11.5 * u,
                              weight: 600,
                              color: PortfolioColors.textLight,
                            ),
                          ),
                        ),
                      ],
                    ),
                    _buildOpenHintPill(u, active),
                  ],
                ),
              ),
              SizedBox(height: 20 * u),
              AnimatedContainer(
                duration: widget.reducedMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                transform: Matrix4.translationValues(active ? 8 * u : 0, 0, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.title,
                      style: PortfolioType.interTight(
                        size: 36 * u,
                        weight: 600,
                        color: PortfolioColors.textLight,
                        height: 1.05,
                        letterSpacing: -0.03 * 36 * u,
                      ),
                    ),
                    SizedBox(height: 6 * u),
                    Text(
                      project.category,
                      style: PortfolioType.interTight(
                        size: 13.5 * u,
                        weight: 500,
                        color: PortfolioColors.burgundyAccent,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 18 * u),
              Text(
                project.outcome,
                style: PortfolioType.interTight(
                  size: 15.5 * u,
                  weight: 400,
                  color: PortfolioColors.textLight.withValues(alpha: 0.86),
                  height: 1.5,
                ),
              ),
              SizedBox(height: 14 * u),
              Text(
                project.architecture,
                style: PortfolioType.interTight(
                  size: 13.5 * u,
                  weight: 400,
                  color: PortfolioColors.statementGrey,
                  height: 1.48,
                ),
              ),
              SizedBox(height: 24 * u),
              _buildExploreActionPill(u, active, compact: false),
            ],
          ),
        ),
        SizedBox(width: 42 * u),
        Expanded(
          flex: 10,
          child: _buildVisualStage(u, project, active, compact: false),
        ),
      ],
    );
  }

  Widget _buildMobileContent(
    double u,
    CaseStudyProject project,
    bool active,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: Wrap(
            spacing: 8 * u,
            runSpacing: 8 * u,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Wrap(
                spacing: 8 * u,
                runSpacing: 8 * u,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 9 * u,
                      vertical: 4 * u,
                    ),
                    decoration: BoxDecoration(
                      color: PortfolioColors.burgundy,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      project.index,
                      style: PortfolioType.archivo(
                        size: 10.5 * u,
                        weight: 700,
                        width: 110,
                        color: PortfolioColors.textLight,
                      ),
                    ),
                  ),
                  Text(
                    '${project.client} · ${project.period}',
                    style: PortfolioType.interTight(
                      size: 12 * u,
                      weight: 500,
                      color: PortfolioColors.statementGrey,
                    ),
                  ),
                ],
              ),
              _buildOpenHintPill(u, active, compact: true),
            ],
          ),
        ),
        SizedBox(height: 14 * u),
        Text(
          project.title,
          style: PortfolioType.interTight(
            size: 26 * u,
            weight: 600,
            color: PortfolioColors.textLight,
            letterSpacing: -0.025 * 26 * u,
          ),
        ),
        SizedBox(height: 4 * u),
        Text(
          '${project.category} · ${project.headlineMetric}',
          style: PortfolioType.interTight(
            size: 12.5 * u,
            weight: 500,
            color: PortfolioColors.burgundyAccent,
          ),
        ),
        SizedBox(height: 14 * u),
        Text(
          project.outcome,
          style: PortfolioType.interTight(
            size: 14 * u,
            weight: 400,
            color: PortfolioColors.textLight.withValues(alpha: 0.86),
            height: 1.48,
          ),
        ),
        SizedBox(height: 18 * u),
        _buildVisualStage(u, project, active, compact: true),
        SizedBox(height: 16 * u),
        _buildExploreActionPill(u, active, compact: true),
      ],
    );
  }

  Widget _buildOpenHintPill(double u, bool active, {bool compact = false}) {
    return AnimatedContainer(
      duration: widget.reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 200),
      padding: EdgeInsets.symmetric(
        horizontal: (compact ? 9 : 11) * u,
        vertical: 4.5 * u,
      ),
      decoration: BoxDecoration(
        color: active
            ? PortfolioColors.burgundy
            : Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: active
              ? PortfolioColors.burgundyAccent
              : PortfolioColors.burgundyAccent.withValues(alpha: 0.48),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5 * u,
            height: 5 * u,
            decoration: BoxDecoration(
              color: active
                  ? PortfolioColors.textLight
                  : PortfolioColors.burgundyAccent,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 6 * u),
          Text(
            compact ? 'TAP TO OPEN ↗' : 'OPEN CASE STUDY ↗',
            style: PortfolioType.archivo(
              size: (compact ? 9.5 : 10) * u,
              weight: 650,
              width: 110,
              color: PortfolioColors.textLight,
              letterSpacing: 0.04 * 10 * u,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExploreActionPill(
    double u,
    bool active, {
    required bool compact,
  }) {
    final badgeSize = (compact ? 26 : 30) * u;
    return AnimatedContainer(
      duration: widget.reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.fromLTRB(
        (compact ? 8 : 9) * u,
        (compact ? 7 : 7) * u,
        (compact ? 14 : 16) * u,
        (compact ? 7 : 7) * u,
      ),
      decoration: BoxDecoration(
        color: PortfolioColors.burgundy.withValues(alpha: active ? 0.92 : 0.24),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: active
              ? PortfolioColors.burgundyAccent
              : PortfolioColors.burgundyAccent.withValues(alpha: 0.6),
          width: 1.15,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: widget.reducedMotion
                ? Duration.zero
                : const Duration(milliseconds: 220),
            width: badgeSize,
            height: badgeSize,
            decoration: BoxDecoration(
              color: active ? PortfolioColors.textLight : PortfolioColors.burgundy,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: AnimatedRotation(
                turns: active ? 0.125 : 0.0,
                duration: widget.reducedMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: Text(
                  '↗',
                  style: PortfolioType.interTight(
                    size: (compact ? 13 : 14) * u,
                    weight: 700,
                    color: active
                        ? PortfolioColors.burgundy
                        : PortfolioColors.textLight,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 10 * u),
          Flexible(
            child: Text(
              'Explore Case Study & Architecture',
              style: PortfolioType.interTight(
                size: (compact ? 12.5 : 13.5) * u,
                weight: 600,
                color: PortfolioColors.textLight,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisualStage(
    double u,
    CaseStudyProject project,
    bool active, {
    required bool compact,
  }) {
    if (project.screenshots.isNotEmpty) {
      return _buildJupiterFannedStage(u, project, active, compact: compact);
    }
    if (project.appLinks.isNotEmpty) {
      return _buildTouchTierStage(u, project.appLinks, active, compact: compact);
    }
    if (project.index == '03') {
      return _GarageGuysStage(
        u: u,
        project: project,
        active: active,
        compact: compact,
        reducedMotion: widget.reducedMotion,
      );
    }
    if (project.index == '04') {
      return _TracklyWealthStage(
        u: u,
        project: project,
        active: active,
        compact: compact,
        reducedMotion: widget.reducedMotion,
        onOpenRepo: project.repoUrl != null
            ? () => ref
                .read(portfolioActionsProvider.notifier)
                .openExternalUrl(project.repoUrl!)
            : null,
      );
    }
    return _buildBlueprintStage(u, project, active, compact: compact);
  }

  Widget _buildJupiterFannedStage(
    double u,
    CaseStudyProject project,
    bool active, {
    required bool compact,
  }) {
    final shots = project.screenshots;
    const indices = [4, 5, 8];
    final stageH = compact ? 250 * u : 310 * u;
    final phoneW = compact ? 104 * u : 136 * u;
    final phoneH = compact ? 210 * u : 272 * u;
    final spread =
        active ? (compact ? 64 * u : 92 * u) : (compact ? 50 * u : 72 * u);

    return Container(
      height: stageH,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF050505),
        borderRadius: BorderRadius.circular(16 * u),
        border: Border.all(
          color: active
              ? PortfolioColors.burgundy.withValues(alpha: 0.75)
              : Colors.white.withValues(alpha: 0.1),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedOpacity(
            duration: widget.reducedMotion
                ? Duration.zero
                : const Duration(milliseconds: 280),
            opacity: active ? 0.45 : 0.22,
            child: Container(
              width: 220 * u,
              height: 220 * u,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [PortfolioColors.burgundy, Colors.transparent],
                ),
              ),
            ),
          ),
          ...[-1, 1, 0].map((slot) {
            final shotIdx = slot == -1
                ? indices[0]
                : (slot == 1 ? indices[2] : indices[1]);
            final shot = shots[shotIdx];
            final angle = slot * (active ? 0.11 : 0.075);
            final dx = slot * spread;
            final dy = slot == 0 ? (active ? -6 * u : 0.0) : 12 * u;
            final scale = slot == 0 ? (active ? 1.04 : 1.0) : 0.90;

            return AnimatedContainer(
              duration: widget.reducedMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 320),
              curve: Curves.easeOutCubic,
              transform: Matrix4.identity()
                ..translateByDouble(dx, dy, 0.0, 1.0)
                ..rotateZ(angle)
                ..scaleByDouble(scale, scale, 1.0, 1.0),
              transformAlignment: Alignment.center,
              child: GestureDetector(
                onTap: () => showCaseStudyModal(
                  context,
                  project,
                  initialScreenshotIndex: shotIdx,
                ),
                child: Container(
                  width: phoneW,
                  height: phoneH,
                  padding: EdgeInsets.all(4 * u),
                  decoration: BoxDecoration(
                    color: const Color(0xFF141414),
                    borderRadius: BorderRadius.circular(18 * u),
                    border: Border.all(
                      color: slot == 0
                          ? PortfolioColors.burgundyAccent.withValues(alpha: 0.75)
                          : Colors.white.withValues(alpha: 0.2),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.65),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14 * u),
                    child: Image.asset(
                      shot.assetPath,
                      cacheWidth: 420,
                      fit: BoxFit.cover,
                      errorBuilder: (context, _, _) => const ColoredBox(
                        color: Color(0xFF1C1C1C),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
          Positioned(
            right: 14 * u,
            bottom: 12 * u,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: 10 * u,
                vertical: 4 * u,
              ),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.16),
                ),
              ),
              child: Text(
                '9 Screens · 3D View ↗',
                style: PortfolioType.interTight(
                  size: 10.5 * u,
                  weight: 600,
                  color: PortfolioColors.textLight,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTouchTierStage(
    double u,
    List<ProjectAppLink> links,
    bool active, {
    required bool compact,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all((compact ? 16 : 24) * u),
      decoration: BoxDecoration(
        color: const Color(0xFF050505),
        borderRadius: BorderRadius.circular(16 * u),
        border: Border.all(
          color: active
              ? PortfolioColors.burgundy.withValues(alpha: 0.75)
              : Colors.white.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'LIVE GOOGLE PLAY STORE RELEASES',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PortfolioType.archivo(
                    size: (compact ? 9.5 : 10.5) * u,
                    weight: 640,
                    width: 112,
                    color: PortfolioColors.burgundyAccent,
                    letterSpacing: 0.04 * 10.5 * u,
                  ),
                ),
              ),
              SizedBox(width: 8 * u),
              Text(
                '${links.length} APPS',
                style: PortfolioType.archivo(
                  size: 10 * u,
                  weight: 640,
                  width: 110,
                  color: PortfolioColors.statementGrey,
                ),
              ),
            ],
          ),
          SizedBox(height: 14 * u),
          Wrap(
            spacing: 8 * u,
            runSpacing: 8 * u,
            children: links.map((link) {
              return _PlayStorePill(
                u: u,
                link: link,
                compact: compact,
                reducedMotion: widget.reducedMotion,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBlueprintStage(
    double u,
    CaseStudyProject project,
    bool active, {
    required bool compact,
  }) {
    final actions = ref.read(portfolioActionsProvider.notifier);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all((compact ? 18 : 24) * u),
      decoration: BoxDecoration(
        color: const Color(0xFF050505),
        borderRadius: BorderRadius.circular(16 * u),
        border: Border.all(
          color: active
              ? PortfolioColors.burgundy.withValues(alpha: 0.75)
              : Colors.white.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'KEY ENGINEERING HIGHLIGHTS',
            style: PortfolioType.archivo(
              size: (compact ? 9.5 : 10.5) * u,
              weight: 640,
              width: 112,
              color: PortfolioColors.burgundyAccent,
              letterSpacing: 0.04 * 10.5 * u,
            ),
          ),
          SizedBox(height: 14 * u),
          ...project.impactBullets.map((b) {
            return Padding(
              padding: EdgeInsets.only(bottom: 10 * u),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 6 * u),
                    child: Container(
                      width: 5 * u,
                      height: 5 * u,
                      decoration: const BoxDecoration(
                        color: PortfolioColors.burgundyAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  SizedBox(width: 10 * u),
                  Expanded(
                    child: Text(
                      b,
                      style: PortfolioType.interTight(
                        size: (compact ? 13 : 13.5) * u,
                        weight: 500,
                        color: PortfolioColors.textLight.withValues(alpha: 0.88),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          SizedBox(height: 8 * u),
          Wrap(
            spacing: 7 * u,
            runSpacing: 7 * u,
            children: project.stack.map((tech) {
              return Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10 * u,
                  vertical: 5 * u,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(6 * u),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
                child: Text(
                  tech,
                  style: PortfolioType.interTight(
                    size: 11.5 * u,
                    weight: 500,
                    color: PortfolioColors.textLight.withValues(alpha: 0.82),
                  ),
                ),
              );
            }).toList(),
          ),
          if (project.repoUrl != null) ...[
            SizedBox(height: 14 * u),
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => actions.openExternalUrl(project.repoUrl!),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 13 * u,
                    vertical: 7 * u,
                  ),
                  decoration: BoxDecoration(
                    color: PortfolioColors.burgundy.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: PortfolioColors.burgundyAccent.withValues(
                        alpha: 0.7,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BrandIcon(
                        kind: SocialBrandKind.gitHub,
                        size: (compact ? 12.5 : 13.5) * u,
                        color: PortfolioColors.textLight,
                      ),
                      SizedBox(width: 6 * u),
                      Flexible(
                        child: Text(
                          'View Source on GitHub ↗',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: PortfolioType.interTight(
                            size: (compact ? 11.5 : 12) * u,
                            weight: 600,
                            color: PortfolioColors.textLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PlayStorePill extends ConsumerStatefulWidget {
  const _PlayStorePill({
    required this.u,
    required this.link,
    required this.compact,
    required this.reducedMotion,
  });

  final double u;
  final ProjectAppLink link;
  final bool compact;
  final bool reducedMotion;

  @override
  ConsumerState<_PlayStorePill> createState() => _PlayStorePillState();
}

class _PlayStorePillState extends ConsumerState<_PlayStorePill> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final u = widget.u;
    final active = _hovered && !widget.reducedMotion;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => ref
            .read(portfolioActionsProvider.notifier)
            .openExternalUrl(widget.link.url),
        child: AnimatedContainer(
          duration: widget.reducedMotion
              ? Duration.zero
              : const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, active ? -2 * u : 0, 0),
          padding: EdgeInsets.symmetric(
            horizontal: 13 * u,
            vertical: 8 * u,
          ),
          decoration: BoxDecoration(
            color: active
                ? PortfolioColors.burgundy
                : Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(10 * u),
            border: Border.all(
              color: active
                  ? PortfolioColors.burgundyAccent
                  : PortfolioColors.burgundy.withValues(alpha: 0.65),
            ),
          ),
          child: Text(
            '${widget.link.name} ↗',
            style: PortfolioType.interTight(
              size: (widget.compact ? 11.5 : 12.2) * u,
              weight: 600,
              color: PortfolioColors.textLight,
            ),
          ),
        ),
      ),
    );
  }
}

/// Bespoke bilingual EN / Tamil service job-card visual stage for Garage Guys (03).
class _GarageGuysStage extends StatefulWidget {
  const _GarageGuysStage({
    required this.u,
    required this.project,
    required this.active,
    required this.compact,
    required this.reducedMotion,
  });

  final double u;
  final CaseStudyProject project;
  final bool active;
  final bool compact;
  final bool reducedMotion;

  @override
  State<_GarageGuysStage> createState() => _GarageGuysStageState();
}

class _GarageGuysStageState extends State<_GarageGuysStage> {
  bool _tamilMode = false;

  @override
  Widget build(BuildContext context) {
    final u = widget.u;
    final compact = widget.compact;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all((compact ? 16 : 22) * u),
      decoration: BoxDecoration(
        color: const Color(0xFF050505),
        borderRadius: BorderRadius.circular(16 * u),
        border: Border.all(
          color: widget.active
              ? PortfolioColors.burgundy.withValues(alpha: 0.75)
              : Colors.white.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: 8 * u,
              runSpacing: 8 * u,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'BILINGUAL SERVICE JOB-CARD',
                  style: PortfolioType.archivo(
                    size: (compact ? 9.5 : 10.5) * u,
                    weight: 640,
                    width: 112,
                    color: PortfolioColors.burgundyAccent,
                    letterSpacing: 0.04 * 10.5 * u,
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(3 * u),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _LangChip(
                        u: u,
                        label: 'EN',
                        selected: !_tamilMode,
                        onTap: () => setState(() => _tamilMode = false),
                      ),
                      SizedBox(width: 2 * u),
                      _LangChip(
                        u: u,
                        label: 'தமிழ்',
                        selected: _tamilMode,
                        onTap: () => setState(() => _tamilMode = true),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 14 * u),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all((compact ? 14 : 16) * u),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF140408), Color(0xFF0A0A0A)],
              ),
              borderRadius: BorderRadius.circular(12 * u),
              border: Border.all(
                color: PortfolioColors.burgundy.withValues(alpha: 0.65),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    spacing: 8 * u,
                    runSpacing: 6 * u,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        _tamilMode ? 'பதிவு #GG-408' : 'JOB #GG-408',
                        style: PortfolioType.archivo(
                          size: 10.5 * u,
                          weight: 650,
                          width: 110,
                          color: PortfolioColors.statementGrey,
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 9 * u,
                          vertical: 3 * u,
                        ),
                        decoration: BoxDecoration(
                          color: PortfolioColors.burgundy,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          _tamilMode
                              ? 'நிறைவு · WhatsApp PDF'
                              : 'READY · WHATSAPP PDF',
                          style: PortfolioType.archivo(
                            size: 9 * u,
                            weight: 650,
                            width: 108,
                            color: PortfolioColors.textLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10 * u),
                Text(
                  _tamilMode
                      ? 'முழு வாகனப் பராமரிப்பு & எஞ்சின் பரிசோதனை'
                      : 'Periodic Maintenance & Engine Diagnostics',
                  style: PortfolioType.interTight(
                    size: (compact ? 13.5 : 15) * u,
                    weight: 600,
                    color: PortfolioColors.textLight,
                  ),
                ),
                SizedBox(height: 4 * u),
                Text(
                  _tamilMode
                      ? 'Firebase RTDB நிகழ்நேர நிலை + தானியங்கி SMS மற்றும் WhatsApp PDF பில் அனுப்பப்பட்டது.'
                      : 'Firebase RTDB live tracking synced + instant SMS alert & PDF invoice dispatched on WhatsApp.',
                  style: PortfolioType.interTight(
                    size: (compact ? 11.5 : 12.5) * u,
                    weight: 400,
                    color: PortfolioColors.textLight.withValues(alpha: 0.78),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12 * u),
          Wrap(
            spacing: 7 * u,
            runSpacing: 7 * u,
            children: widget.project.stack.map((tech) {
              return Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 9 * u,
                  vertical: 4 * u,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(6 * u),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
                child: Text(
                  tech,
                  style: PortfolioType.interTight(
                    size: 11 * u,
                    weight: 500,
                    color: PortfolioColors.textLight.withValues(alpha: 0.82),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _LangChip extends StatelessWidget {
  const _LangChip({
    required this.u,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final double u;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 9 * u, vertical: 4 * u),
          decoration: BoxDecoration(
            color: selected ? PortfolioColors.burgundy : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: PortfolioType.interTight(
              size: 10.5 * u,
              weight: selected ? 600 : 500,
              color: selected
                  ? PortfolioColors.textLight
                  : PortfolioColors.statementGrey,
            ),
          ),
        ),
      ),
    );
  }
}

/// Bespoke Multi-Ledger Cashflow preview stage for Trackly Pro (04).
class _TracklyWealthStage extends StatelessWidget {
  const _TracklyWealthStage({
    required this.u,
    required this.project,
    required this.active,
    required this.compact,
    required this.reducedMotion,
    this.onOpenRepo,
  });

  final double u;
  final CaseStudyProject project;
  final bool active;
  final bool compact;
  final bool reducedMotion;
  final VoidCallback? onOpenRepo;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all((compact ? 16 : 22) * u),
      decoration: BoxDecoration(
        color: const Color(0xFF050505),
        borderRadius: BorderRadius.circular(16 * u),
        border: Border.all(
          color: active
              ? PortfolioColors.burgundy.withValues(alpha: 0.75)
              : Colors.white.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: 8 * u,
              runSpacing: 8 * u,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'MULTI-LEDGER WEALTH ENGINE',
                  style: PortfolioType.archivo(
                    size: (compact ? 9.5 : 10.5) * u,
                    weight: 640,
                    width: 112,
                    color: PortfolioColors.burgundyAccent,
                    letterSpacing: 0.04 * 10.5 * u,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 8 * u,
                    vertical: 3 * u,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: PortfolioColors.burgundyAccent.withValues(
                        alpha: 0.5,
                      ),
                    ),
                  ),
                  child: Text(
                    'RIVERPOD · LIVE SYNC',
                    style: PortfolioType.archivo(
                      size: 9 * u,
                      weight: 640,
                      width: 108,
                      color: PortfolioColors.textLight,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12 * u),

          // Synced ledger cards + cashflow sparkline
          Container(
            width: double.infinity,
            padding: EdgeInsets.all((compact ? 12 : 16) * u),
            decoration: BoxDecoration(
              color: const Color(0xFF0C0C0C),
              borderRadius: BorderRadius.circular(12 * u),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _LedgerMiniChip(u: u, label: 'Primary', value: '+18.4%'),
                    SizedBox(width: 8 * u),
                    _LedgerMiniChip(u: u, label: 'Shared', value: 'Synced'),
                    SizedBox(width: 8 * u),
                    _LedgerMiniChip(u: u, label: 'Export', value: 'PDF File'),
                  ],
                ),
                SizedBox(height: 12 * u),
                SizedBox(
                  height: (compact ? 58 : 72) * u,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _CashflowSparklinePainter(active: active),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 12 * u),
          Wrap(
            spacing: 8 * u,
            runSpacing: 8 * u,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ...project.stack.take(4).map((tech) {
                return Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 9 * u,
                    vertical: 4 * u,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(6 * u),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Text(
                    tech,
                    style: PortfolioType.interTight(
                      size: 11 * u,
                      weight: 500,
                      color: PortfolioColors.textLight.withValues(alpha: 0.82),
                    ),
                  ),
                );
              }),
              if (onOpenRepo != null)
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: onOpenRepo,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12 * u,
                        vertical: 5 * u,
                      ),
                      decoration: BoxDecoration(
                        color: PortfolioColors.burgundy.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: PortfolioColors.burgundyAccent.withValues(
                            alpha: 0.75,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          BrandIcon(
                            kind: SocialBrandKind.gitHub,
                            size: (compact ? 12 : 13) * u,
                            color: PortfolioColors.textLight,
                          ),
                          SizedBox(width: 6 * u),
                          Flexible(
                            child: Text(
                              'View Source on GitHub ↗',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: PortfolioType.interTight(
                                size: (compact ? 11 : 11.5) * u,
                                weight: 600,
                                color: PortfolioColors.textLight,
                              ),
                            ),
                          ),
                        ],
                      ),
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

class _LedgerMiniChip extends StatelessWidget {
  const _LedgerMiniChip({
    required this.u,
    required this.label,
    required this.value,
  });

  final double u;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8 * u, vertical: 6 * u),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(8 * u),
          border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PortfolioType.archivo(
                size: 8.5 * u,
                weight: 600,
                width: 108,
                color: PortfolioColors.statementGrey,
              ),
            ),
            SizedBox(height: 2 * u),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PortfolioType.interTight(
                size: 11.5 * u,
                weight: 600,
                color: PortfolioColors.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CashflowSparklinePainter extends CustomPainter {
  const _CashflowSparklinePainter({required this.active});

  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, h * 0.35), Offset(w, h * 0.35), gridPaint);
    canvas.drawLine(Offset(0, h * 0.72), Offset(w, h * 0.72), gridPaint);

    final pts = [
      Offset(0, h * 0.78),
      Offset(w * 0.16, h * 0.62),
      Offset(w * 0.32, h * 0.68),
      Offset(w * 0.50, h * 0.42),
      Offset(w * 0.68, h * 0.48),
      Offset(w * 0.84, h * 0.24),
      Offset(w, h * 0.16),
    ];

    final line = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 0; i < pts.length - 1; i++) {
      final p0 = pts[i];
      final p1 = pts[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      line.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final fill = Path.from(line)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          PortfolioColors.burgundyAccent.withValues(alpha: active ? 0.38 : 0.24),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(fill, fillPaint);

    final strokePaint = Paint()
      ..color = PortfolioColors.burgundyAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    canvas.drawPath(line, strokePaint);

    final dotPaint = Paint()
      ..color = PortfolioColors.textLight
      ..style = PaintingStyle.fill;
    canvas.drawCircle(pts.last, 3.6, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _CashflowSparklinePainter oldDelegate) =>
      oldDelegate.active != active;
}

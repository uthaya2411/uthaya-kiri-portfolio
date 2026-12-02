import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/portfolio_tokens.dart';
import '../../../domain/entities/portfolio_entities.dart';
import '../../viewmodels/case_study_modal_viewmodel.dart';
import '../../viewmodels/pointer_mark_viewmodel.dart';
import '../../viewmodels/portfolio_content_viewmodel.dart';
import '../common/brand_icons.dart';
import '../common/motion_3d.dart';
import 'interactive_dialogs.dart';

/// Opens an editorial Case Study modal with swipeable Full-Screen Lightbox & Clean Architecture Flow.
void showCaseStudyModal(
  BuildContext context,
  CaseStudyProject project, {
  int initialScreenshotIndex = 0,
}) {
  final pointerVm =
      ProviderScope.containerOf(context, listen: false).read(
    pointerMarkProvider.notifier,
  );
  pointerVm.pushModal();
  showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.82),
    builder: (_) => _CaseStudyDialog(
      project: project,
      initialScreenshotIndex: initialScreenshotIndex,
    ),
  ).whenComplete(pointerVm.popModal);
}

class _CaseStudyDialog extends ConsumerStatefulWidget {
  const _CaseStudyDialog({
    required this.project,
    this.initialScreenshotIndex = 0,
  });

  final CaseStudyProject project;
  final int initialScreenshotIndex;

  @override
  ConsumerState<_CaseStudyDialog> createState() => _CaseStudyDialogState();
}

class _CaseStudyDialogState extends ConsumerState<_CaseStudyDialog> {
  late final PageController _pageController;
  late final int _initialShot;

  @override
  void initState() {
    super.initState();
    final total = widget.project.screenshots.length;
    _initialShot =
        total == 0 ? 0 : widget.initialScreenshotIndex.clamp(0, total - 1);
    _pageController = PageController(
      initialPage: _initialShot,
      viewportFraction: 0.46,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _jumpToShot(int idx) {
    ref.read(caseStudyModalProvider(_initialShot).notifier).selectShot(idx);
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        idx,
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _openLightbox(int startIdx) async {
    final shots = widget.project.screenshots;
    if (shots.isEmpty) return;
    ref.read(caseStudyModalProvider(_initialShot).notifier).openLightboxAt(
          startIdx,
        );
    await showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.94),
      builder: (_) => _FullscreenScreenshotLightbox(
        shots: shots,
        initialShotKey: _initialShot,
        startIndex: startIdx,
        carouselController: _pageController,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final project = widget.project;
    final modalState = ref.watch(caseStudyModalProvider(_initialShot));
    final vm = ref.read(caseStudyModalProvider(_initialShot).notifier);
    final actions = ref.read(portfolioActionsProvider.notifier);
    final isCompact = MediaQuery.sizeOf(context).width < 520;

    return Dialog(
      backgroundColor: PortfolioColors.ink,
      insetPadding: EdgeInsets.symmetric(
        horizontal: isCompact ? 14 : 28,
        vertical: isCompact ? 16 : 24,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.24)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760, maxHeight: 790),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isCompact ? 18 : 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CASE STUDY ${project.index} · ${project.period.toUpperCase()}',
                          style: PortfolioType.archivo(
                            size: isCompact ? 11 : 12,
                            weight: 640,
                            width: 112,
                            color: PortfolioColors.statementGrey,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          project.title.toUpperCase(),
                          style: PortfolioType.archivo(
                            size: isCompact ? 24 : 30,
                            weight: 680,
                            width: 108,
                            color: PortfolioColors.textLight,
                            height: 1.0,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${project.client}  ·  ${project.category}',
                          style: PortfolioType.interTight(
                            size: isCompact ? 13 : 14,
                            weight: 500,
                            color: PortfolioColors.textLight.withValues(
                              alpha: 0.72,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close,
                      color: PortfolioColors.textLight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: PortfolioColors.burgundy,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      project.headlineMetric,
                      style: PortfolioType.archivo(
                        size: 12,
                        weight: 620,
                        width: 108,
                        color: PortfolioColors.textLight,
                      ),
                    ),
                  ),

                  // Modal Tab Switcher: safe on narrow screens (iPhone SE) via FittedBox
                  if (project.architectureLayers.isNotEmpty)
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.14),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _ModalTabChip(
                              label: 'Case Study Brief',
                              selected: modalState.activeTab == 0,
                              onTap: () => vm.selectTab(0),
                            ),
                            const SizedBox(width: 4),
                            _ModalTabChip(
                              label: 'Architecture Flow',
                              selected: modalState.activeTab == 1,
                              onTap: () => vm.selectTab(1),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 22),
              Divider(color: Colors.white.withValues(alpha: 0.14), height: 1),
              const SizedBox(height: 22),

              if (modalState.activeTab == 1 &&
                  project.architectureLayers.isNotEmpty)
                _ArchitectureFlowTab(
                  project: project,
                  selectedLayerIndex: modalState.selectedLayerIndex.clamp(
                    0,
                    project.architectureLayers.length - 1,
                  ),
                  onSelectLayer: vm.selectArchitectureLayer,
                )
              else ...[
                if (project.screenshots.isNotEmpty) ...[
                  _buildScreenshotShowcase(
                    project.screenshots,
                    modalState,
                    isCompact: isCompact,
                  ),
                  const SizedBox(height: 24),
                  Divider(
                    color: Colors.white.withValues(alpha: 0.14),
                    height: 1,
                  ),
                  const SizedBox(height: 22),
                ],
                if (project.appLinks.isNotEmpty) ...[
                  _buildAppLinksSection(project.appLinks),
                  const SizedBox(height: 24),
                  Divider(
                    color: Colors.white.withValues(alpha: 0.14),
                    height: 1,
                  ),
                  const SizedBox(height: 22),
                ],
                _FrameworkBlock(
                  step: '01 / CONTEXT & STAKES',
                  body: project.stakes,
                ),
                _FrameworkBlock(
                  step: '02 / CONSTRAINTS',
                  body: project.constraints,
                ),
                _FrameworkListBlock(
                  step: '03 / ARCHITECTURE & KEY DECISIONS',
                  bullets: project.decisions,
                ),
                _FrameworkListBlock(
                  step: '04 / MEASURABLE OUTCOME',
                  bullets: project.impactBullets,
                  highlight: true,
                ),
                Text(
                  '05 / STACK & DELIVERABLES',
                  style: PortfolioType.archivo(
                    size: 11.5,
                    weight: 640,
                    width: 112,
                    color: PortfolioColors.statementGrey,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: project.stack.map((tech) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.14),
                        ),
                      ),
                      child: Text(
                        tech,
                        style: PortfolioType.interTight(
                          size: 12.5,
                          weight: 500,
                          color: PortfolioColors.textLight,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],

              const SizedBox(height: 28),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (project.repoUrl != null)
                    OutlinedButton.icon(
                      onPressed: () =>
                          actions.openExternalUrl(project.repoUrl!),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.24),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        shape: const StadiumBorder(),
                      ),
                      icon: const BrandIcon(
                        kind: SocialBrandKind.gitHub,
                        size: 14,
                        color: PortfolioColors.textLight,
                      ),
                      label: Text(
                        'GitHub Repo ↗',
                        style: PortfolioType.interTight(
                          size: 13,
                          weight: 600,
                          color: PortfolioColors.textLight,
                        ),
                      ),
                    ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(
                          'Close',
                          style: PortfolioType.interTight(
                            size: 13.5,
                            weight: 500,
                            color: PortfolioColors.statementGrey,
                          ),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          showPortfolioContactModal(
                            context,
                            title: 'Discuss Similar Scope',
                            subtitle:
                                'Interested in an architecture or delivery outcome like ${project.title}? Share your timeline.',
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: PortfolioColors.burgundy,
                          foregroundColor: PortfolioColors.textLight,
                          padding: EdgeInsets.symmetric(
                            horizontal: isCompact ? 16 : 20,
                            vertical: 12,
                          ),
                          shape: const StadiumBorder(),
                          elevation: 0,
                        ),
                        child: Text(
                          isCompact
                              ? 'Inquire ↗'
                              : 'Inquire About Similar Work ↗',
                          style: PortfolioType.interTight(
                            size: 13.5,
                            weight: 600,
                            color: PortfolioColors.textLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScreenshotShowcase(
    List<ProjectScreenshot> shots,
    CaseStudyModalUiState modalState, {
    required bool isCompact,
  }) {
    final activeShot = modalState.activeShotIndex.clamp(0, shots.length - 1);
    final current = shots[activeShot];
    final reduced = MediaQuery.disableAnimationsOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '3D APPLICATION SHOWCASE (${activeShot + 1} / ${shots.length})',
              style: PortfolioType.archivo(
                size: isCompact ? 10.5 : 11.5,
                weight: 640,
                width: 112,
                color: PortfolioColors.statementGrey,
                letterSpacing: 0.6,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => _openLightbox(activeShot),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: PortfolioColors.burgundy.withValues(alpha: 0.3),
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
                          const Icon(
                            Icons.open_in_full_rounded,
                            size: 12,
                            color: PortfolioColors.textLight,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Full Screen',
                            style: PortfolioType.interTight(
                              size: 11.5,
                              weight: 600,
                              color: PortfolioColors.textLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                _StepIconButton(
                  icon: Icons.arrow_back,
                  enabled: activeShot > 0,
                  onTap: () => _jumpToShot(activeShot - 1),
                ),
                const SizedBox(width: 8),
                _StepIconButton(
                  icon: Icons.arrow_forward,
                  enabled: activeShot < shots.length - 1,
                  onTap: () => _jumpToShot(activeShot + 1),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF0A0A0A),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          ),
          child: Column(
            children: [
              SizedBox(
                height: isCompact ? 290 : 360,
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context).copyWith(
                    dragDevices: {
                      PointerDeviceKind.touch,
                      PointerDeviceKind.mouse,
                      PointerDeviceKind.trackpad,
                    },
                  ),
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: shots.length,
                    onPageChanged: (idx) => ref
                        .read(caseStudyModalProvider(_initialShot).notifier)
                        .selectShot(idx),
                    itemBuilder: (context, i) {
                      return AnimatedBuilder(
                        animation: _pageController,
                        builder: (context, child) {
                          double diff = (i - activeShot).toDouble();
                          if (_pageController.hasClients &&
                              _pageController.position.haveDimensions) {
                            diff =
                                i -
                                (_pageController.page ?? activeShot.toDouble());
                          }
                          final clamped = diff.clamp(-1.5, 1.5);
                          final rotY = reduced ? 0.0 : clamped * 0.42;
                          final scale = (1.0 - clamped.abs() * 0.18).clamp(
                            0.76,
                            1.0,
                          );
                          final opacity = (1.0 - clamped.abs() * 0.42).clamp(
                            0.35,
                            1.0,
                          );

                          final matrix = Matrix4.identity()
                            ..setEntry(3, 2, 0.0016)
                            ..rotateY(rotY)
                            ..scaleByDouble(scale, scale, 1.0, 1.0);

                          return Opacity(
                            opacity: opacity,
                            child: Transform(
                              alignment: Alignment.center,
                              transform: matrix,
                              child: child,
                            ),
                          );
                        },
                        child: Center(
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: GestureDetector(
                              onTap: () {
                                if (i == activeShot) {
                                  _openLightbox(i);
                                } else {
                                  _jumpToShot(i);
                                }
                              },
                              child: PerspectiveTiltCard(
                                reducedMotion: reduced || i != activeShot,
                                maxTiltRadians: 0.09,
                                hoverScale: 1.03,
                                borderRadius: BorderRadius.circular(12),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: i == activeShot
                                            ? PortfolioColors.burgundyAccent
                                            : Colors.white.withValues(
                                                alpha: 0.12,
                                              ),
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Image.asset(
                                      shots[i].assetPath,
                                      fit: BoxFit.contain,
                                      errorBuilder: (context, _, _) =>
                                          Container(
                                        width: 190,
                                        color: const Color(0xFF1A1A1A),
                                        child: const Center(
                                          child: Icon(
                                            Icons.phone_iphone,
                                            color: PortfolioColors.statementGrey,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                current.title,
                style: PortfolioType.interTight(
                  size: 15,
                  weight: 600,
                  color: PortfolioColors.textLight,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${current.description}  ·  Tap centered screen to zoom',
                textAlign: TextAlign.center,
                style: PortfolioType.interTight(
                  size: 12.5,
                  weight: 400,
                  color: PortfolioColors.statementGrey,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 64,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: shots.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final selected = i == activeShot;
              return GestureDetector(
                onTap: () => _jumpToShot(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 48,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(
                      color: selected
                          ? PortfolioColors.burgundyAccent
                          : Colors.white.withValues(alpha: 0.16),
                      width: selected ? 1.5 : 1,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: Image.asset(
                      shots[i].assetPath,
                      fit: BoxFit.cover,
                      errorBuilder: (context, _, _) => const ColoredBox(
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAppLinksSection(List<ProjectAppLink> links) {
    final actions = ref.read(portfolioActionsProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'LIVE GOOGLE PLAY RELEASES (${links.length})',
          style: PortfolioType.archivo(
            size: 11.5,
            weight: 640,
            width: 112,
            color: PortfolioColors.statementGrey,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: links.map((link) {
            return MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => actions.openExternalUrl(link.url),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: PortfolioColors.burgundy.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: PortfolioColors.burgundy.withValues(alpha: 0.85),
                    ),
                  ),
                  child: Text(
                    '${link.name} ↗',
                    style: PortfolioType.interTight(
                      size: 12.5,
                      weight: 600,
                      color: PortfolioColors.textLight,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _ModalTabChip extends StatelessWidget {
  const _ModalTabChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? PortfolioColors.burgundy : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: PortfolioType.interTight(
              size: 12,
              weight: selected ? 600 : 500,
              color: selected
                  ? PortfolioColors.textLight
                  : Colors.white.withValues(alpha: 0.72),
            ),
          ),
        ),
      ),
    );
  }
}

/// Interactive Clean Architecture / MVVM Layer Flow diagram inside CaseStudyModal.
class _ArchitectureFlowTab extends StatelessWidget {
  const _ArchitectureFlowTab({
    required this.project,
    required this.selectedLayerIndex,
    required this.onSelectLayer,
  });

  final CaseStudyProject project;
  final int selectedLayerIndex;
  final ValueChanged<int> onSelectLayer;

  @override
  Widget build(BuildContext context) {
    final layers = project.architectureLayers;
    final activeLayer = layers[selectedLayerIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CLEAN ARCHITECTURE · INTERACTIVE LAYER FLOW',
          style: PortfolioType.archivo(
            size: 11.5,
            weight: 640,
            width: 112,
            color: PortfolioColors.burgundyAccent,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Select any architectural layer below to inspect production responsibilities and design trade-offs.',
          style: PortfolioType.interTight(
            size: 13.5,
            weight: 400,
            color: PortfolioColors.textLight.withValues(alpha: 0.75),
          ),
        ),
        const SizedBox(height: 18),

        ...List.generate(layers.length, (i) {
          final layer = layers[i];
          final selected = i == selectedLayerIndex;

          return Column(
            children: [
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => onSelectLayer(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? PortfolioColors.burgundy.withValues(alpha: 0.28)
                          : const Color(0xFF0A0A0A),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected
                            ? PortfolioColors.burgundyAccent
                            : Colors.white.withValues(alpha: 0.14),
                        width: selected ? 1.4 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: selected
                                ? PortfolioColors.burgundy
                                : Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              layer.layerNumber,
                              style: PortfolioType.archivo(
                                size: 11,
                                weight: 700,
                                width: 110,
                                color: PortfolioColors.textLight,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                layer.layerName.toUpperCase(),
                                style: PortfolioType.archivo(
                                  size: 10.5,
                                  weight: 640,
                                  width: 110,
                                  color: selected
                                      ? PortfolioColors.burgundyAccent
                                      : PortfolioColors.statementGrey,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                layer.moduleTitle,
                                style: PortfolioType.interTight(
                                  size: 14,
                                  weight: 600,
                                  color: PortfolioColors.textLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          selected
                              ? Icons.radio_button_checked
                              : Icons.arrow_forward_ios_rounded,
                          size: 14,
                          color: selected
                              ? PortfolioColors.burgundyAccent
                              : PortfolioColors.statementGrey,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (i < layers.length - 1)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Icon(
                    Icons.arrow_downward_rounded,
                    size: 14,
                    color: PortfolioColors.burgundyAccent.withValues(alpha: 0.75),
                  ),
                ),
            ],
          );
        }),

        const SizedBox(height: 18),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF0E0507),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: PortfolioColors.burgundy.withValues(alpha: 0.75),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'LAYER ${activeLayer.layerNumber} BLUEPRINT · ${activeLayer.layerName.toUpperCase()}',
                style: PortfolioType.archivo(
                  size: 10.5,
                  weight: 640,
                  width: 112,
                  color: PortfolioColors.burgundyAccent,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                activeLayer.responsibility,
                style: PortfolioType.interTight(
                  size: 13.5,
                  weight: 500,
                  color: PortfolioColors.textLight,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PRODUCTION TRADE-OFF',
                      style: PortfolioType.archivo(
                        size: 9.5,
                        weight: 640,
                        width: 110,
                        color: PortfolioColors.statementGrey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      activeLayer.tradeoff,
                      style: PortfolioType.interTight(
                        size: 13,
                        weight: 400,
                        color: PortfolioColors.textLight.withValues(alpha: 0.85),
                        height: 1.42,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: activeLayer.technologies.map((tech) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: PortfolioColors.burgundy.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: PortfolioColors.burgundyAccent.withValues(
                          alpha: 0.6,
                        ),
                      ),
                    ),
                    child: Text(
                      tech,
                      style: PortfolioType.interTight(
                        size: 11.5,
                        weight: 600,
                        color: PortfolioColors.textLight,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Full-screen interactive screenshot lightbox supporting touch/mouse left-right swipes,
/// pinch/scroll zoom, keyboard arrows, and dot navigation synced with [caseStudyModalProvider].
class _FullscreenScreenshotLightbox extends ConsumerStatefulWidget {
  const _FullscreenScreenshotLightbox({
    required this.shots,
    required this.initialShotKey,
    required this.startIndex,
    required this.carouselController,
  });

  final List<ProjectScreenshot> shots;
  final int initialShotKey;
  final int startIndex;
  final PageController carouselController;

  @override
  ConsumerState<_FullscreenScreenshotLightbox> createState() =>
      _FullscreenScreenshotLightboxState();
}

class _FullscreenScreenshotLightboxState
    extends ConsumerState<_FullscreenScreenshotLightbox> {
  late final PageController _lightboxController;

  @override
  void initState() {
    super.initState();
    _lightboxController = PageController(
      initialPage: widget.startIndex.clamp(0, widget.shots.length - 1),
    );
  }

  @override
  void dispose() {
    _lightboxController.dispose();
    super.dispose();
  }

  void _syncIndex(int idx) {
    final clamped = idx.clamp(0, widget.shots.length - 1);
    ref
        .read(caseStudyModalProvider(widget.initialShotKey).notifier)
        .stepLightbox(clamped);
    if (widget.carouselController.hasClients) {
      widget.carouselController.animateToPage(
        clamped,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _animateTo(int nextIndex) {
    final clamped = nextIndex.clamp(0, widget.shots.length - 1);
    if (_lightboxController.hasClients) {
      _lightboxController.animateToPage(
        clamped,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      _syncIndex(clamped);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeIdx = ref
        .watch(caseStudyModalProvider(widget.initialShotKey))
        .lightboxShotIndex
        .clamp(0, widget.shots.length - 1);
    final shot = widget.shots[activeIdx];
    final isCompact = MediaQuery.sizeOf(context).width < 520;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _animateTo(activeIdx - 1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _animateTo(activeIdx + 1),
      },
      child: Focus(
        autofocus: true,
        child: Dialog.fullscreen(
          backgroundColor: const Color(0xF4040404),
          child: SafeArea(
            child: Column(
              children: [
                // Top Lightbox Header Bar
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isCompact ? 16 : 24,
                    vertical: isCompact ? 12 : 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'LIGHTBOX INSPECTION · SCREEN ${activeIdx + 1} / ${widget.shots.length}',
                              style: PortfolioType.archivo(
                                size: isCompact ? 10 : 11,
                                weight: 640,
                                width: 112,
                                color: PortfolioColors.burgundyAccent,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${shot.title} — ${shot.description}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: PortfolioType.interTight(
                                size: isCompact ? 14 : 16,
                                weight: 600,
                                color: PortfolioColors.textLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.08),
                        ),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: PortfolioColors.textLight,
                        ),
                      ),
                    ],
                  ),
                ),

                // Swipeable Main Viewport (Left/Right touch & mouse swipe + Zoom)
                Expanded(
                  child: Stack(
                    children: [
                      ScrollConfiguration(
                        behavior: ScrollConfiguration.of(context).copyWith(
                          dragDevices: {
                            PointerDeviceKind.touch,
                            PointerDeviceKind.mouse,
                            PointerDeviceKind.trackpad,
                          },
                        ),
                        child: PageView.builder(
                          controller: _lightboxController,
                          itemCount: widget.shots.length,
                          onPageChanged: _syncIndex,
                          itemBuilder: (context, i) {
                            final item = widget.shots[i];
                            return Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: isCompact ? 16 : 64,
                                vertical: 8,
                              ),
                              child: InteractiveViewer(
                                minScale: 1.0,
                                maxScale: 3.5,
                                child: Center(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(18),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: PortfolioColors.burgundyAccent
                                              .withValues(alpha: 0.75),
                                          width: 1.5,
                                        ),
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                      child: Image.asset(
                                        item.assetPath,
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, _, _) => const Icon(
                                          Icons.phone_iphone,
                                          size: 72,
                                          color: PortfolioColors.statementGrey,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      if (!isCompact) ...[
                        Positioned(
                          left: 18,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            widthFactor: 1.0,
                            child: _StepIconButton(
                              icon: Icons.arrow_back,
                              enabled: activeIdx > 0,
                              onTap: () => _animateTo(activeIdx - 1),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 18,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            widthFactor: 1.0,
                            child: _StepIconButton(
                              icon: Icons.arrow_forward,
                              enabled: activeIdx < widget.shots.length - 1,
                              onTap: () => _animateTo(activeIdx + 1),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Bottom Swipe Dots + Navigation Controls
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    isCompact ? 16 : 24,
                    8,
                    isCompact ? 16 : 24,
                    isCompact ? 14 : 18,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (isCompact) ...[
                            _StepIconButton(
                              icon: Icons.arrow_back,
                              enabled: activeIdx > 0,
                              onTap: () => _animateTo(activeIdx - 1),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Flexible(
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              alignment: WrapAlignment.center,
                              children: List.generate(widget.shots.length, (i) {
                                final selected = i == activeIdx;
                                return GestureDetector(
                                  onTap: () => _animateTo(i),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    width: selected ? 20 : 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? PortfolioColors.burgundyAccent
                                          : Colors.white.withValues(alpha: 0.28),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                          if (isCompact) ...[
                            const SizedBox(width: 12),
                            _StepIconButton(
                              icon: Icons.arrow_forward,
                              enabled: activeIdx < widget.shots.length - 1,
                              onTap: () => _animateTo(activeIdx + 1),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Swipe left or right to browse · Pinch / scroll to zoom · Esc to close',
                        textAlign: TextAlign.center,
                        style: PortfolioType.interTight(
                          size: isCompact ? 11 : 12,
                          weight: 500,
                          color: PortfolioColors.statementGrey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepIconButton extends StatelessWidget {
  const _StepIconButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: enabled ? 0.08 : 0.02),
          border: Border.all(
            color: Colors.white.withValues(alpha: enabled ? 0.35 : 0.12),
          ),
        ),
        child: Icon(
          icon,
          size: 16,
          color: enabled
              ? PortfolioColors.textLight
              : PortfolioColors.statementGrey.withValues(alpha: 0.4),
        ),
      ),
    );
  }
}

class _FrameworkBlock extends StatelessWidget {
  const _FrameworkBlock({required this.step, required this.body});

  final String step;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            step,
            style: PortfolioType.archivo(
              size: 11.5,
              weight: 640,
              width: 112,
              color: PortfolioColors.statementGrey,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: PortfolioType.interTight(
              size: 14,
              weight: 400,
              color: PortfolioColors.textLight.withValues(alpha: 0.88),
              height: 1.48,
            ),
          ),
        ],
      ),
    );
  }
}

class _FrameworkListBlock extends StatelessWidget {
  const _FrameworkListBlock({
    required this.step,
    required this.bullets,
    this.highlight = false,
  });

  final String step;
  final List<String> bullets;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            step,
            style: PortfolioType.archivo(
              size: 11.5,
              weight: 640,
              width: 112,
              color: PortfolioColors.statementGrey,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 8),
          ...bullets.map(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: highlight
                            ? PortfolioColors.textLight
                            : PortfolioColors.statementGrey,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      b,
                      style: PortfolioType.interTight(
                        size: 14,
                        weight: highlight ? 500 : 400,
                        color: highlight
                            ? PortfolioColors.textLight
                            : PortfolioColors.textLight.withValues(alpha: 0.84),
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

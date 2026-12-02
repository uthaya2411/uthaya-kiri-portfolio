import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/portfolio_tokens.dart';
import '../../viewmodels/portfolio_content_viewmodel.dart';
import '../../viewmodels/portfolio_navigation_viewmodel.dart';
import 'editorial_painters.dart';

/// Compact left-attached floating navigation rail with a vertical burgundy
/// scroll-progress indicator. Slides in smoothly once scrolled past the hero.
class StickyFloatingNav extends ConsumerWidget {
  const StickyFloatingNav({
    super.key,
    required this.u,
    required this.isMobile,
    required this.reducedMotion,
    required this.onNavSelect,
    this.isBottomBar = false,
    this.onCommandPaletteTap,
    this.scrollProgressListenable,
  });

  final double u;
  final bool isMobile;
  final bool isBottomBar;
  final bool reducedMotion;
  final ValueChanged<int> onNavSelect;
  final VoidCallback? onCommandPaletteTap;
  final ValueListenable<double>? scrollProgressListenable;

  static const List<String> _shortCodes = ['01', '02', '03', '04'];

  Widget _buildProgressFill(WidgetRef ref, {required bool horizontal}) {
    Widget buildFraction(double progress) {
      final factor = progress.clamp(0.04, 1.0);
      return FractionallySizedBox(
        widthFactor: horizontal ? factor : 1.0,
        heightFactor: horizontal ? 1.0 : factor,
        child: const ColoredBox(color: PortfolioColors.burgundyAccent),
      );
    }

    return ColoredBox(
      color: Colors.white.withValues(alpha: 0.08),
      child: Align(
        alignment: horizontal ? Alignment.centerLeft : Alignment.topCenter,
        child: scrollProgressListenable != null
            ? ValueListenableBuilder<double>(
                valueListenable: scrollProgressListenable!,
                builder: (_, progress, _) => buildFraction(progress),
              )
            : buildFraction(
                ref.watch(
                  portfolioNavigationProvider.select((s) => s.scrollProgress),
                ),
              ),
      ),
    );
  }

  Widget _buildBottomActionButton({
    required double barU,
    required String tooltip,
    required String label,
    required VoidCallback onTap,
    IconData? icon,
    bool accent = false,
  }) {
    return Tooltip(
      message: tooltip,
      waitDuration: const Duration(milliseconds: 350),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: (isMobile ? 9 : 11) * barU,
              vertical: 8 * barU,
            ),
            decoration: BoxDecoration(
              color: accent
                  ? PortfolioColors.burgundy.withValues(alpha: 0.38)
                  : Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10 * barU),
              border: Border.all(
                color: accent
                    ? PortfolioColors.burgundyAccent.withValues(alpha: 0.72)
                    : Colors.white.withValues(alpha: 0.18),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: (isMobile ? 13 : 13.5) * barU,
                    color: PortfolioColors.textLight,
                  ),
                  SizedBox(width: 4 * barU),
                ],
                Text(
                  label,
                  style: PortfolioType.archivo(
                    size: (isMobile ? 10.5 : 10.5) * barU,
                    weight: 650,
                    width: 108,
                    color: PortfolioColors.textLight,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDockedBottomNavBar({
    required BuildContext context,
    required WidgetRef ref,
    required bool visible,
    required int targetIndex,
    required List<String> tabs,
    required Duration animDuration,
  }) {
    final barU = isMobile ? u.clamp(0.90, 1.12) : 1.0;
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedSlide(
        duration: animDuration,
        curve: Curves.easeOutCubic,
        offset: visible ? Offset.zero : const Offset(0, 1.05),
        child: AnimatedOpacity(
          duration: animDuration,
          opacity: visible ? 1.0 : 0.0,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xF5090909),
              border: Border(
                top: BorderSide(
                  color: PortfolioColors.burgundy.withValues(alpha: 0.78),
                  width: 1.0,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.52),
                  blurRadius: 18,
                  offset: const Offset(0, -6),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 2.5,
                    width: double.infinity,
                    child: _buildProgressFill(ref, horizontal: true),
                  ),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 780),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: (isMobile ? 8 : 20) * barU,
                          vertical: 7 * barU,
                        ),
                        child: Row(
                          children: [
                            ...List.generate(tabs.length, (i) {
                              final selected = i == targetIndex;
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 2.5 * barU,
                                  ),
                                  child: MouseRegion(
                                    cursor: SystemMouseCursors.click,
                                    child: GestureDetector(
                                      onTap: () => onNavSelect(i),
                                      behavior: HitTestBehavior.opaque,
                                      child: AnimatedContainer(
                                        duration: reducedMotion
                                            ? Duration.zero
                                            : const Duration(milliseconds: 160),
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 4 * barU,
                                          vertical: 6 * barU,
                                        ),
                                        decoration: BoxDecoration(
                                          color: selected
                                              ? PortfolioColors.burgundy
                                              : Colors.transparent,
                                          borderRadius:
                                              BorderRadius.circular(10 * barU),
                                        ),
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                _shortCodes[i],
                                                style: PortfolioType.archivo(
                                                  size: 9.5 * barU,
                                                  weight: 700,
                                                  width: 110,
                                                  color: selected
                                                      ? PortfolioColors.textLight
                                                      : PortfolioColors
                                                          .burgundyAccent,
                                                ),
                                              ),
                                              SizedBox(height: 1.5 * barU),
                                              Text(
                                                tabs[i],
                                                style: PortfolioType.interTight(
                                                  size: 11 * barU,
                                                  weight: selected ? 600 : 500,
                                                  color: selected
                                                      ? PortfolioColors.textLight
                                                      : Colors.white.withValues(
                                                          alpha: 0.80,
                                                        ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                            Container(
                              width: 1,
                              height: 26 * barU,
                              margin: EdgeInsets.symmetric(
                                horizontal: (isMobile ? 4 : 8) * barU,
                              ),
                              color: Colors.white.withValues(alpha: 0.14),
                            ),
                            if (onCommandPaletteTap != null) ...[
                              _buildBottomActionButton(
                                barU: barU,
                                tooltip: 'Command Palette (⌘K / Ctrl+K)',
                                label: isMobile ? '⌘' : '⌘K',
                                accent: true,
                                onTap: onCommandPaletteTap!,
                              ),
                              SizedBox(width: (isMobile ? 5 : 8) * barU),
                            ],
                            _buildBottomActionButton(
                              barU: barU,
                              tooltip: 'Download Resume (PDF)',
                              icon: Icons.download_rounded,
                              label: isMobile ? 'CV' : 'CV PDF',
                              onTap: () => ref
                                  .read(portfolioActionsProvider.notifier)
                                  .downloadResume(),
                            ),
                          ],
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
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visible = ref.watch(
      portfolioNavigationProvider.select((s) => s.showStickyNav),
    );
    final activeIndex = ref.watch(
      portfolioNavigationProvider.select((s) => s.activeNavIndex),
    );
    final hoveredIndex = ref.watch(
      portfolioNavigationProvider.select((s) => s.hoveredStickyNavIndex),
    );

    final animDuration = reducedMotion
        ? Duration.zero
        : const Duration(milliseconds: 240);
    final targetIndex = hoveredIndex ?? activeIndex;
    final tabs = PortfolioNavigationViewModel.navLabels;

    if (isBottomBar) {
      return _buildDockedBottomNavBar(
        context: context,
        ref: ref,
        visible: visible,
        targetIndex: targetIndex,
        tabs: tabs,
        animDuration: animDuration,
      );
    }

    final railWidth = isMobile ? 42 * u : 50 * u;
    final outerPadLeft = 8 * u;
    final outerPadY = (isMobile ? 10 : 14) * u;
    final radius = BorderRadius.circular((isMobile ? 14 : 16) * u);

    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedSlide(
        duration: animDuration,
        curve: Curves.easeOutCubic,
        offset: visible ? Offset.zero : const Offset(-1.15, 0),
        child: AnimatedOpacity(
          duration: animDuration,
          opacity: visible ? 1.0 : 0.0,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              outerPadLeft,
              outerPadY,
              10 * u,
              outerPadY,
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: Container(
                width: railWidth,
                decoration: BoxDecoration(
                  color: const Color(0xEA090909),
                  borderRadius: radius,
                  border: Border.all(
                    color: PortfolioColors.burgundy.withValues(alpha: 0.72),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.48),
                      blurRadius: 20,
                      offset: const Offset(4, 8),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        2.5 + (isMobile ? 5 : 7) * u,
                        (isMobile ? 10 : 14) * u,
                        (isMobile ? 5 : 7) * u,
                        (isMobile ? 10 : 14) * u,
                      ),
                      child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: GestureDetector(
                                onTap: () => onNavSelect(0),
                                behavior: HitTestBehavior.opaque,
                                child: Container(
                                  width: (isMobile ? 24 : 28) * u,
                                  height: (isMobile ? 24 : 28) * u,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF141414),
                                    borderRadius: BorderRadius.circular(7 * u),
                                    border: Border.all(
                                      color: PortfolioColors.burgundy
                                          .withValues(alpha: 0.85),
                                    ),
                                  ),
                                  child: Center(
                                    child: CustomPaint(
                                      size: Size(14 * u, 12 * u),
                                      painter: const UthayaMarkPainter(
                                        color: PortfolioColors.textLight,
                                        accentColor:
                                            PortfolioColors.burgundyAccent,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: (isMobile ? 8 : 10) * u),
                            Container(
                              height: 1,
                              color: Colors.white.withValues(alpha: 0.1),
                            ),
                            SizedBox(height: (isMobile ? 6 : 8) * u),
                            ...List.generate(tabs.length, (i) {
                              final selected = i == targetIndex;
                              return Padding(
                                padding: EdgeInsets.only(bottom: 4 * u),
                                child: Tooltip(
                                  message: tabs[i],
                                  waitDuration:
                                      const Duration(milliseconds: 350),
                                  child: MouseRegion(
                                    cursor: SystemMouseCursors.click,
                                    onEnter: (_) => ref
                                        .read(
                                          portfolioNavigationProvider.notifier,
                                        )
                                        .setHoveredStickyNav(i),
                                    onExit: (_) => ref
                                        .read(
                                          portfolioNavigationProvider.notifier,
                                        )
                                        .setHoveredStickyNav(null),
                                    child: GestureDetector(
                                      onTap: () => onNavSelect(i),
                                      behavior: HitTestBehavior.opaque,
                                      child: AnimatedContainer(
                                        duration: reducedMotion
                                            ? Duration.zero
                                            : const Duration(milliseconds: 160),
                                        width: double.infinity,
                                        padding: EdgeInsets.symmetric(
                                          vertical: (isMobile ? 6 : 6.5) * u,
                                          horizontal: 2 * u,
                                        ),
                                        decoration: BoxDecoration(
                                          color: selected
                                              ? PortfolioColors.burgundy
                                              : Colors.transparent,
                                          borderRadius:
                                              BorderRadius.circular(7 * u),
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              _shortCodes[i],
                                              style: PortfolioType.archivo(
                                                size: (isMobile ? 9.5 : 8.5) * u,
                                                weight: 700,
                                                width: 110,
                                                color: selected
                                                    ? PortfolioColors.textLight
                                                    : PortfolioColors
                                                        .burgundyAccent,
                                              ),
                                            ),
                                            if (!isMobile) ...[
                                              SizedBox(height: 1.5 * u),
                                              FittedBox(
                                                fit: BoxFit.scaleDown,
                                                child: Text(
                                                  tabs[i],
                                                  style:
                                                      PortfolioType.interTight(
                                                    size: 9.5 * u,
                                                    weight: selected
                                                        ? 600
                                                        : 500,
                                                    color: selected
                                                        ? PortfolioColors
                                                            .textLight
                                                        : Colors.white
                                                            .withValues(
                                                            alpha: 0.78,
                                                          ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                            SizedBox(height: 2 * u),
                            Container(
                              height: 1,
                              color: Colors.white.withValues(alpha: 0.1),
                            ),
                            SizedBox(height: 6 * u),
                            if (onCommandPaletteTap != null) ...[
                              Tooltip(
                                message: 'Command Palette (⌘K / Ctrl+K)',
                                waitDuration: const Duration(milliseconds: 350),
                                child: MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: GestureDetector(
                                    onTap: onCommandPaletteTap,
                                    child: Container(
                                      width: double.infinity,
                                      padding: EdgeInsets.symmetric(
                                        vertical: (isMobile ? 5.5 : 5) * u,
                                      ),
                                      decoration: BoxDecoration(
                                        color: PortfolioColors.burgundy
                                            .withValues(alpha: 0.35),
                                        borderRadius:
                                            BorderRadius.circular(7 * u),
                                        border: Border.all(
                                          color: PortfolioColors.burgundyAccent
                                              .withValues(alpha: 0.65),
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          isMobile ? '⌘' : '⌘K',
                                          style: PortfolioType.archivo(
                                            size: (isMobile ? 10 : 8.8) * u,
                                            weight: 650,
                                            width: 108,
                                            color: PortfolioColors.textLight,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 5 * u),
                            ],
                            Tooltip(
                              message: 'Download Resume (PDF)',
                              waitDuration: const Duration(milliseconds: 350),
                              child: MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: GestureDetector(
                                  onTap: () => ref
                                      .read(portfolioActionsProvider.notifier)
                                      .downloadResume(),
                                  child: Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(
                                      vertical: (isMobile ? 6 : 5.5) * u,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.08,
                                      ),
                                      borderRadius:
                                          BorderRadius.circular(7 * u),
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.18,
                                        ),
                                      ),
                                    ),
                                    child: Center(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.download_rounded,
                                            size: (isMobile ? 13 : 12.5) * u,
                                            color: PortfolioColors.textLight,
                                          ),
                                          SizedBox(height: 1 * u),
                                          Text(
                                            'CV',
                                            style: PortfolioType.archivo(
                                              size: (isMobile ? 8.5 : 8) * u,
                                              weight: 650,
                                              width: 108,
                                              color: PortfolioColors.textLight,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: 2.5,
                      child: _buildProgressFill(ref, horizontal: false),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

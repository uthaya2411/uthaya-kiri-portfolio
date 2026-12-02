import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Navigation and scroll-progress state shared across Hero, StickyNav, Statement, and Trust.
class NavigationUiState {
  const NavigationUiState({
    this.activeNavIndex = 0,
    this.scrollOffset = 0.0,
    this.scrollProgress = 0.0,
    this.showStickyNav = false,
    this.statementProgress = 0.0,
    this.heroBottomViewportY = 900.0,
    this.trustTriggered = false,
    this.hoveredHeroNavIndex,
    this.hoveredStickyNavIndex,
  });

  final int activeNavIndex;
  final double scrollOffset;
  final double scrollProgress;
  final bool showStickyNav;
  final double statementProgress;
  final double heroBottomViewportY;
  final bool trustTriggered;
  final int? hoveredHeroNavIndex;
  final int? hoveredStickyNavIndex;

  NavigationUiState copyWith({
    int? activeNavIndex,
    double? scrollOffset,
    double? scrollProgress,
    bool? showStickyNav,
    double? statementProgress,
    double? heroBottomViewportY,
    bool? trustTriggered,
    int? Function()? hoveredHeroNavIndex,
    int? Function()? hoveredStickyNavIndex,
  }) {
    return NavigationUiState(
      activeNavIndex: activeNavIndex ?? this.activeNavIndex,
      scrollOffset: scrollOffset ?? this.scrollOffset,
      scrollProgress: scrollProgress ?? this.scrollProgress,
      showStickyNav: showStickyNav ?? this.showStickyNav,
      statementProgress: statementProgress ?? this.statementProgress,
      heroBottomViewportY: heroBottomViewportY ?? this.heroBottomViewportY,
      trustTriggered: trustTriggered ?? this.trustTriggered,
      hoveredHeroNavIndex: hoveredHeroNavIndex != null
          ? hoveredHeroNavIndex()
          : this.hoveredHeroNavIndex,
      hoveredStickyNavIndex: hoveredStickyNavIndex != null
          ? hoveredStickyNavIndex()
          : this.hoveredStickyNavIndex,
    );
  }
}

/// ViewModel orchestrating scroll-driven navigation, sticky nav visibility, and section progress.
class PortfolioNavigationViewModel extends Notifier<NavigationUiState> {
  static const List<String> navLabels = ['Home', 'Work', 'About', 'Contact'];

  @override
  NavigationUiState build() => const NavigationUiState();

  void setActiveNav(int index) {
    if (state.activeNavIndex == index) return;
    state = state.copyWith(activeNavIndex: index);
  }

  void setHoveredHeroNav(int? index) {
    if (state.hoveredHeroNavIndex == index) return;
    state = state.copyWith(hoveredHeroNavIndex: () => index);
  }

  void setHoveredStickyNav(int? index) {
    if (state.hoveredStickyNavIndex == index) return;
    state = state.copyWith(hoveredStickyNavIndex: () => index);
  }

  void updateScrollMetrics({
    required double scrollOffset,
    required double maxScrollExtent,
    required double statementProgress,
    required double heroBottomViewportY,
    required int activeNavIndex,
    required bool showStickyNav,
    required bool shouldTriggerTrust,
  }) {
    final normalizedProgress =
        maxScrollExtent > 0
            ? (scrollOffset / maxScrollExtent).clamp(0.0, 1.0)
            : 0.0;

    final nextTrust = state.trustTriggered || shouldTriggerTrust;
    final statementDelta = (statementProgress - state.statementProgress).abs();
    final progressDelta = (normalizedProgress - state.scrollProgress).abs();
    final heroYDelta = (heroBottomViewportY - state.heroBottomViewportY).abs();

    if (statementDelta < 0.002 &&
        progressDelta < 0.002 &&
        heroYDelta < 1.0 &&
        activeNavIndex == state.activeNavIndex &&
        showStickyNav == state.showStickyNav &&
        nextTrust == state.trustTriggered &&
        (scrollOffset - state.scrollOffset).abs() < 0.5) {
      return;
    }

    state = state.copyWith(
      scrollOffset: scrollOffset,
      scrollProgress: normalizedProgress,
      statementProgress: statementProgress,
      heroBottomViewportY: heroBottomViewportY,
      activeNavIndex: activeNavIndex,
      showStickyNav: showStickyNav,
      trustTriggered: nextTrust,
    );
  }
}

final portfolioNavigationProvider =
    NotifierProvider<PortfolioNavigationViewModel, NavigationUiState>(
  PortfolioNavigationViewModel.new,
);

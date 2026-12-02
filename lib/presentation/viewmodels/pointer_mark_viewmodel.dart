import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'portfolio_navigation_viewmodel.dart';

/// Visual contrast mode for the custom pointer/drag mark.
enum PointerSurfaceTone {
  /// Light (#FFFFFF) Home hero background -> dark ink + burgundy mark.
  onLightHome,

  /// Dark (#000000) content sections, dark sub-cards, & modals -> white + burgundy accent mark.
  onDarkContent,
}

/// Discrete MVVM UI state for the interactive mouse pointer & drag mark.
class PointerMarkUiState {
  const PointerMarkUiState({
    this.visible = false,
    this.isDragging = false,
    this.surfaceTone = PointerSurfaceTone.onLightHome,
    this.lastPointerY = 0.0,
    this.openModalCount = 0,
    this.darkSubZoneDepth = 0,
  });

  final bool visible;
  final bool isDragging;
  final PointerSurfaceTone surfaceTone;
  final double lastPointerY;
  final int openModalCount;
  final int darkSubZoneDepth;

  PointerMarkUiState copyWith({
    bool? visible,
    bool? isDragging,
    PointerSurfaceTone? surfaceTone,
    double? lastPointerY,
    int? openModalCount,
    int? darkSubZoneDepth,
  }) {
    return PointerMarkUiState(
      visible: visible ?? this.visible,
      isDragging: isDragging ?? this.isDragging,
      surfaceTone: surfaceTone ?? this.surfaceTone,
      lastPointerY: lastPointerY ?? this.lastPointerY,
      openModalCount: openModalCount ?? this.openModalCount,
      darkSubZoneDepth: darkSubZoneDepth ?? this.darkSubZoneDepth,
    );
  }
}

/// Coordinates mouse drag feedback and light-home vs. dark-content color switching.
class PointerMarkViewModel extends Notifier<PointerMarkUiState> {
  @override
  PointerMarkUiState build() {
    ref.listen<double>(
      portfolioNavigationProvider.select((s) => s.heroBottomViewportY),
      (_, nextHeroBottomY) {
        final nextTone = _resolveTone(
          pointerY: state.lastPointerY,
          heroBottomY: nextHeroBottomY,
          openModalCount: state.openModalCount,
          darkSubZoneDepth: state.darkSubZoneDepth,
        );
        if (nextTone != state.surfaceTone) {
          state = state.copyWith(surfaceTone: nextTone);
        }
      },
    );
    return const PointerMarkUiState();
  }

  PointerSurfaceTone _resolveTone({
    required double pointerY,
    required double heroBottomY,
    required int openModalCount,
    required int darkSubZoneDepth,
  }) {
    if (openModalCount > 0 || darkSubZoneDepth > 0) {
      return PointerSurfaceTone.onDarkContent;
    }
    return pointerY < heroBottomY
        ? PointerSurfaceTone.onLightHome
        : PointerSurfaceTone.onDarkContent;
  }

  void updateHover(double viewportY) {
    final heroBottomY = ref.read(
      portfolioNavigationProvider.select((s) => s.heroBottomViewportY),
    );
    final nextTone = _resolveTone(
      pointerY: viewportY,
      heroBottomY: heroBottomY,
      openModalCount: state.openModalCount,
      darkSubZoneDepth: state.darkSubZoneDepth,
    );
    if (state.visible &&
        nextTone == state.surfaceTone &&
        (viewportY - state.lastPointerY).abs() < 1.0) {
      return;
    }
    state = state.copyWith(
      visible: true,
      lastPointerY: viewportY,
      surfaceTone: nextTone,
    );
  }

  void startDrag(double viewportY) {
    final heroBottomY = ref.read(
      portfolioNavigationProvider.select((s) => s.heroBottomViewportY),
    );
    final nextTone = _resolveTone(
      pointerY: viewportY,
      heroBottomY: heroBottomY,
      openModalCount: state.openModalCount,
      darkSubZoneDepth: state.darkSubZoneDepth,
    );
    state = state.copyWith(
      visible: true,
      isDragging: true,
      lastPointerY: viewportY,
      surfaceTone: nextTone,
    );
  }

  void endDrag() {
    if (!state.isDragging) return;
    state = state.copyWith(isDragging: false);
  }

  void hide() {
    if (!state.visible && !state.isDragging) return;
    state = state.copyWith(
      visible: false,
      isDragging: false,
      darkSubZoneDepth: 0,
    );
  }

  void enterDarkSubZone() {
    final depth = state.darkSubZoneDepth + 1;
    state = state.copyWith(
      darkSubZoneDepth: depth,
      surfaceTone: PointerSurfaceTone.onDarkContent,
    );
  }

  void exitDarkSubZone() {
    final depth = (state.darkSubZoneDepth - 1).clamp(0, 99);
    final heroBottomY = ref.read(
      portfolioNavigationProvider.select((s) => s.heroBottomViewportY),
    );
    state = state.copyWith(
      darkSubZoneDepth: depth,
      surfaceTone: _resolveTone(
        pointerY: state.lastPointerY,
        heroBottomY: heroBottomY,
        openModalCount: state.openModalCount,
        darkSubZoneDepth: depth,
      ),
    );
  }

  void pushModal() {
    final count = state.openModalCount + 1;
    state = state.copyWith(
      openModalCount: count,
      surfaceTone: PointerSurfaceTone.onDarkContent,
    );
  }

  void popModal() {
    final count = (state.openModalCount - 1).clamp(0, 99);
    final heroBottomY = ref.read(
      portfolioNavigationProvider.select((s) => s.heroBottomViewportY),
    );
    state = state.copyWith(
      openModalCount: count,
      surfaceTone: _resolveTone(
        pointerY: state.lastPointerY,
        heroBottomY: heroBottomY,
        openModalCount: count,
        darkSubZoneDepth: state.darkSubZoneDepth,
      ),
    );
  }
}

final pointerMarkProvider =
    NotifierProvider<PointerMarkViewModel, PointerMarkUiState>(
  PointerMarkViewModel.new,
);

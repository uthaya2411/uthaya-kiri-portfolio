import 'package:flutter_riverpod/flutter_riverpod.dart';

/// UI state for the Case Study dialog: screenshot carousel, architecture tab, and lightbox.
class CaseStudyModalUiState {
  const CaseStudyModalUiState({
    required this.activeShotIndex,
    this.activeTab = 0,
    this.selectedLayerIndex = 0,
    this.lightboxShotIndex = 0,
  });

  final int activeShotIndex;

  /// `0` = Case Study Brief & Showcase, `1` = Clean Architecture Flow.
  final int activeTab;
  final int selectedLayerIndex;
  final int lightboxShotIndex;

  CaseStudyModalUiState copyWith({
    int? activeShotIndex,
    int? activeTab,
    int? selectedLayerIndex,
    int? lightboxShotIndex,
  }) {
    return CaseStudyModalUiState(
      activeShotIndex: activeShotIndex ?? this.activeShotIndex,
      activeTab: activeTab ?? this.activeTab,
      selectedLayerIndex: selectedLayerIndex ?? this.selectedLayerIndex,
      lightboxShotIndex: lightboxShotIndex ?? this.lightboxShotIndex,
    );
  }
}

/// Manages active screenshot, architecture layer selection, and lightbox index.
class CaseStudyModalViewModel extends Notifier<CaseStudyModalUiState> {
  CaseStudyModalViewModel(this.initialShotIndex);

  final int initialShotIndex;

  @override
  CaseStudyModalUiState build() => CaseStudyModalUiState(
        activeShotIndex: initialShotIndex,
        lightboxShotIndex: initialShotIndex,
      );

  void selectShot(int index) {
    state = state.copyWith(activeShotIndex: index);
  }

  void selectTab(int tabIndex) {
    if (state.activeTab == tabIndex) return;
    state = state.copyWith(activeTab: tabIndex);
  }

  void selectArchitectureLayer(int layerIndex) {
    if (state.selectedLayerIndex == layerIndex) return;
    state = state.copyWith(selectedLayerIndex: layerIndex);
  }

  void openLightboxAt(int index) {
    state = state.copyWith(lightboxShotIndex: index);
  }

  void stepLightbox(int index) {
    state = state.copyWith(
      lightboxShotIndex: index,
      activeShotIndex: index,
    );
  }
}

final caseStudyModalProvider = NotifierProvider.autoDispose
    .family<CaseStudyModalViewModel, CaseStudyModalUiState, int>(
  CaseStudyModalViewModel.new,
);

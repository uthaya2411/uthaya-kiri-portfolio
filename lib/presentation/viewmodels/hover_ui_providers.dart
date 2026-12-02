import 'package:flutter_riverpod/flutter_riverpod.dart';

class NullableIndexHoverNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  void setHovered(int? index) {
    if (state == index) return;
    state = index;
  }
}

class SelectedIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) {
    if (state == index) return;
    state = index;
  }
}

final hoveredTrustCardProvider =
    NotifierProvider<NullableIndexHoverNotifier, int?>(
  NullableIndexHoverNotifier.new,
);

final hoveredTestimonialCardProvider =
    NotifierProvider<NullableIndexHoverNotifier, int?>(
  NullableIndexHoverNotifier.new,
);

/// Active pillar index inside the Trust & Engineering Stack Explorer.
final selectedEngineeringPillarProvider =
    NotifierProvider<SelectedIndexNotifier, int>(
  SelectedIndexNotifier.new,
);

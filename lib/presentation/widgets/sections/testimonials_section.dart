import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/portfolio_tokens.dart';
import '../../../domain/entities/portfolio_entities.dart';
import '../../viewmodels/hover_ui_providers.dart';
import '../../viewmodels/portfolio_content_viewmodel.dart';
import '../common/motion_3d.dart';
import '../common/scroll_fx.dart';

/// Stakeholder endorsements section driven by Riverpod [testimonialsProvider].
class TestimonialsSection extends ConsumerWidget {
  const TestimonialsSection({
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
    final testimonials = ref.watch(testimonialsProvider);
    final hoveredIndex = ref.watch(hoveredTestimonialCardProvider);

    return ColoredBox(
      color: PortfolioColors.pureBlack,
      child: Center(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            isMobile ? 16 * u : 0,
            0,
            isMobile ? 16 * u : 0,
            (isMobile ? 76 : 130) * u,
          ),
          child: SizedBox(
            width: isMobile ? double.infinity : 1276 * u,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '(03) STAKEHOLDER ENDORSEMENTS',
                            style: PortfolioType.archivo(
                              size: (isMobile ? 11.5 : 13) * u,
                              weight: 600,
                              width: 112,
                              color: PortfolioColors.burgundyAccent,
                              letterSpacing: 0.05 * 13 * u,
                            ),
                          ),
                          SizedBox(height: 12 * u),
                          Text(
                            'Built to Earn Trust\nin Production',
                            style: PortfolioType.interTight(
                              size: (isMobile ? 34 : 48) * u,
                              weight: 500,
                              color: PortfolioColors.textLight,
                              height: 1.02,
                              letterSpacing: -0.03 * 48 * u,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!isMobile)
                      Text(
                        'Verified project outcomes · Ready for direct references',
                        style: PortfolioType.interTight(
                          size: 13 * u,
                          weight: 500,
                          color: PortfolioColors.statementGrey,
                        ),
                      ),
                  ],
                ),
                SizedBox(height: (isMobile ? 24 : 36) * u),
                if (isMobile)
                  Column(
                    children: List.generate(
                      testimonials.length,
                      (i) => Padding(
                        padding: EdgeInsets.only(bottom: 16 * u),
                        child: _buildCard(
                          ref,
                          u,
                          testimonials[i],
                          i,
                          hoveredIndex: hoveredIndex,
                          fixedHeight: false,
                        ),
                      ),
                    ),
                  )
                else
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: List.generate(
                        testimonials.length,
                        (i) {
                          final rotSign = i == 0 ? -1.0 : (i == 2 ? 1.0 : 0.0);
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: i < testimonials.length - 1
                                    ? 20 * u
                                    : 0,
                              ),
                              child: ScrollMotionFX(
                                scrollListenable: scrollListenable,
                                reducedMotion: reducedMotion,
                                recorderProgress: recorderProgress,
                                startViewportFraction: 0.96,
                                endViewportFraction: 0.50,
                                beginOffset: Offset(0, (28 + i * 12) * u),
                                beginScale: 0.93,
                                beginRotateZ: rotSign * 0.03,
                                beginOpacity: 0.2,
                                child: _buildCard(
                                  ref,
                                  u,
                                  testimonials[i],
                                  i,
                                  hoveredIndex: hoveredIndex,
                                  fixedHeight: true,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(
    WidgetRef ref,
    double u,
    TestimonialItem item,
    int index, {
    required int? hoveredIndex,
    required bool fixedHeight,
  }) {
    final hovered = hoveredIndex == index && !reducedMotion;

    return PerspectiveTiltCard(
      reducedMotion: reducedMotion,
      maxTiltRadians: 0.06,
      hoverScale: 1.02,
      hoverLift: 5 * u,
      borderRadius: BorderRadius.circular(12 * u),
      child: MouseRegion(
        onEnter: (_) =>
            ref.read(hoveredTestimonialCardProvider.notifier).setHovered(index),
        onExit: (_) =>
            ref.read(hoveredTestimonialCardProvider.notifier).setHovered(null),
        child: AnimatedContainer(
          duration: reducedMotion
              ? Duration.zero
              : const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.all(26 * u),
          decoration: BoxDecoration(
            color: hovered ? const Color(0xFF1A0208) : const Color(0xFF0A0A0A),
            borderRadius: BorderRadius.circular(12 * u),
            border: Border.all(
              color: hovered
                  ? PortfolioColors.burgundyAccent
                  : Colors.white.withValues(alpha: 0.18),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            mainAxisSize: fixedHeight ? MainAxisSize.max : MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '“${item.index}”',
                    style: PortfolioType.archivo(
                      size: 13 * u,
                      weight: 640,
                      width: 112,
                      color: PortfolioColors.statementGrey,
                    ),
                  ),
                  SizedBox(width: 8 * u),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10 * u,
                          vertical: 4 * u,
                        ),
                        decoration: BoxDecoration(
                          color: PortfolioColors.burgundy,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          item.metricTag,
                          style: PortfolioType.interTight(
                            size: 11 * u,
                            weight: 600,
                            color: PortfolioColors.textLight,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16 * u),
              Text(
                '“${item.quote}”',
                style: PortfolioType.interTight(
                  size: (isMobile ? 14.5 : 15) * u,
                  weight: 400,
                  color: PortfolioColors.textLight.withValues(alpha: 0.9),
                  height: 1.48,
                ),
              ),
              SizedBox(height: 18 * u),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                  SizedBox(height: 12 * u),
                  Text(
                    item.authorRole,
                    style: PortfolioType.interTight(
                      size: 13.5 * u,
                      weight: 600,
                      color: PortfolioColors.textLight,
                    ),
                  ),
                  SizedBox(height: 2 * u),
                  Text(
                    item.contextLabel,
                    style: PortfolioType.interTight(
                      size: 12 * u,
                      weight: 500,
                      color: PortfolioColors.statementGrey,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

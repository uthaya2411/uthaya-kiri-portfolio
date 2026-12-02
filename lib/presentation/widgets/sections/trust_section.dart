import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/portfolio_tokens.dart';
import '../../../domain/entities/portfolio_entities.dart';
import '../../viewmodels/hover_ui_providers.dart';
import '../../viewmodels/portfolio_content_viewmodel.dart';
import '../common/editorial_painters.dart';
import '../common/motion_3d.dart';
import '../common/scroll_fx.dart';

/// Engineering proof & interactive Clean Architecture Trade-Off Explorer.
class TrustSection extends ConsumerWidget {
  const TrustSection({
    super.key,
    required this.u,
    required this.isMobile,
    this.entranceProgress = 1.0,
    this.entranceListenable,
    required this.reducedMotion,
    required this.recorderAwardsLift,
    required this.scrollListenable,
    this.recorderProgress,
  });

  final double u;
  final bool isMobile;
  final double entranceProgress;
  final ValueListenable<double>? entranceListenable;
  final bool reducedMotion;
  final bool recorderAwardsLift;
  final Listenable scrollListenable;
  final double? recorderProgress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget buildPanel(double rawProgress) {
      final t = reducedMotion ? 1.0 : rawProgress.clamp(0.0, 1.0);
      final countCurve = Curves.easeOutCubic.transform(t);
      final count600 = (600 * countCurve).round();
      final count100 = (100 * countCurve).round();
      return isMobile
          ? _buildMobilePanel(u, count600, count100)
          : _buildDesktopPanel(ref, u, count600, count100);
    }

    return ColoredBox(
      color: PortfolioColors.pureBlack,
      child: Center(
        child: Padding(
          padding: EdgeInsets.only(
            bottom: (isMobile ? 76 : 120) * u,
            left: isMobile ? 16 * u : 0,
            right: isMobile ? 16 * u : 0,
          ),
          child: SizedBox(
            width: isMobile ? double.infinity : 1276 * u,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '(02) ABOUT & PROOF',
                  style: PortfolioType.archivo(
                    size: (isMobile ? 11.5 : 13) * u,
                    weight: 600,
                    width: 112,
                    color: PortfolioColors.burgundyAccent,
                    letterSpacing: 0.05 * 13 * u,
                  ),
                ),
                SizedBox(height: 16 * u),
                ScrollMotionFX(
                  scrollListenable: scrollListenable,
                  reducedMotion: reducedMotion,
                  recorderProgress: recorderProgress,
                  startViewportFraction: 0.96,
                  endViewportFraction: 0.45,
                  beginOffset: Offset(0, 34 * u),
                  beginScale: 0.95,
                  beginOpacity: 0.25,
                  child: entranceListenable != null && !reducedMotion
                      ? ValueListenableBuilder<double>(
                          valueListenable: entranceListenable!,
                          builder: (_, liveEntrance, _) =>
                              buildPanel(liveEntrance),
                        )
                      : buildPanel(entranceProgress),
                ),
                SizedBox(height: (isMobile ? 20 : 28) * u),
                ScrollMotionFX(
                  scrollListenable: scrollListenable,
                  reducedMotion: reducedMotion,
                  recorderProgress: recorderProgress,
                  startViewportFraction: 0.98,
                  endViewportFraction: 0.55,
                  beginOffset: Offset(0, 24 * u),
                  beginScale: 0.97,
                  beginOpacity: 0.25,
                  child: _buildInteractivePillarExplorer(ref, u),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInteractivePillarExplorer(WidgetRef ref, double u) {
    final pillars = ref.watch(engineeringPillarsProvider);
    final selectedIdx =
        ref.watch(selectedEngineeringPillarProvider).clamp(0, pillars.length - 1);
    final activePillar = pillars[selectedIdx];

    Widget buildTile(EngineeringPillar pillar, int index, EdgeInsets margin) {
      final selected = index == selectedIdx;
      return MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () =>
              ref.read(selectedEngineeringPillarProvider.notifier).select(index),
          child: AnimatedContainer(
            duration: reducedMotion
                ? Duration.zero
                : const Duration(milliseconds: 200),
            width: isMobile ? double.infinity : null,
            margin: margin,
            padding: EdgeInsets.all((isMobile ? 16 : 20) * u),
            decoration: BoxDecoration(
              color: selected
                  ? const Color(0xFF170409)
                  : const Color(0xFF0A0A0A),
              borderRadius: BorderRadius.circular(12 * u),
              border: Border.all(
                color: selected
                    ? PortfolioColors.burgundyAccent
                    : PortfolioColors.burgundy.withValues(alpha: 0.45),
                width: selected ? 1.4 : 1,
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
                        pillar.code,
                        style: PortfolioType.archivo(
                          size: (isMobile ? 10.5 : 11) * u,
                          weight: 640,
                          width: 112,
                          color: PortfolioColors.burgundyAccent,
                        ),
                      ),
                    ),
                    Container(
                      width: 7 * u,
                      height: 7 * u,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected
                            ? PortfolioColors.burgundyAccent
                            : Colors.white.withValues(alpha: 0.16),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: (isMobile ? 6 : 8) * u),
                Text(
                  pillar.summary,
                  style: PortfolioType.interTight(
                    size: 13.5 * u,
                    weight: selected ? 600 : 500,
                    color: PortfolioColors.textLight,
                    height: 1.38,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isMobile)
          Column(
            children: List.generate(
              pillars.length,
              (i) => buildTile(
                pillars[i],
                i,
                EdgeInsets.only(bottom: 10 * u),
              ),
            ),
          )
        else
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List.generate(pillars.length, (i) {
                return Expanded(
                  child: buildTile(
                    pillars[i],
                    i,
                    EdgeInsets.only(right: i < pillars.length - 1 ? 16 * u : 0),
                  ),
                );
              }),
            ),
          ),
        SizedBox(height: (isMobile ? 14 : 18) * u),

        // Expanded Engineering Trade-Off & Tooling Explorer Card
        AnimatedSwitcher(
          duration: reducedMotion
              ? Duration.zero
              : const Duration(milliseconds: 220),
          child: Container(
            key: ValueKey('pillar_detail_$selectedIdx'),
            width: double.infinity,
            padding: EdgeInsets.all((isMobile ? 18 : 26) * u),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF140308), Color(0xFF070707)],
              ),
              borderRadius: BorderRadius.circular(14 * u),
              border: Border.all(
                color: PortfolioColors.burgundy.withValues(alpha: 0.72),
                width: 1.2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10 * u,
                  runSpacing: 8 * u,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'PRODUCTION TRADE-OFF EXPLORER · ${activePillar.code}',
                      style: PortfolioType.archivo(
                        size: (isMobile ? 10 : 11) * u,
                        weight: 640,
                        width: 112,
                        color: PortfolioColors.burgundyAccent,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 11 * u,
                        vertical: 4 * u,
                      ),
                      decoration: BoxDecoration(
                        color: PortfolioColors.burgundy,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        activePillar.proofMetric,
                        style: PortfolioType.interTight(
                          size: 11 * u,
                          weight: 600,
                          color: PortfolioColors.textLight,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10 * u),
                Text(
                  activePillar.tradeOffTitle,
                  style: PortfolioType.interTight(
                    size: (isMobile ? 17 : 21) * u,
                    weight: 600,
                    color: PortfolioColors.textLight,
                  ),
                ),
                SizedBox(height: 8 * u),
                Text(
                  activePillar.tradeOffDetail,
                  style: PortfolioType.interTight(
                    size: (isMobile ? 13 : 14) * u,
                    weight: 400,
                    color: PortfolioColors.textLight.withValues(alpha: 0.84),
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 14 * u),
                Wrap(
                  spacing: 8 * u,
                  runSpacing: 8 * u,
                  children: activePillar.tools.map((tool) {
                    return Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 11 * u,
                        vertical: 5 * u,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                      child: Text(
                        tool,
                        style: PortfolioType.interTight(
                          size: 11.5 * u,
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
        ),
      ],
    );
  }

  Widget _buildDesktopPanel(
    WidgetRef ref,
    double u,
    int count600,
    int count100,
  ) {
    final hoveredCard = ref.watch(hoveredTrustCardProvider);

    return Container(
      width: 1276 * u,
      padding: EdgeInsets.all(32 * u),
      decoration: BoxDecoration(
        color: PortfolioColors.pureBlack,
        borderRadius: BorderRadius.circular(14 * u),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.24),
          width: 1,
        ),
      ),
      child: SizedBox(
        height: 360 * u,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 390 * u,
              height: 360 * u,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.topLeft,
                              child: Text(
                                'Proven at\nEnterprise\n& Production\nScale',
                                style: PortfolioType.interTight(
                                  size: 52 * u,
                                  weight: 500,
                                  color: PortfolioColors.textLight,
                                  height: 0.96,
                                  letterSpacing: -0.03 * 52 * u,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 14 * u),
                        _FrostedGlyphTile(
                          size: 72 * u,
                          radius: 12 * u,
                          painter: const AsteriskTilePainter(),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 18 * u),
                  Text(
                    'From 8,000+ daily users across 600+ IDFC branches to 7 live hospitality apps on Google Play—engineered with clean MVVM & native Kotlin bridges.',
                    style: PortfolioType.interTight(
                      size: 14 * u,
                      weight: 400,
                      color: PortfolioColors.textLight.withValues(alpha: 0.74),
                      height: 1.42,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 28 * u),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: _HoverLiftCard(
                      index: 0,
                      hoveredIndex: hoveredCard,
                      liftOffset: 6 * u,
                      reducedMotion: reducedMotion,
                      onHover: (v) => ref
                          .read(hoveredTrustCardProvider.notifier)
                          .setHovered(v),
                      child: _buildWhiteImpactCard(u, count600),
                    ),
                  ),
                  SizedBox(width: 18 * u),
                  Expanded(
                    child: _HoverLiftCard(
                      index: 1,
                      hoveredIndex: hoveredCard,
                      forceLift: recorderAwardsLift,
                      liftOffset: 6 * u,
                      reducedMotion: reducedMotion,
                      onHover: (v) => ref
                          .read(hoveredTrustCardProvider.notifier)
                          .setHovered(v),
                      child: _buildBurgundyAwardsCard(u, count100),
                    ),
                  ),
                  SizedBox(width: 18 * u),
                  Expanded(
                    child: _HoverLiftCard(
                      index: 2,
                      hoveredIndex: hoveredCard,
                      liftOffset: 6 * u,
                      reducedMotion: reducedMotion,
                      onHover: (v) => ref
                          .read(hoveredTrustCardProvider.notifier)
                          .setHovered(v),
                      child: _buildStackCard(u),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobilePanel(double u, int count600, int count100) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20 * u),
      decoration: BoxDecoration(
        color: PortfolioColors.pureBlack,
        borderRadius: BorderRadius.circular(14 * u),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.24),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topLeft,
                  child: Text(
                    'Proven at\nEnterprise\n& Production\nScale',
                    style: PortfolioType.interTight(
                      size: 36 * u,
                      weight: 500,
                      color: PortfolioColors.textLight,
                      height: 0.98,
                      letterSpacing: -0.03 * 36 * u,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12 * u),
              _FrostedGlyphTile(
                size: 56 * u,
                radius: 10 * u,
                painter: const AsteriskTilePainter(),
              ),
            ],
          ),
          SizedBox(height: 16 * u),
          Text(
            'From 8,000+ daily users across 600+ IDFC branches to 7 live hospitality apps on Google Play.',
            style: PortfolioType.interTight(
              size: 14 * u,
              weight: 400,
              color: PortfolioColors.textLight.withValues(alpha: 0.74),
              height: 1.42,
            ),
          ),
          SizedBox(height: 20 * u),
          _buildWhiteImpactCard(u, count600),
          SizedBox(height: 14 * u),
          _buildBurgundyAwardsCard(u, count100),
          SizedBox(height: 14 * u),
          _buildStackCard(u),
        ],
      ),
    );
  }

  Widget _buildWhiteImpactCard(double u, int count600) {
    return Container(
      height: isMobile ? null : 360 * u,
      padding: EdgeInsets.all(22 * u),
      decoration: BoxDecoration(
        color: PortfolioColors.avatarCard,
        borderRadius: BorderRadius.circular(10 * u),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ENTERPRISE SCALE',
                style: PortfolioType.archivo(
                  size: 10.5 * u,
                  weight: 700,
                  width: 112,
                  color: PortfolioColors.burgundy,
                ),
              ),
              SizedBox(height: 12 * u),
              _MetricLine(
                u: u,
                label: 'Cross-platform deployment',
                value: '+40%',
              ),
              SizedBox(height: 8 * u),
              _MetricLine(
                u: u,
                label: 'Branch workflow throughput',
                value: '+30%',
              ),
              SizedBox(height: 8 * u),
              _MetricLine(
                u: u,
                label: 'Fraudulent geo-entries',
                value: '0%',
              ),
            ],
          ),
          if (isMobile) SizedBox(height: 22 * u),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$count600+',
                style: PortfolioType.archivo(
                  size: 42 * u,
                  weight: 700,
                  width: 100,
                  color: PortfolioColors.ink,
                  height: 1.0,
                  letterSpacing: -0.03 * 42 * u,
                ),
              ),
              SizedBox(height: 5 * u),
              Text(
                'Branch Networks Served',
                style: PortfolioType.interTight(
                  size: 13.5 * u,
                  weight: 600,
                  color: PortfolioColors.ink.withValues(alpha: 0.72),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBurgundyAwardsCard(double u, int count100) {
    final laurelWidget = Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 158 * u,
          height: 104 * u,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(158 * u, 104 * u),
                painter: const LaurelWreathPainter(color: Color(0xFFE0E0E0)),
              ),
              Text(
                'TOP MOBILE\nENGINEER\nFLUTTER\n2026',
                textAlign: TextAlign.center,
                style: PortfolioType.archivo(
                  size: 9.2 * u,
                  weight: 700,
                  width: 110,
                  color: PortfolioColors.textLight,
                  height: 1.15,
                  letterSpacing: 0.08 * 9.2 * u,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Container(
      height: isMobile ? null : 360 * u,
      padding: EdgeInsets.all(22 * u),
      decoration: BoxDecoration(
        color: PortfolioColors.awardsCard,
        borderRadius: BorderRadius.circular(10 * u),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: isMobile ? MainAxisSize.min : MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$count100%',
                style: PortfolioType.archivo(
                  size: 38 * u,
                  weight: 700,
                  width: 100,
                  color: PortfolioColors.textLight,
                  height: 1.0,
                ),
              ),
              SizedBox(height: 4 * u),
              Text(
                'Crash-Free Sessions',
                style: PortfolioType.interTight(
                  size: 13.5 * u,
                  weight: 500,
                  color: PortfolioColors.textLight.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
          if (isMobile) ...[
            SizedBox(height: 16 * u),
            laurelWidget,
            SizedBox(height: 14 * u),
          ] else
            Flexible(child: laurelWidget),
          Text(
            '35% less code duplication across Kotlin bridges and Flutter packages.',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: PortfolioType.interTight(
              size: 12.2 * u,
              weight: 400,
              color: PortfolioColors.textLight.withValues(alpha: 0.82),
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStackCard(double u) {
    const stackGroups = [
      ('LANGUAGES', 'Dart · Kotlin · Core Java · SQL'),
      ('MOBILE & STATE', 'Flutter · MVVM · Riverpod · Platform Channels'),
      ('BACKEND & DATA', 'Firebase · REST / Retrofit · SQLite · Azure AI'),
      ('DELIVERY', 'Play Console · APK Signing · Workspace MDM · BLE'),
    ];

    return Container(
      height: isMobile ? null : 360 * u,
      padding: EdgeInsets.symmetric(
        horizontal: (isMobile ? 20 : 20) * u,
        vertical: (isMobile ? 20 : 16) * u,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A0A),
        borderRadius: BorderRadius.circular(10 * u),
        border: Border.all(
          color: PortfolioColors.burgundy.withValues(alpha: 0.65),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'TECHNICAL STACK',
            style: PortfolioType.archivo(
              size: 10.5 * u,
              weight: 700,
              width: 112,
              color: PortfolioColors.burgundyAccent,
            ),
          ),
          if (isMobile) SizedBox(height: 14 * u),
          ...List.generate(stackGroups.length, (i) {
            final g = stackGroups[i];
            final isLast = i == stackGroups.length - 1;
            return Padding(
              padding: EdgeInsets.only(
                bottom: isLast ? 0 : (isMobile ? 10 * u : 3 * u),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    g.$1,
                    style: PortfolioType.archivo(
                      size: 9.5 * u,
                      weight: 620,
                      width: 110,
                      color: PortfolioColors.statementGrey,
                    ),
                  ),
                  SizedBox(height: 1.5 * u),
                  Text(
                    g.$2,
                    style: PortfolioType.interTight(
                      size: 12.0 * u,
                      weight: 500,
                      color: PortfolioColors.textLight,
                      height: 1.24,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _MetricLine extends StatelessWidget {
  const _MetricLine({
    required this.u,
    required this.label,
    required this.value,
  });

  final double u;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: PortfolioType.interTight(
              size: 12 * u,
              weight: 500,
              color: PortfolioColors.ink.withValues(alpha: 0.72),
            ),
          ),
        ),
        SizedBox(width: 8 * u),
        Text(
          value,
          style: PortfolioType.archivo(
            size: 13 * u,
            weight: 700,
            width: 104,
            color: PortfolioColors.burgundy,
          ),
        ),
      ],
    );
  }
}

class _FrostedGlyphTile extends StatelessWidget {
  const _FrostedGlyphTile({
    required this.size,
    required this.radius,
    required this.painter,
  });

  final double size;
  final double radius;
  final CustomPainter painter;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            PortfolioColors.burgundy.withValues(alpha: 0.72),
            const Color(0xCC220008),
          ],
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: PortfolioColors.burgundyAccent.withValues(alpha: 0.7),
          width: 1,
        ),
      ),
      child: Center(
        child: CustomPaint(
          size: Size(size * 0.56, size * 0.56),
          painter: painter,
        ),
      ),
    );
  }
}

class _HoverLiftCard extends StatelessWidget {
  const _HoverLiftCard({
    required this.index,
    required this.hoveredIndex,
    required this.liftOffset,
    required this.reducedMotion,
    required this.onHover,
    required this.child,
    this.forceLift = false,
  });

  final int index;
  final int? hoveredIndex;
  final double liftOffset;
  final bool reducedMotion;
  final ValueChanged<int?> onHover;
  final Widget child;
  final bool forceLift;

  @override
  Widget build(BuildContext context) {
    return PerspectiveTiltCard(
      reducedMotion: reducedMotion,
      forceTilt: forceLift || hoveredIndex == index,
      maxTiltRadians: 0.08,
      hoverScale: 1.025,
      hoverLift: liftOffset,
      borderRadius: BorderRadius.circular(10),
      child: MouseRegion(
        onEnter: (_) => onHover(index),
        onExit: (_) => onHover(null),
        child: child,
      ),
    );
  }
}

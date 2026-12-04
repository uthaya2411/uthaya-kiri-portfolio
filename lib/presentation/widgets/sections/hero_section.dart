import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/portfolio_tokens.dart';
import '../../viewmodels/portfolio_content_viewmodel.dart';
import '../../viewmodels/portfolio_navigation_viewmodel.dart';
import '../common/editorial_painters.dart';
import '../common/motion_3d.dart';
import '../common/pointer_mark_overlay.dart';
import '../modals/case_study_modal.dart';
import '../modals/interactive_dialogs.dart';

/// Above-the-fold Hero section driven by Riverpod navigation & portfolio ViewModels.
class HeroSection extends ConsumerStatefulWidget {
  const HeroSection({
    super.key,
    required this.u,
    required this.isMobile,
    required this.loadProgress,
    required this.reducedMotion,
    required this.onNavSelect,
    required this.onContactTap,
    this.onCommandPaletteTap,
    this.scrollOffsetListenable,
    this.showcaseActiveListenable,
  });

  final double u;
  final bool isMobile;
  final Animation<double> loadProgress;
  final bool reducedMotion;
  final ValueChanged<int> onNavSelect;
  final VoidCallback onContactTap;
  final VoidCallback? onCommandPaletteTap;
  final ValueListenable<double>? scrollOffsetListenable;
  final ValueListenable<bool>? showcaseActiveListenable;

  @override
  ConsumerState<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends ConsumerState<HeroSection> {
  final ValueNotifier<Offset> _pointerNotifier = ValueNotifier(Offset.zero);

  @override
  void dispose() {
    _pointerNotifier.dispose();
    super.dispose();
  }

  double _staggerProgress(double t, double startSec, double durationSec) {
    if (widget.reducedMotion) return 1.0;
    const totalLoadSec = 1.4;
    final currentSec = t * totalLoadSec;
    final raw = ((currentSec - startSec) / durationSec).clamp(0.0, 1.0);
    return Curves.easeOutCubic.transform(raw);
  }

  Widget _riseFade(
    double t, {
    required int order,
    required Widget child,
  }) {
    if (widget.reducedMotion) return child;
    final p = _staggerProgress(t, 0.08 + order * 0.06, 0.55);
    if (p >= 0.999) return child;
    return FadeTransition(
      opacity: AlwaysStoppedAnimation<double>(p),
      child: Transform.translate(
        offset: Offset(0, 16 * (1 - p)),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.u;

    return AnimatedBuilder(
      animation: widget.loadProgress,
      builder: (context, _) {
        final t = widget.reducedMotion ? 1.0 : widget.loadProgress.value;
        if (widget.isMobile) {
          return _buildMobile(u, t);
        }
        return _buildDesktop(u, t);
      },
    );
  }

  Widget _buildDesktop(double u, double t) {
    final profile = ref.watch(portfolioProfileProvider);
    final counterT = _staggerProgress(t, 0.1, 1.25);
    final count8000 = (8000 * counterT).round();
    final count30 = (30 * counterT).round();
    final count100 = (100 * counterT).round();

    return MouseRegion(
      onHover: (event) {
        if (widget.reducedMotion) return;
        final w = 1440 * u;
        final h = 900 * u;
        final nx = ((event.localPosition.dx / w) * 2 - 1).clamp(-1.0, 1.0);
        final ny = ((event.localPosition.dy / h) * 2 - 1).clamp(-1.0, 1.0);
        _pointerNotifier.value = Offset(nx, ny);
      },
      onExit: (_) => _pointerNotifier.value = Offset.zero,
      child: ColoredBox(
        color: PortfolioColors.heroPaper,
        child: Center(
          child: SizedBox(
            width: 1440 * u,
            child: Padding(
              padding: EdgeInsets.fromLTRB(82 * u, 28 * u, 82 * u, 56 * u),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _riseFade(
                    t,
                    order: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 36 * u,
                              height: 36 * u,
                              decoration: BoxDecoration(
                                color: PortfolioColors.ink,
                                borderRadius: BorderRadius.circular(8 * u),
                              ),
                              child: Center(
                                child: CustomPaint(
                                  size: Size(18 * u, 15 * u),
                                  painter: const UthayaMarkPainter(
                                    color: PortfolioColors.textLight,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 12 * u),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profile.name.toUpperCase(),
                                  style: PortfolioType.archivo(
                                    size: 16 * u,
                                    weight: 700,
                                    width: 112,
                                    color: PortfolioColors.ink,
                                  ),
                                ),
                                Text(
                                  profile.headline,
                                  style: PortfolioType.interTight(
                                    size: 11.5 * u,
                                    weight: 500,
                                    color: Colors.black.withValues(alpha: 0.56),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        _buildNavPill(u, compact: false),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (widget.onCommandPaletteTap != null) ...[
                              Tooltip(
                                message: 'Quick Command Palette (⌘K / Ctrl+K)',
                                child: _HoverLiftButton(
                                  width: 62 * u,
                                  height: 44 * u,
                                  baseColor: Colors.white,
                                  hoverColor: PortfolioColors.surfaceTint,
                                  borderColor: Colors.black.withValues(
                                    alpha: 0.16,
                                  ),
                                  reducedMotion: widget.reducedMotion,
                                  onTap: widget.onCommandPaletteTap!,
                                  child: Text(
                                    '⌘K',
                                    style: PortfolioType.archivo(
                                      size: 12 * u,
                                      weight: 650,
                                      width: 110,
                                      color: PortfolioColors.ink,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 10 * u),
                            ],
                            _HoverLiftButton(
                              width: 116 * u,
                              height: 44 * u,
                              baseColor: Colors.white,
                              hoverColor: PortfolioColors.surfaceTint,
                              borderColor: Colors.black.withValues(alpha: 0.16),
                              reducedMotion: widget.reducedMotion,
                              onTap: () => showPortfolioResumeModal(context),
                              child: Text(
                                'Resume ↗',
                                style: PortfolioType.interTight(
                                  size: 13 * u,
                                  weight: 600,
                                  color: PortfolioColors.ink,
                                ),
                              ),
                            ),
                            SizedBox(width: 10 * u),
                            _HoverLiftButton(
                              width: 136 * u,
                              height: 44 * u,
                              baseColor: PortfolioColors.burgundy,
                              hoverColor: PortfolioColors.ink,
                              reducedMotion: widget.reducedMotion,
                              onTap: widget.onContactTap,
                              child: Text(
                                'Hire Me ↗',
                                style: PortfolioType.interTight(
                                  size: 13 * u,
                                  weight: 600,
                                  color: PortfolioColors.textLight,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 54 * u),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _riseFade(
                              t,
                              order: 1,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14 * u,
                                  vertical: 7 * u,
                                ),
                                decoration: BoxDecoration(
                                  color: PortfolioColors.surfaceTint,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: PortfolioColors.burgundy.withValues(
                                      alpha: 0.25,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 7 * u,
                                      height: 7 * u,
                                      decoration: const BoxDecoration(
                                        color: PortfolioColors.burgundy,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    SizedBox(width: 8 * u),
                                    Text(
                                      'FLUTTER · KOTLIN · ANDROID  ·  3.5+ YRS  ·  OPEN TO SENIOR ROLES',
                                      style: PortfolioType.archivo(
                                        size: 11 * u,
                                        weight: 640,
                                        width: 108,
                                        color: PortfolioColors.ink,
                                        letterSpacing: 0.04 * 11 * u,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: 24 * u),
                            _MaskedLineReveal(
                              progress: _staggerProgress(t, 0.05, 0.85),
                              child: Text(
                                'SENIOR',
                                style: PortfolioType.archivo(
                                  size: 82 * u,
                                  weight: 700,
                                  width: 104,
                                  color: PortfolioColors.ink,
                                  height: 0.90,
                                  letterSpacing: -0.05 * 82 * u,
                                ),
                              ),
                            ),
                            _MaskedLineReveal(
                              progress: _staggerProgress(t, 0.14, 0.85),
                              child: Text(
                                'FLUTTER',
                                style: PortfolioType.archivo(
                                  size: 82 * u,
                                  weight: 700,
                                  width: 104,
                                  color: PortfolioColors.ink,
                                  height: 0.90,
                                  letterSpacing: -0.05 * 82 * u,
                                ),
                              ),
                            ),
                            _MaskedLineReveal(
                              progress: _staggerProgress(t, 0.23, 0.85),
                              child: Text(
                                'ENGINEER.',
                                style: PortfolioType.archivo(
                                  size: 82 * u,
                                  weight: 700,
                                  width: 104,
                                  color: PortfolioColors.burgundy,
                                  height: 0.90,
                                  letterSpacing: -0.05 * 82 * u,
                                ),
                              ),
                            ),
                            SizedBox(height: 24 * u),
                            _riseFade(
                              t,
                              order: 3,
                              child: SizedBox(
                                width: 560 * u,
                                child: Text(
                                  'I moved IDFC FIRST Bharat\'s field app—30+ native Android modules, 8,000+ daily users—to Flutter with zero downtime, and shipped 7 crash-free hospitality apps to Google Play.',
                                  style: PortfolioType.interTight(
                                    size: 16.5 * u,
                                    weight: 500,
                                    color: Colors.black.withValues(alpha: 0.72),
                                    height: 1.48,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 28 * u),
                            _riseFade(
                              t,
                              order: 4,
                              child: Row(
                                children: [
                                  _HoverLiftButton(
                                    width: 210 * u,
                                    height: 50 * u,
                                    baseColor: PortfolioColors.ink,
                                    hoverColor: PortfolioColors.burgundy,
                                    reducedMotion: widget.reducedMotion,
                                    onTap: () => widget.onNavSelect(1),
                                    child: Text(
                                      'Explore Case Studies ↓',
                                      style: PortfolioType.interTight(
                                        size: 14 * u,
                                        weight: 600,
                                        color: PortfolioColors.textLight,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 14 * u),
                                  _HoverLiftButton(
                                    width: 196 * u,
                                    height: 50 * u,
                                    baseColor: Colors.white,
                                    hoverColor: PortfolioColors.surfaceTint,
                                    borderColor: Colors.black.withValues(
                                      alpha: 0.2,
                                    ),
                                    reducedMotion: widget.reducedMotion,
                                    onTap: widget.onContactTap,
                                    child: Text(
                                      'Email Me ↗',
                                      style: PortfolioType.interTight(
                                        size: 14 * u,
                                        weight: 600,
                                        color: PortfolioColors.ink,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 40 * u),
                            _riseFade(
                              t,
                              order: 5,
                              child: _buildProofStrip(
                                u,
                                count8000,
                                count30,
                                count100,
                                compact: false,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 48 * u),
                      Expanded(
                        flex: 5,
                        child: _riseFade(
                          t,
                          order: 4,
                          child: _buildInteractive3DShowcase(u, compact: false),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobile(double u, double t) {
    final counterT = _staggerProgress(t, 0.1, 1.25);
    final count8000 = (8000 * counterT).round();
    final count30 = (30 * counterT).round();
    final count100 = (100 * counterT).round();

    return ColoredBox(
      color: PortfolioColors.heroPaper,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16 * u, 18 * u, 16 * u, 36 * u),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: _buildNavPill(u, compact: true)),
                SizedBox(width: 8 * u),
                _HoverLiftButton(
                  width: 40 * u,
                  height: 40 * u,
                  borderRadius: 10 * u,
                  baseColor: PortfolioColors.burgundy,
                  hoverColor: PortfolioColors.ink,
                  reducedMotion: widget.reducedMotion,
                  onTap: widget.onContactTap,
                  child: Text(
                    '↗',
                    style: PortfolioType.interTight(
                      size: 16 * u,
                      weight: 600,
                      color: PortfolioColors.textLight,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 22 * u),
            Row(
              children: [
                Container(
                  width: 7 * u,
                  height: 7 * u,
                  decoration: const BoxDecoration(
                    color: PortfolioColors.burgundy,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 8 * u),
                Flexible(
                  child: Text(
                    'UTHAYA KIRI · FLUTTER & ANDROID',
                    style: PortfolioType.archivo(
                      size: 11 * u,
                      weight: 640,
                      width: 108,
                      color: PortfolioColors.ink,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 14 * u),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SENIOR',
                    style: PortfolioType.archivo(
                      size: 54 * u,
                      weight: 700,
                      width: 104,
                      color: PortfolioColors.ink,
                      height: 0.90,
                      letterSpacing: -0.05 * 54 * u,
                    ),
                  ),
                  Text(
                    'FLUTTER',
                    style: PortfolioType.archivo(
                      size: 54 * u,
                      weight: 700,
                      width: 104,
                      color: PortfolioColors.ink,
                      height: 0.90,
                      letterSpacing: -0.05 * 54 * u,
                    ),
                  ),
                  Text(
                    'ENGINEER.',
                    style: PortfolioType.archivo(
                      size: 54 * u,
                      weight: 700,
                      width: 104,
                      color: PortfolioColors.burgundy,
                      height: 0.90,
                      letterSpacing: -0.05 * 54 * u,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 14 * u),
            Text(
              'I moved IDFC FIRST Bharat\'s field app—30+ native modules, 8,000+ daily users—to Flutter with zero downtime, and shipped 7 crash-free apps to Google Play.',
              style: PortfolioType.interTight(
                size: 14 * u,
                weight: 500,
                color: Colors.black.withValues(alpha: 0.72),
                height: 1.45,
              ),
            ),
            SizedBox(height: 18 * u),
            Row(
              children: [
                Expanded(
                  child: _HoverLiftButton(
                    width: double.infinity,
                    height: 44 * u,
                    baseColor: PortfolioColors.ink,
                    hoverColor: PortfolioColors.burgundy,
                    reducedMotion: widget.reducedMotion,
                    onTap: () => widget.onNavSelect(1),
                    child: Text(
                      'Case Studies ↓',
                      style: PortfolioType.interTight(
                        size: 13 * u,
                        weight: 600,
                        color: PortfolioColors.textLight,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10 * u),
                Expanded(
                  child: _HoverLiftButton(
                    width: double.infinity,
                    height: 44 * u,
                    baseColor: Colors.white,
                    hoverColor: PortfolioColors.surfaceTint,
                    borderColor: Colors.black.withValues(alpha: 0.2),
                    reducedMotion: widget.reducedMotion,
                    onTap: () => showPortfolioResumeModal(context),
                    child: Text(
                      'Resume ↗',
                      style: PortfolioType.interTight(
                        size: 13 * u,
                        weight: 600,
                        color: PortfolioColors.ink,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 24 * u),
            _buildInteractive3DShowcase(u, compact: true),
            SizedBox(height: 20 * u),
            _buildProofStrip(
              u,
              count8000,
              count30,
              count100,
              compact: true,
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildProofStrip(
    double u,
    int count8000,
    int count30,
    int count100, {
    required bool compact,
  }) {
    final items = [
      ('$count8000+', 'Enterprise Users\nJupiter LMS · 600+ Branches'),
      ('$count30+', 'Modules Migrated\nNative Android → Flutter'),
      ('$count100%', 'Crash-Free Apps\n7 Live Play Store Releases'),
    ];

    return PointerDarkSurfaceZone(
      child: Container(
        padding: EdgeInsets.all((compact ? 14 : 18) * u),
        decoration: BoxDecoration(
          color: PortfolioColors.ink,
          borderRadius: BorderRadius.circular(14 * u),
          border: Border.all(
            color: PortfolioColors.burgundy.withValues(alpha: 0.65),
            width: 1.2,
          ),
        ),
        child: Row(
          children: List.generate(items.length, (i) {
            return Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: (compact ? 6 : 12) * u),
                decoration: BoxDecoration(
                  border: i < items.length - 1
                      ? Border(
                          right: BorderSide(
                            color: Colors.white.withValues(alpha: 0.14),
                          ),
                        )
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      items[i].$1,
                      style: PortfolioType.archivo(
                        size: (compact ? 22 : 30) * u,
                        weight: 700,
                        width: 104,
                        color: PortfolioColors.textLight,
                        height: 1.0,
                      ),
                    ),
                    SizedBox(height: 6 * u),
                    Text(
                      items[i].$2,
                      style: PortfolioType.interTight(
                        size: (compact ? 9.5 : 11.5) * u,
                        weight: 500,
                        color: Colors.white.withValues(alpha: 0.72),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildInteractive3DShowcase(double u, {required bool compact}) {
    final frameWidth = compact ? double.infinity : 490 * u;
    final frameHeight = compact ? 450 * u : 580 * u;
    final jupiterProject = ref.watch(projectsProvider).first;
    final portraitImage = Image.asset(
      PortfolioMedia.heroPortrait,
      cacheWidth: 960,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      errorBuilder: (context, _, _) =>
          const ColoredBox(color: PortfolioColors.burgundy),
    );

    return PointerDarkSurfaceZone(
      child: PerspectiveTiltCard(
        reducedMotion: widget.reducedMotion,
        maxTiltRadians: 0.075,
        hoverScale: 1.015,
        hoverLift: 5 * u,
        borderRadius: BorderRadius.circular(20 * u),
      child: Floating3DLayer(
        pointerListenable: _pointerNotifier,
        activeListenable: widget.showcaseActiveListenable,
        depthFactor: 0.85,
        tiltStrength: 0.04,
        floatAmplitude: 5.0 * u,
        reducedMotion: widget.reducedMotion,
        child: Container(
          width: frameWidth,
          height: frameHeight,
          decoration: BoxDecoration(
            color: PortfolioColors.burgundy,
            borderRadius: BorderRadius.circular(20 * u),
            border: Border.all(color: PortfolioColors.ink, width: 2),
            boxShadow: [
              BoxShadow(
                color: PortfolioColors.burgundy.withValues(alpha: 0.24),
                blurRadius: 36,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18 * u),
            child: Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(
                  child: widget.reducedMotion ||
                          widget.scrollOffsetListenable == null
                      ? portraitImage
                      : ValueListenableBuilder<double>(
                          valueListenable: widget.scrollOffsetListenable!,
                          builder: (_, offset, child) {
                            final clamped = offset.clamp(0.0, 900.0);
                            final scrollScale =
                                1.0 + (clamped * 0.00025).clamp(0.0, 0.08);
                            final scrollDrift =
                                (clamped * 0.045).clamp(0.0, 24.0);
                            return Transform.translate(
                              offset: Offset(0, scrollDrift),
                              child: Transform.scale(
                                scale: scrollScale,
                                alignment: Alignment.topCenter,
                                child: child,
                              ),
                            );
                          },
                          child: portraitImage,
                        ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 150 * u,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.78),
                          Colors.black.withValues(alpha: 0.94),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 16 * u,
                  right: 16 * u,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12 * u,
                      vertical: 6 * u,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6 * u,
                          height: 6 * u,
                          decoration: const BoxDecoration(
                            color: PortfolioColors.burgundyAccent,
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 7 * u),
                        Text(
                          'BENGALURU · 3.5+ YRS',
                          style: PortfolioType.archivo(
                            size: (compact ? 9.5 : 10.5) * u,
                            weight: 640,
                            width: 110,
                            color: PortfolioColors.textLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 16 * u,
                  right: 16 * u,
                  bottom: 16 * u,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: (compact ? 14 : 18) * u,
                      vertical: (compact ? 12 : 14) * u,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.84),
                      borderRadius: BorderRadius.circular(14 * u),
                      border: Border.all(
                        color: PortfolioColors.burgundy.withValues(alpha: 0.75),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'IDFC FIRST · TOUCHTIER · SMILIGENCE',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: PortfolioType.archivo(
                                  size: (compact ? 9 : 10) * u,
                                  weight: 620,
                                  width: 110,
                                  color: PortfolioColors.burgundyAccent,
                                ),
                              ),
                              SizedBox(height: 3 * u),
                              Text(
                                'Featured: Jupiter LMS [2026]',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: PortfolioType.interTight(
                                  size: (compact ? 13 : 14.5) * u,
                                  weight: 600,
                                  color: PortfolioColors.textLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 10 * u),
                        GestureDetector(
                          onTap: () => showCaseStudyModal(
                            context,
                            jupiterProject,
                            initialScreenshotIndex: 4,
                          ),
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 13 * u,
                                vertical: 8 * u,
                              ),
                              decoration: BoxDecoration(
                                color: PortfolioColors.burgundy,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Case Study ↗',
                                style: PortfolioType.interTight(
                                  size: (compact ? 11 : 12) * u,
                                  weight: 600,
                                  color: PortfolioColors.textLight,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildNavPill(double u, {required bool compact}) {
    final pillHeight = compact ? 40 * u : 46 * u;
    final itemWidth = compact ? 64 * u : 78 * u;
    final horizontalPad = 4 * u;
    final activeNav = ref.watch(
      portfolioNavigationProvider.select((s) => s.activeNavIndex),
    );
    final hoveredNav = ref.watch(
      portfolioNavigationProvider.select((s) => s.hoveredHeroNavIndex),
    );
    final targetIndex = hoveredNav ?? activeNav;
    final navItems = PortfolioNavigationViewModel.navLabels;

    return Container(
      height: pillHeight,
      padding: EdgeInsets.all(horizontalPad),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(pillHeight / 2),
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.12),
          width: 1,
        ),
      ),
      child: Stack(
        children: [
          AnimatedPositioned(
            duration: widget.reducedMotion
                ? Duration.zero
                : const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            left: targetIndex * itemWidth,
            top: 0,
            bottom: 0,
            width: itemWidth,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: PortfolioColors.burgundy,
                borderRadius: BorderRadius.circular((pillHeight - 8 * u) / 2),
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(navItems.length, (i) {
              final selected = i == targetIndex;
              return MouseRegion(
                cursor: SystemMouseCursors.click,
                onEnter: (_) => ref
                    .read(portfolioNavigationProvider.notifier)
                    .setHoveredHeroNav(i),
                onExit: (_) => ref
                    .read(portfolioNavigationProvider.notifier)
                    .setHoveredHeroNav(null),
                child: GestureDetector(
                  onTap: () => widget.onNavSelect(i),
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                    width: itemWidth,
                    height: pillHeight - 8 * u,
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 6 * u),
                          child: AnimatedDefaultTextStyle(
                            duration: widget.reducedMotion
                                ? Duration.zero
                                : const Duration(milliseconds: 180),
                            style: PortfolioType.interTight(
                              size: (compact ? 12.5 : 13.5) * u,
                              weight: 500,
                              color: selected
                                  ? PortfolioColors.textLight
                                  : PortfolioColors.ink,
                            ),
                            child: Text(navItems[i]),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _MaskedLineReveal extends StatelessWidget {
  const _MaskedLineReveal({
    required this.progress,
    required this.child,
  });

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: FractionalTranslation(
        translation: Offset(0, 1.0 - progress),
        child: Opacity(
          opacity: progress.clamp(0.0, 1.0),
          child: child,
        ),
      ),
    );
  }
}

class _HoverLiftButton extends StatefulWidget {
  const _HoverLiftButton({
    required this.width,
    required this.height,
    required this.onTap,
    required this.child,
    required this.reducedMotion,
    this.baseColor = PortfolioColors.ink,
    this.hoverColor = PortfolioColors.burgundy,
    this.borderColor,
    this.borderRadius,
  });

  final double width;
  final double height;
  final VoidCallback onTap;
  final Widget child;
  final bool reducedMotion;
  final Color baseColor;
  final Color hoverColor;
  final Color? borderColor;
  final double? borderRadius;

  @override
  State<_HoverLiftButton> createState() => _HoverLiftButtonState();
}

class _HoverLiftButtonState extends State<_HoverLiftButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final dy = _hovered && !widget.reducedMotion ? -1.5 : 0.0;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: widget.reducedMotion
              ? Duration.zero
              : const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0, dy, 0),
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: _hovered ? widget.hoverColor : widget.baseColor,
            borderRadius: BorderRadius.circular(
              widget.borderRadius ?? widget.height / 2,
            ),
            border: widget.borderColor != null
                ? Border.all(color: widget.borderColor!)
                : null,
          ),
          child: Center(child: widget.child),
        ),
      ),
    );
  }
}

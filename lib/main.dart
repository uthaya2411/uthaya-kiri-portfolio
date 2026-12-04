import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/portfolio_tokens.dart';
import 'core/utils/url_fragment_helper.dart';
import 'presentation/viewmodels/command_palette_viewmodel.dart';
import 'presentation/viewmodels/portfolio_content_viewmodel.dart';
import 'presentation/viewmodels/portfolio_navigation_viewmodel.dart';
import 'presentation/widgets/common/pointer_mark_overlay.dart';
import 'presentation/widgets/common/smooth_scroll_wrapper.dart';
import 'presentation/widgets/common/sticky_floating_nav.dart';
import 'presentation/widgets/modals/case_study_modal.dart';
import 'presentation/widgets/modals/command_palette_dialog.dart';
import 'presentation/widgets/modals/interactive_dialogs.dart';
import 'presentation/widgets/sections/contact_section.dart';
import 'presentation/widgets/sections/featured_projects_section.dart';
import 'presentation/widgets/sections/hero_section.dart';
import 'presentation/widgets/sections/statement_section.dart';
import 'presentation/widgets/sections/testimonials_section.dart';
import 'presentation/widgets/sections/trust_section.dart';

void main() {
  configureWebUrlStrategy();
  final isRecorder = Uri.base.queryParameters['rec'] == '1';
  final initialFragment = readCurrentUrlFragment();
  runApp(
    UthayaPortfolioApp(
      recorderMode: isRecorder,
      initialFragment: initialFragment,
    ),
  );
}

const bool _showTestimonials = false;

class _PortfolioScrollBehavior extends MaterialScrollBehavior {
  const _PortfolioScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
      };
}

/// Root Clean Architecture + MVVM + Riverpod application container.
class UthayaPortfolioApp extends StatelessWidget {
  const UthayaPortfolioApp({
    super.key,
    this.recorderMode = false,
    this.initialFragment = '',
  });

  final bool recorderMode;
  final String initialFragment;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp(
        title: 'Uthaya Kiri — Mobile Application Developer',
        debugShowCheckedModeBanner: false,
        scrollBehavior: const _PortfolioScrollBehavior(),
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: PortfolioColors.pureBlack,
          fontFamily: 'InterTight',
          useMaterial3: true,
        ),
        builder: (context, child) {
          return PointerMarkOverlay(
            child: child ?? const SizedBox.shrink(),
          );
        },
        onGenerateInitialRoutes: (_) => [
          MaterialPageRoute<void>(
            settings: const RouteSettings(name: '/'),
            builder: (_) => PortfolioLandingPage(
              recorderMode: recorderMode,
              initialFragment: initialFragment,
            ),
          ),
        ],
        onUnknownRoute: (settings) => MaterialPageRoute<void>(
          settings: const RouteSettings(name: '/'),
          builder: (_) => PortfolioLandingPage(
            recorderMode: recorderMode,
            initialFragment: initialFragment,
          ),
        ),
      ),
    );
  }
}

/// Primary landing view coordinating scroll-linked animations with Riverpod ViewModels.
class PortfolioLandingPage extends ConsumerStatefulWidget {
  const PortfolioLandingPage({
    super.key,
    this.recorderMode = false,
    this.initialFragment = '',
  });

  final bool recorderMode;
  final String initialFragment;

  @override
  ConsumerState<PortfolioLandingPage> createState() => _PortfolioLandingPageState();
}

class _PortfolioLandingPageState extends ConsumerState<PortfolioLandingPage>
    with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _statementKey = GlobalKey();
  final GlobalKey _workKey = GlobalKey();
  final GlobalKey _trustKey = GlobalKey();
  final GlobalKey _contactKey = GlobalKey();

  late final AnimationController _loadController;
  late final AnimationController _trustController;
  AnimationController? _recorderController;

  final ValueNotifier<double> _statementFillNotifier = ValueNotifier(0.0);
  final ValueNotifier<double> _scrollOffsetNotifier = ValueNotifier(0.0);
  final ValueNotifier<double> _scrollProgressNotifier = ValueNotifier(0.0);
  final ValueNotifier<bool> _heroActiveNotifier = ValueNotifier(true);

  bool _imagesPrecached = false;
  void Function()? _disposeFragmentListener;

  @override
  void initState() {
    super.initState();

    _loadController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();

    _trustController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    );

    if (widget.recorderMode) {
      _recorderController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 6200),
      )..forward();
    }

    _scrollController.addListener(_onScroll);
    _disposeFragmentListener = listenUrlFragmentChanges(_handleUrlFragment);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateScrollMetrics();
      final startupFrag = widget.initialFragment.trim().isNotEmpty
          ? widget.initialFragment.trim()
          : readCurrentUrlFragment();
      if (startupFrag.isNotEmpty) {
        _handleUrlFragment(startupFrag);
      }
    });
  }

  @override
  void didUpdateWidget(covariant PortfolioLandingPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialFragment != oldWidget.initialFragment &&
        widget.initialFragment.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleUrlFragment(widget.initialFragment);
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_imagesPrecached) {
      _imagesPrecached = true;
      // Only decode the above-the-fold hero portrait on boot so Skwasm isn't
      // blocked decoding all 9 offscreen modal screenshots before first paint.
      precacheImage(
        ResizeImage(
          const AssetImage(PortfolioMedia.heroPortrait),
          width: 960,
        ),
        context,
      );
    }
  }

  @override
  void dispose() {
    _disposeFragmentListener?.call();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _loadController.dispose();
    _trustController.dispose();
    _recorderController?.dispose();
    _statementFillNotifier.dispose();
    _scrollOffsetNotifier.dispose();
    _scrollProgressNotifier.dispose();
    _heroActiveNotifier.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!mounted) return;
    _updateScrollMetrics();
  }

  double? _topYFor(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return null;
    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero).dy;
  }

  void _updateScrollMetrics() {
    if (!mounted) return;
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final hasClients = _scrollController.hasClients;
    final offset = hasClients ? _scrollController.offset : 0.0;
    final maxExtent = hasClients ? _scrollController.position.maxScrollExtent : 0.0;

    var statementFill = 0.0;
    double heroBottomY = viewportHeight;
    final stmtCtx = _statementKey.currentContext;
    if (stmtCtx != null) {
      final box = stmtCtx.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) {
        final top = box.localToGlobal(Offset.zero).dy;
        heroBottomY = top;
        final startY = viewportHeight * 0.72;
        final endY = viewportHeight * 0.14 - box.size.height * 0.28;
        final span = (startY - endY).abs().clamp(1.0, double.infinity);
        statementFill = ((startY - top) / span).clamp(0.0, 1.0);
      }
    }

    final trustTop = _topYFor(_trustKey);
    final workTop = _topYFor(_workKey);
    final contactTop = _topYFor(_contactKey);
    final shouldTriggerTrust =
        trustTop != null && trustTop <= viewportHeight * 0.86;

    final alreadyTriggered = ref.read(
      portfolioNavigationProvider.select((s) => s.trustTriggered),
    );
    if (!alreadyTriggered && shouldTriggerTrust) {
      _trustController.forward();
    }

    int derivedActiveNav = 0;
    if (contactTop != null && contactTop <= viewportHeight * 0.62) {
      derivedActiveNav = 3;
    } else if (trustTop != null && trustTop <= viewportHeight * 0.45) {
      derivedActiveNav = 2;
    } else if (workTop != null && workTop <= viewportHeight * 0.45) {
      derivedActiveNav = 1;
    }

    final showSticky = offset > (PortfolioScale.isMobile(MediaQuery.sizeOf(context).width) ? 340 : 480);

    final heroScroll = offset.clamp(0.0, 900.0);
    if ((_scrollOffsetNotifier.value - heroScroll).abs() >= 0.5) {
      _scrollOffsetNotifier.value = heroScroll;
    }
    final heroActive = offset <= 880.0;
    if (_heroActiveNotifier.value != heroActive) {
      _heroActiveNotifier.value = heroActive;
    }
    if ((_statementFillNotifier.value - statementFill).abs() >= 0.002) {
      _statementFillNotifier.value = statementFill;
    }
    final normalizedProgress =
        maxExtent > 0 ? (offset / maxExtent).clamp(0.0, 1.0) : 0.0;
    if ((_scrollProgressNotifier.value - normalizedProgress).abs() >= 0.002) {
      _scrollProgressNotifier.value = normalizedProgress;
    }

    ref.read(portfolioNavigationProvider.notifier).updateScrollMetrics(
          scrollOffset: offset,
          maxScrollExtent: maxExtent,
          statementProgress: statementFill,
          heroBottomViewportY: heroBottomY,
          activeNavIndex: derivedActiveNav,
          showStickyNav: showSticky,
          shouldTriggerTrust: shouldTriggerTrust,
        );
  }

  Future<void> _scrollToKey(GlobalKey key) async {
    final ctx = key.currentContext;
    if (ctx == null) return;
    await Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeInOutCubic,
    );
  }

  void _scrollToTop() {
    ref.read(portfolioNavigationProvider.notifier).setActiveNav(0);
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _openCaseStudyByIndex(int idx, {int initialShot = 0}) {
    final projects = ref.read(projectsProvider);
    if (idx < 0 || idx >= projects.length) return;
    ref.read(portfolioNavigationProvider.notifier).setActiveNav(1);
    _scrollToKey(_workKey);
    showCaseStudyModal(
      context,
      projects[idx],
      initialScreenshotIndex: initialShot,
    );
  }

  void _openCommandPalette() {
    showCommandPaletteDialog(
      context,
      onExecuteCommand: _executeCommand,
    );
  }

  void _executeCommand(CommandActionKind kind) {
    final profile = ref.read(portfolioProfileProvider);
    final actions = ref.read(portfolioActionsProvider.notifier);

    switch (kind) {
      case CommandActionKind.navHome:
        _handleNavSelect(0);
      case CommandActionKind.navWork:
        _handleNavSelect(1);
      case CommandActionKind.navAbout:
        _handleNavSelect(2);
      case CommandActionKind.navContact:
        _handleNavSelect(3);
      case CommandActionKind.projectJupiter:
        replaceUrlFragment('jupiter');
        _openCaseStudyByIndex(0, initialShot: 4);
      case CommandActionKind.projectTouchTier:
        replaceUrlFragment('touchtier');
        _openCaseStudyByIndex(1);
      case CommandActionKind.projectGarageGuys:
        replaceUrlFragment('garage-guys');
        _openCaseStudyByIndex(2);
      case CommandActionKind.projectTrackly:
        replaceUrlFragment('trackly');
        _openCaseStudyByIndex(3);
      case CommandActionKind.openResumeModal:
        replaceUrlFragment('resume');
        showPortfolioResumeModal(context);
      case CommandActionKind.downloadResume:
        actions.downloadResume();
      case CommandActionKind.copyEmail:
        actions.copyToClipboard(profile.email, label: 'Email');
      case CommandActionKind.copyPhone:
        actions.copyToClipboard(profile.phoneDisplay, label: 'Phone');
      case CommandActionKind.openWhatsApp:
        actions.openWhatsAppChat();
    }
  }

  void _handleUrlFragment(String rawFragment) {
    if (!mounted) return;
    var fragment = rawFragment.trim().toLowerCase();
    while (fragment.startsWith('#') || fragment.startsWith('/')) {
      fragment = fragment.substring(1);
    }
    while (fragment.endsWith('/')) {
      fragment = fragment.substring(0, fragment.length - 1);
    }
    if (fragment.isEmpty) return;

    void popModalsIfOpen() {
      final nav = Navigator.of(context);
      if (nav.canPop()) {
        nav.popUntil((route) => route.isFirst);
      }
    }

    switch (fragment) {
      case 'work':
      case 'projects':
        popModalsIfOpen();
        ref.read(portfolioNavigationProvider.notifier).setActiveNav(1);
        _scrollToKey(_workKey);
      case 'about':
      case 'proof':
        popModalsIfOpen();
        ref.read(portfolioNavigationProvider.notifier).setActiveNav(2);
        _scrollToKey(_trustKey);
      case 'contact':
      case 'inquiries':
        popModalsIfOpen();
        ref.read(portfolioNavigationProvider.notifier).setActiveNav(3);
        _scrollToKey(_contactKey);
      case 'jupiter':
        popModalsIfOpen();
        _openCaseStudyByIndex(0, initialShot: 4);
      case 'touchtier':
        popModalsIfOpen();
        _openCaseStudyByIndex(1);
      case 'garage-guys':
        popModalsIfOpen();
        _openCaseStudyByIndex(2);
      case 'trackly':
        popModalsIfOpen();
        _openCaseStudyByIndex(3);
      case 'resume':
        popModalsIfOpen();
        showPortfolioResumeModal(context);
      case 'home':
        popModalsIfOpen();
        _scrollToTop();
    }
  }

  void _handleNavSelect(int index) {
    ref.read(portfolioNavigationProvider.notifier).setActiveNav(index);
    switch (index) {
      case 0:
        replaceUrlFragment('');
        _scrollToTop();
      case 1:
        replaceUrlFragment('work');
        _scrollToKey(_workKey);
      case 2:
        replaceUrlFragment('about');
        _scrollToKey(_trustKey);
      case 3:
        replaceUrlFragment('contact');
        _scrollToKey(_contactKey);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (reducedMotion) {
      if (_loadController.value < 1.0) _loadController.value = 1.0;
      if (_trustController.value < 1.0) _trustController.value = 1.0;
    }

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true):
            _openCommandPalette,
        const SingleActivator(LogicalKeyboardKey.keyK, control: true):
            _openCommandPalette,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: PortfolioColors.pureBlack,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final viewportW = constraints.maxWidth;
          final isMobile = PortfolioScale.isMobile(viewportW);
          final u = PortfolioScale.unitFor(viewportW);

          return Stack(
            children: [
              SmoothWebScroll(
                controller: _scrollController,
                reducedMotion: reducedMotion,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      RepaintBoundary(
                        child: HeroSection(
                          u: u,
                          isMobile: isMobile,
                          loadProgress: _loadController,
                          reducedMotion: reducedMotion,
                          onNavSelect: _handleNavSelect,
                          onContactTap: () => _handleNavSelect(3),
                          onCommandPaletteTap: _openCommandPalette,
                          scrollOffsetListenable: _scrollOffsetNotifier,
                          showcaseActiveListenable: _heroActiveNotifier,
                        ),
                      ),
                      RepaintBoundary(
                        child: widget.recorderMode &&
                                _recorderController != null
                            ? AnimatedBuilder(
                                animation: _recorderController!,
                                builder: (_, _) {
                                  final recSec =
                                      _recorderController!.value * 6.2;
                                  final recFill =
                                      ((recSec - 1.3) / (4.2 - 1.3))
                                          .clamp(0.0, 1.0);
                                  return StatementSection(
                                    key: _statementKey,
                                    u: u,
                                    isMobile: isMobile,
                                    fillProgress: reducedMotion ? 1.0 : recFill,
                                    onScrollDownTap: () =>
                                        _scrollToKey(_statementKey),
                                  );
                                },
                              )
                            : StatementSection(
                                key: _statementKey,
                                u: u,
                                isMobile: isMobile,
                                fillListenable: _statementFillNotifier,
                                onScrollDownTap: () =>
                                    _scrollToKey(_statementKey),
                              ),
                      ),
                      RepaintBoundary(
                        child: widget.recorderMode &&
                                _recorderController != null
                            ? AnimatedBuilder(
                                animation: _recorderController!,
                                builder: (_, _) {
                                  final recSec =
                                      _recorderController!.value * 6.2;
                                  final t = ((recSec - 3.5) / (5.2 - 3.5))
                                      .clamp(0.0, 1.0);
                                  return FeaturedProjectsSection(
                                    key: _workKey,
                                    u: u,
                                    isMobile: isMobile,
                                    reducedMotion: reducedMotion,
                                    scrollListenable: _scrollController,
                                    recorderProgress: t,
                                  );
                                },
                              )
                            : FeaturedProjectsSection(
                                key: _workKey,
                                u: u,
                                isMobile: isMobile,
                                reducedMotion: reducedMotion,
                                scrollListenable: _scrollController,
                              ),
                      ),
                      RepaintBoundary(
                        child: widget.recorderMode &&
                                _recorderController != null
                            ? AnimatedBuilder(
                                animation: _recorderController!,
                                builder: (_, _) {
                                  final recSec =
                                      _recorderController!.value * 6.2;
                                  final t = ((recSec - 3.5) / (5.2 - 3.5))
                                      .clamp(0.0, 1.0);
                                  return TrustSection(
                                    key: _trustKey,
                                    u: u,
                                    isMobile: isMobile,
                                    entranceProgress: reducedMotion ? 1.0 : t,
                                    reducedMotion: reducedMotion,
                                    recorderAwardsLift: recSec >= 5.3,
                                    scrollListenable: _scrollController,
                                    recorderProgress: t,
                                  );
                                },
                              )
                            : TrustSection(
                                key: _trustKey,
                                u: u,
                                isMobile: isMobile,
                                entranceListenable: _trustController,
                                reducedMotion: reducedMotion,
                                recorderAwardsLift: false,
                                scrollListenable: _scrollController,
                              ),
                      ),
                      // Testimonials hidden until named, attributable quotes exist.
                      if (_showTestimonials)
                      RepaintBoundary(
                        child: widget.recorderMode &&
                                _recorderController != null
                            ? AnimatedBuilder(
                                animation: _recorderController!,
                                builder: (_, _) {
                                  final recSec =
                                      _recorderController!.value * 6.2;
                                  final t = ((recSec - 3.5) / (5.2 - 3.5))
                                      .clamp(0.0, 1.0);
                                  return TestimonialsSection(
                                    u: u,
                                    isMobile: isMobile,
                                    reducedMotion: reducedMotion,
                                    scrollListenable: _scrollController,
                                    recorderProgress: t,
                                  );
                                },
                              )
                            : TestimonialsSection(
                                u: u,
                                isMobile: isMobile,
                                reducedMotion: reducedMotion,
                                scrollListenable: _scrollController,
                              ),
                      ),
                      RepaintBoundary(
                        child: ContactSection(
                          key: _contactKey,
                          u: u,
                          isMobile: isMobile,
                          onBackToTop: _scrollToTop,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Compact Desktop Left Rail OR Mobile/Tablet Docked Bottom Bar
              if (PortfolioScale.isCompactNav(viewportW))
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: StickyFloatingNav(
                    u: u,
                    isMobile: isMobile,
                    isBottomBar: true,
                    reducedMotion: reducedMotion,
                    onNavSelect: _handleNavSelect,
                    onCommandPaletteTap: _openCommandPalette,
                    scrollProgressListenable: _scrollProgressNotifier,
                  ),
                )
              else
                Positioned(
                  top: 0,
                  bottom: 0,
                  left: 0,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: StickyFloatingNav(
                      u: u,
                      isMobile: isMobile,
                      reducedMotion: reducedMotion,
                      onNavSelect: _handleNavSelect,
                      onCommandPaletteTap: _openCommandPalette,
                      scrollProgressListenable: _scrollProgressNotifier,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
        ),
      ),
    );
  }
}

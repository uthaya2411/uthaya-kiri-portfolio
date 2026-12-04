import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uthaya_portfolio/main.dart';
import 'package:uthaya_portfolio/presentation/widgets/common/brand_icons.dart';
import 'package:uthaya_portfolio/presentation/widgets/common/editorial_painters.dart';
import 'package:uthaya_portfolio/presentation/widgets/common/sticky_floating_nav.dart';
import 'package:uthaya_portfolio/presentation/viewmodels/contact_inquiry_viewmodel.dart';
import 'package:uthaya_portfolio/presentation/viewmodels/pointer_mark_viewmodel.dart';
import 'package:uthaya_portfolio/presentation/viewmodels/portfolio_content_viewmodel.dart';
import 'package:uthaya_portfolio/presentation/viewmodels/portfolio_navigation_viewmodel.dart';

void main() {
  testWidgets('Resume portfolio renders desktop 1440 layout without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 938);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UthayaPortfolioApp());
    await tester.pump(const Duration(milliseconds: 1700));

    expect(find.text('SENIOR'), findsOneWidget);
    expect(find.text('FLUTTER'), findsOneWidget);
    expect(find.text('ENGINEER.'), findsOneWidget);
    expect(find.text('UTHAYA KIRI'), findsAtLeastNWidgets(1));
    expect(find.text('Engineering\nCase Studies'), findsOneWidget);
    expect(find.text('Professional Experience & Credentials'), findsOneWidget);
    expect(find.text('Download Resume (PDF)'), findsAtLeastNWidgets(2));
    expect(find.byIcon(Icons.download_rounded), findsAtLeastNWidgets(2));
    expect(find.text('Chat on WhatsApp ↗'), findsOneWidget);
    expect(find.text('LinkedIn ↗'), findsAtLeastNWidgets(2));
    expect(find.text('GitHub ↗'), findsAtLeastNWidgets(2));
    // Testimonials are hidden until named quotes exist.
    expect(find.text('Built to Earn Trust\nin Production'), findsNothing);
    expect(find.text('Hiring a Senior\nMobile Engineer?'), findsOneWidget);
    expect(find.text('OPEN CASE STUDY ↗'), findsNWidgets(4));
    expect(find.text('Explore Case Study & Architecture'), findsNWidgets(4));
    expect(find.byType(BrandIcon), findsAtLeastNWidgets(12));
    // Phone number is intentionally not displayed on the page.
    expect(find.textContaining('9942467246'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Resume portfolio renders mobile 390 layout without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UthayaPortfolioApp());
    await tester.pump(const Duration(milliseconds: 1700));

    expect(find.text('SENIOR'), findsOneWidget);
    expect(find.text('ENGINEER.'), findsOneWidget);
    expect(find.text('Engineering\nCase Studies'), findsOneWidget);
    expect(find.text('TAP TO OPEN ↗'), findsNWidgets(4));
    expect(find.text('Explore Case Study & Architecture'), findsNWidgets(4));
    final trustTitleRect = tester.getRect(
      find.text('Proven at\nEnterprise\n& Production\nScale'),
    );
    final starburstPaintFinder = find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is AsteriskTilePainter,
    );
    expect(starburstPaintFinder, findsOneWidget);
    final starburstRect = tester.getRect(starburstPaintFinder);
    expect(trustTitleRect.right, lessThanOrEqualTo(starburstRect.left));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Case study modal opens with 5-part framework and architecture tab',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 938);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UthayaPortfolioApp());
    await tester.pump(const Duration(milliseconds: 1700));

    final playLabel = find.text('LIVE GOOGLE PLAY STORE RELEASES');
    await Scrollable.ensureVisible(
      tester.element(playLabel),
      alignment: 0.5,
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(playLabel);
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('LIVE GOOGLE PLAY RELEASES (7)'), findsOneWidget);
    expect(find.text('01 / CONTEXT & STAKES'), findsOneWidget);
    expect(find.text('02 / CONSTRAINTS'), findsOneWidget);
    expect(find.text('03 / ARCHITECTURE & KEY DECISIONS'), findsOneWidget);
    expect(find.text('04 / MEASURABLE OUTCOME'), findsOneWidget);
    expect(find.text('05 / STACK & DELIVERABLES'), findsOneWidget);

    await tester.tap(find.text('Architecture Flow'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.text('CLEAN ARCHITECTURE · INTERACTIVE LAYER FLOW'),
      findsOneWidget,
    );
    expect(find.text('Shared Venue Loyalty & Coupon Shell'), findsOneWidget);

    await tester.tap(find.text('Kotlin BLE Scanner & Android 13 Services'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.text('LAYER 04 BLUEPRINT · NATIVE HARDWARE LAYER'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Jupiter LMS showcase opens full-screen zoomable lightbox',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 938);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UthayaPortfolioApp());
    await tester.pump(const Duration(milliseconds: 1700));

    final caseStudyCta = find.text('Case Study ↗');
    await tester.ensureVisible(caseStudyCta);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(caseStudyCta);
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('3D APPLICATION SHOWCASE (5 / 9)'), findsOneWidget);

    await tester.tap(find.text('Full Screen'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('LIGHTBOX INSPECTION · SCREEN 5 / 9'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_forward).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('LIGHTBOX INSPECTION · SCREEN 6 / 9'), findsOneWidget);

    await tester.fling(find.byType(PageView).last, const Offset(-500, 0), 1200);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('LIGHTBOX INSPECTION · SCREEN 7 / 9'), findsOneWidget);

    await tester.fling(find.byType(PageView).last, const Offset(500, 0), 1200);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('LIGHTBOX INSPECTION · SCREEN 6 / 9'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });

  testWidgets('iPhone SE (375x667) renders CaseStudyModal and Lightbox swipe cleanly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UthayaPortfolioApp());
    await tester.pump(const Duration(milliseconds: 1700));

    final caseStudyCta = find.text('Case Study ↗');
    await Scrollable.ensureVisible(
      tester.element(caseStudyCta),
      alignment: 0.5,
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(caseStudyCta);
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('3D APPLICATION SHOWCASE (5 / 9)'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Architecture Flow'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.text('CLEAN ARCHITECTURE · INTERACTIVE LAYER FLOW'),
      findsOneWidget,
    );

    await tester.tap(find.text('Case Study Brief'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Full Screen'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('LIGHTBOX INSPECTION · SCREEN 5 / 9'), findsOneWidget);

    await tester.drag(find.byType(PageView).last, const Offset(-260, 0));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('LIGHTBOX INSPECTION · SCREEN 6 / 9'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Case study filter bar filters cards reactively via Riverpod',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 938);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UthayaPortfolioApp());
    await tester.pump(const Duration(milliseconds: 1700));

    expect(find.text('All (4)'), findsOneWidget);
    expect(find.text('Garage Guys'), findsOneWidget);

    final fintechChip = find.text('FinTech (2)');
    await Scrollable.ensureVisible(
      tester.element(fintechChip),
      alignment: 0.4,
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(fintechChip);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Jupiter LMS'), findsOneWidget);
    expect(find.text('Trackly Pro'), findsOneWidget);
    expect(find.text('Garage Guys'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Trust section engineering pillar explorer updates trade-off panel',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 938);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UthayaPortfolioApp());
    await tester.pump(const Duration(milliseconds: 1700));

    final nativePillar = find.text('02 / NATIVE DEPTH');
    await Scrollable.ensureVisible(
      tester.element(nativePillar),
      alignment: 0.4,
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.text('Incremental Modularization vs. Big-Bang Rewrites'),
      findsOneWidget,
    );

    await tester.tap(nativePillar);
    await tester.pump(const Duration(milliseconds: 350));

    expect(
      find.text('Custom Kotlin Platform Channels vs. Brittle Plugins'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Recorder mode (?rec=1) drives statement and trust counters on time',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 938);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UthayaPortfolioApp(recorderMode: true));
    await tester.pump(const Duration(milliseconds: 5500));

    expect(find.text('600+'), findsOneWidget);
    expect(find.text('100%'), findsAtLeastNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sticky floating nav reveals after scrolling past Hero on desktop',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 938);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UthayaPortfolioApp());
    await tester.pump(const Duration(milliseconds: 1700));

    final navContainer = ProviderScope.containerOf(
      tester.element(find.byType(PortfolioLandingPage)),
    );
    expect(navContainer.read(portfolioNavigationProvider).showStickyNav, isFalse);

    await Scrollable.ensureVisible(
      tester.element(find.text('Engineering\nCase Studies')),
      alignment: 0.2,
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(navContainer.read(portfolioNavigationProvider).showStickyNav, isTrue);
    expect(
      navContainer.read(portfolioNavigationProvider).scrollProgress,
      greaterThan(0.0),
    );
    final desktopNav = tester.widget<StickyFloatingNav>(
      find.byType(StickyFloatingNav),
    );
    expect(desktopNav.isBottomBar, isFalse);
    final navRect = tester.getRect(find.byType(StickyFloatingNav));
    final expFinder = find.byWidgetPredicate(
      (w) => w is RichText && w.text.toPlainText().startsWith('EXP '),
    );
    expect(expFinder, findsOneWidget);
    final expRect = tester.getRect(expFinder);
    final caseTitleRect = tester.getRect(find.text('Engineering\nCase Studies'));
    expect(navRect.right, lessThanOrEqualTo(expRect.left));
    expect(navRect.right, lessThanOrEqualTo(caseTitleRect.left));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sticky floating nav reveals after scrolling past Hero on mobile',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UthayaPortfolioApp());
    await tester.pump(const Duration(milliseconds: 1700));

    final navContainer = ProviderScope.containerOf(
      tester.element(find.byType(PortfolioLandingPage)),
    );
    expect(navContainer.read(portfolioNavigationProvider).showStickyNav, isFalse);

    await Scrollable.ensureVisible(
      tester.element(find.text('Engineering\nCase Studies')),
      alignment: 0.2,
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(navContainer.read(portfolioNavigationProvider).showStickyNav, isTrue);
    expect(
      navContainer.read(portfolioNavigationProvider).scrollProgress,
      greaterThan(0.0),
    );
    final mobileNav = tester.widget<StickyFloatingNav>(
      find.byType(StickyFloatingNav),
    );
    expect(mobileNav.isBottomBar, isTrue);
    final mobileNavRect = tester.getRect(find.byType(StickyFloatingNav));
    expect(mobileNavRect.left, 0.0);
    expect(mobileNavRect.width, 390.0);
    expect(mobileNavRect.bottom, closeTo(844.0, 2.0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tablet 768 docks bottom navigation bar flush across the bottom',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(768, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UthayaPortfolioApp());
    await tester.pump(const Duration(milliseconds: 1700));

    await Scrollable.ensureVisible(
      tester.element(find.text('Engineering\nCase Studies')),
      alignment: 0.2,
    );
    await tester.pump(const Duration(milliseconds: 400));

    final tabletNav = tester.widget<StickyFloatingNav>(
      find.byType(StickyFloatingNav),
    );
    expect(tabletNav.isBottomBar, isTrue);
    final rect = tester.getRect(find.byType(StickyFloatingNav));
    expect(rect.left, 0.0);
    expect(rect.width, 768.0);
    expect(rect.bottom, closeTo(1024.0, 2.0));
    expect(tester.takeException(), isNull);
  });

  test('Clean Architecture domain & MVVM ViewModels compose inquiry state', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final overview = container.read(portfolioOverviewProvider);
    expect(overview.experienceTimeline.length, 3);
    expect(overview.projects.length, 4);
    expect(overview.profile.whatsAppDigits, '919942467246');

    final inquiryVm = container.read(contactInquiryProvider.notifier);
    inquiryVm.selectScope(2);
    inquiryVm.selectTimeline(1);
    inquiryVm.updateName('Alex');
    inquiryVm.submit();

    final state = container.read(contactInquiryProvider);
    expect(state.submitted, isTrue);
    expect(state.composeWhatsAppMessage(), contains('Android → Flutter Migration'));
    expect(state.composeWhatsAppMessage(), contains('From: Alex'));
  });

  testWidgets('Mouse pointer drag mark switches palette between light Home and dark sections',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 938);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UthayaPortfolioApp());
    await tester.pump(const Duration(milliseconds: 1700));

    final container = ProviderScope.containerOf(
      tester.element(find.byType(PortfolioLandingPage)),
    );

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(200, 200));
    await mouse.moveTo(const Offset(210, 200));
    await tester.pump(const Duration(milliseconds: 60));

    final lightState = container.read(pointerMarkProvider);
    expect(lightState.visible, isTrue);
    expect(lightState.surfaceTone, PointerSurfaceTone.onLightHome);
    expect(lightState.isDragging, isFalse);

    await mouse.down(const Offset(200, 200));
    await mouse.moveBy(const Offset(40, 20));
    await tester.pump(const Duration(milliseconds: 60));
    expect(container.read(pointerMarkProvider).isDragging, isTrue);

    await mouse.up();
    await tester.pump(const Duration(milliseconds: 60));
    expect(container.read(pointerMarkProvider).isDragging, isFalse);

    await Scrollable.ensureVisible(
      tester.element(find.text('Engineering\nCase Studies')),
      alignment: 0.2,
    );
    await tester.pump(const Duration(milliseconds: 400));

    await mouse.moveTo(const Offset(300, 300));
    await tester.pump(const Duration(milliseconds: 60));
    expect(
      container.read(pointerMarkProvider).surfaceTone,
      PointerSurfaceTone.onDarkContent,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Hero dark sub-card switches pointer tone and Copy Email triggers toast',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 938);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UthayaPortfolioApp());
    await tester.pump(const Duration(milliseconds: 1700));

    final container = ProviderScope.containerOf(
      tester.element(find.byType(PortfolioLandingPage)),
    );

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(100, 100));
    await mouse.moveTo(const Offset(105, 105));
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      container.read(pointerMarkProvider).surfaceTone,
      PointerSurfaceTone.onLightHome,
    );

    // Move directly over the dark 3D Portrait Showcase card inside Hero
    final showcaseCenter = tester.getCenter(
      find.text('Featured: Jupiter LMS [2026]'),
    );
    await mouse.moveTo(showcaseCenter);
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      container.read(pointerMarkProvider).surfaceTone,
      PointerSurfaceTone.onDarkContent,
    );

    // Move back to light Hero paper top-left
    await mouse.moveTo(const Offset(120, 120));
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      container.read(pointerMarkProvider).surfaceTone,
      PointerSurfaceTone.onLightHome,
    );

    // Copy Email triggers action toast notification
    final copyEmailBtn = find.text('Copy Email');
    await Scrollable.ensureVisible(
      tester.element(copyEmailBtn),
      alignment: 0.5,
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(copyEmailBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(container.read(portfolioActionsProvider).actionSequence, 1);
    expect(find.text('Email copied: uthayakiri24@gmail.com'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Garage Guys bilingual toggle, Trackly stage, Email inquiry & Command Palette work',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 938);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UthayaPortfolioApp());
    await tester.pump(const Duration(milliseconds: 1700));

    final container = ProviderScope.containerOf(
      tester.element(find.byType(PortfolioLandingPage)),
    );

    // 1. Bilingual Garage Guys card toggle
    final tamilPill = find.text('தமிழ்');
    await Scrollable.ensureVisible(
      tester.element(tamilPill),
      alignment: 0.5,
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('READY · WHATSAPP PDF'), findsOneWidget);

    await tester.tap(tamilPill);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('நிறைவு · WhatsApp PDF'), findsOneWidget);

    // 2. Trackly Wealth stage renders cleanly
    expect(find.text('MULTI-LEDGER WEALTH ENGINE'), findsOneWidget);
    expect(find.text('RIVERPOD · LIVE SYNC'), findsOneWidget);

    // 3. Mailto inquiry button emits toast cleanly
    final sendEmailBtn = find.text('Send Email ↗');
    await Scrollable.ensureVisible(
      tester.element(sendEmailBtn),
      alignment: 0.5,
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(sendEmailBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(
      container.read(portfolioActionsProvider).lastActionLabel,
      'Opening email draft',
    );
    expect(
      container.read(contactInquiryProvider).composeEmailSubject(),
      contains('Portfolio Inquiry:'),
    );

    // 4. Command Palette opens from visible StickyFloatingNav pill, filters, and executes case study jump
    await tester.tap(find.text('⌘K').last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.text('Search case studies, actions, or sections...'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField).first, 'Trackly');
    await tester.pump(const Duration(milliseconds: 200));
    final tracklyItem = find.text('Trackly Pro — Multi-Ledger Wealth Tracker');
    expect(tracklyItem, findsOneWidget);

    await tester.tap(tracklyItem);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('01 / CONTEXT & STAKES'), findsOneWidget);
    expect(find.text('GitHub Repo ↗'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('StickyFloatingNav handles short viewports without Column overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 320);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UthayaPortfolioApp());
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -600));
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
  });

  testWidgets('Direct URL deep links open Jupiter case study and Resume modal cleanly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 938);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UthayaPortfolioApp(initialFragment: 'jupiter'));
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('3D APPLICATION SHOWCASE (5 / 9)'), findsOneWidget);
    expect(find.text('01 / CONTEXT & STAKES'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    await tester.pumpWidget(const UthayaPortfolioApp(initialFragment: '#/resume'));
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('EXPERIENCE'), findsOneWidget);
    expect(find.text('EDUCATION'), findsAtLeastNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}

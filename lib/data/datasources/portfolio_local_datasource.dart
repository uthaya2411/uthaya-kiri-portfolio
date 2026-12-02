import '../../domain/entities/portfolio_entities.dart';

/// Local static datasource containing Uthaya Kiri's verified portfolio records.
class PortfolioLocalDataSource {
  const PortfolioLocalDataSource();

  static const PortfolioProfile _profile = PortfolioProfile(
    name: 'Uthaya Kiri',
    headline: 'Mobile Application Developer · Bengaluru',
    location: 'Bengaluru, India',
    email: 'uthayakiri24@gmail.com',
    phoneDisplay: '+91-9942467246',
    whatsAppDigits: '919942467246',
    linkedInUrl: 'https://linkedin.com/in/uthaya-kiri-219ab219b',
    gitHubUrl: 'https://github.com/uthaya2411',
    tracklyRepoUrl: 'https://github.com/uthaya2411/Trackly',
    resumeAssetPath: 'assets/documents/Uthaya_Kiri_Resume.pdf',
    resumeDownloadFileName: 'Uthaya_Kiri_Resume.pdf',
    educationSummary:
        'MCA (2024) · Madurai Kamaraj University   |   BCA (2021) · The American College, Madurai',
  );

  static const List<ExperienceEntry> _experienceTimeline = [
    ExperienceEntry(
      index: '01',
      period: 'Feb 2025 – Aug 2026',
      role: 'Analyst - Application Development',
      company: 'IDFC FIRST BHARAT',
      location: 'Enterprise FinTech',
      summary:
          'Engineered & maintained Jupiter LMS (8,000+ users, 600+ branches, zero downtime). Spearheaded migration of 30+ native Android modules to Flutter, built MVVM role workflows, geolocation Centre Validation, FCM, Retrofit, SQLite & Workspace MDM.',
      metrics: ['8,000+ Users', '+40% Deployment', '+30% Throughput'],
    ),
    ExperienceEntry(
      index: '02',
      period: 'Jun 2023 – Jan 2025',
      role: 'Mobile Application Developer',
      company: 'TOUCHTIER Technology',
      location: 'Madurai',
      summary:
          'Delivered 6+ production hospitality & loyalty apps (MTG, TTG, VenueMetro, Club Sapphire, SGLC, LCCG) with 100% crash-free sessions. Architected reusable Kotlin/Android bridges (-35% duplication), Bluetooth Beacon triggers & Android 13 compliance.',
      metrics: ['100% Crash-Free', '-35% Duplication', 'BLE Beacons'],
    ),
    ExperienceEntry(
      index: '03',
      period: 'Dec 2022 – May 2023',
      role: 'Android Developer',
      company: 'SMILIGENCE',
      location: 'Madurai',
      summary:
          'Independently designed, developed, and launched Garage Guys—a bilingual (Tamil/English) service booking app—on Google Play Store within 5 months with Firebase Auth/RTDB/Storage, SMS alerts & dynamic WhatsApp PDF service records.',
      metrics: ['5-Month Launch', 'Bilingual App', 'WhatsApp PDF'],
    ),
  ];

  static const List<ProjectScreenshot> _jupiterScreenshots = [
    ProjectScreenshot(
      assetPath: 'assets/images/jupiter/1.png',
      title: 'User Registration',
      description: 'Secure employee onboarding process.',
    ),
    ProjectScreenshot(
      assetPath: 'assets/images/jupiter/2.png',
      title: 'OTP Verification',
      description: 'Mobile number verification.',
    ),
    ProjectScreenshot(
      assetPath: 'assets/images/jupiter/3.png',
      title: 'MPIN Setup',
      description: 'Secure authentication setup.',
    ),
    ProjectScreenshot(
      assetPath: 'assets/images/jupiter/4.png',
      title: 'Secure Login',
      description: 'Quick and secure employee access.',
    ),
    ProjectScreenshot(
      assetPath: 'assets/images/jupiter/5.png',
      title: 'Application Dashboard',
      description: 'Centralized application navigation.',
    ),
    ProjectScreenshot(
      assetPath: 'assets/images/jupiter/6.png',
      title: 'Action Hub',
      description: 'Task and action management.',
    ),
    ProjectScreenshot(
      assetPath: 'assets/images/jupiter/7.jpeg',
      title: 'Lead Management',
      description: 'Lead tracking and status updates.',
    ),
    ProjectScreenshot(
      assetPath: 'assets/images/jupiter/8.jpeg',
      title: 'Create Lead',
      description: 'Streamlined lead creation workflow.',
    ),
    ProjectScreenshot(
      assetPath: 'assets/images/jupiter/9.jpeg',
      title: 'Centre Location Tagging',
      description: 'Location tagging and validation.',
    ),
  ];

  static const List<ProjectAppLink> _touchTierLinks = [
    ProjectAppLink(
      name: 'Mounties Group',
      url: 'https://play.google.com/store/apps/details?id=net.redeemx.patron.mtg',
    ),
    ProjectAppLink(
      name: 'Pegasus Rewards',
      url: 'https://play.google.com/store/apps/details?id=net.redeemx.patron.plg',
    ),
    ProjectAppLink(
      name: 'St. George Rewards',
      url:
          'https://play.google.com/store/apps/details?id=net.redeemx.patron.sglc',
    ),
    ProjectAppLink(
      name: 'Toronto Workers Club',
      url: 'https://play.google.com/store/apps/details?id=net.redeemx.patron.twc',
    ),
    ProjectAppLink(
      name: 'Doxa Rewards',
      url:
          'https://play.google.com/store/apps/details?id=net.redeemx.patron.clocks',
    ),
    ProjectAppLink(
      name: 'Forestville RSL',
      url:
          'https://play.google.com/store/apps/details?id=net.redeemx.patron.frslc',
    ),
    ProjectAppLink(
      name: 'Club Sapphire Merimbula',
      url:
          'https://play.google.com/store/apps/details?id=net.redeemx.patron.clubsapphire',
    ),
  ];

  static final List<CaseStudyProject> _projects = [
    const CaseStudyProject(
      index: '01',
      title: 'Jupiter LMS',
      client: 'IDFC FIRST Bharat',
      period: '2025 – 2026',
      category: 'Enterprise FinTech · Field Operations',
      headlineMetric: '8,000+ Users · 0% Downtime',
      challenge:
          'Legacy native Android modules slowed cross-platform releases and lacked unified offline resilience across 600+ rural and urban branches.',
      architecture:
          'Migrated 30+ native modules to Flutter with strict MVVM separation, role-based workflows, SQLite offline caching, and FCM real-time lead sync.',
      outcome:
          '40% faster cross-platform deployment, 30% higher branch throughput, and 100% elimination of fraudulent branch registrations.',
      stakes:
          'Jupiter LMS powers daily loan and lead operations for Branch Managers, Assistant Branch Managers, GROs, and IROs across 600+ branches—any downtime directly halts field revenue.',
      constraints:
          'Intermittent field connectivity, strict enterprise APK signing and Workspace MDM distribution rules, and zero-disruption migration from legacy Android codebases.',
      decisions: [
        'Engineered an incremental migration strategy moving 30+ native Android modules into modular Flutter feature packages.',
        'Designed role-specific MVVM workflows backed by Retrofit REST clients and SQLite offline persistence.',
        'Built a custom Centre Location Validation module using geolocation coordinates and Google Maps verification.',
      ],
      impactBullets: [
        '8,000+ active enterprise users supported across 600+ branches with zero downtime.',
        '+40% cross-platform deployment velocity after Android-to-Flutter migration.',
        '+30% operational throughput across branch leadership and field officer roles.',
        '100% elimination of fraudulent branch registrations via geolocation validation.',
      ],
      stack: [
        'Flutter',
        'Dart',
        'MVVM',
        'SQLite',
        'Retrofit',
        'FCM',
        'Google Maps',
        'Workspace MDM',
      ],
      filterTags: [
        ProjectFilterCategory.flutter,
        ProjectFilterCategory.nativeAndroid,
        ProjectFilterCategory.fintech,
      ],
      architectureLayers: [
        ArchitectureLayerSpec(
          layerNumber: '01',
          layerName: 'Presentation & Role UI',
          moduleTitle: 'Role-Gated Flutter Feature Modules',
          responsibility:
              'Renders distinct operational dashboards for BM, ABM, GRO, and IRO workflows across 30+ migrated screens.',
          tradeoff:
              'Migrated feature-by-feature inside modular Flutter packages instead of a risky big-bang rewrite, keeping daily 8,000+ user rollouts uninterrupted.',
          technologies: ['Flutter', 'Dart', 'Custom Form Validators'],
        ),
        ArchitectureLayerSpec(
          layerNumber: '02',
          layerName: 'Domain & MVVM ViewModels',
          moduleTitle: 'Lead, Onboarding & Validation State',
          responsibility:
              'Coordinates MPIN/OTP auth checks, lead state transitions, and Centre Location boundary verification rules.',
          tradeoff:
              'Decoupled business rules from UI widgets via strict MVVM ViewModels so legacy Android logic ported deterministically.',
          technologies: ['MVVM', 'State Notifiers', 'UseCases'],
        ),
        ArchitectureLayerSpec(
          layerNumber: '03',
          layerName: 'Data & Offline Sync',
          moduleTitle: 'Offline-First SQLite + Retrofit Gateway',
          responsibility:
              'Persists queued lead captures locally during low-signal rural visits and reconciles with REST endpoints + FCM push alerts.',
          tradeoff:
              'SQLite write-ahead persistence prioritized field zero-data-loss over naive in-memory caching (+30% branch throughput).',
          technologies: ['SQLite', 'Retrofit', 'FCM'],
        ),
        ArchitectureLayerSpec(
          layerNumber: '04',
          layerName: 'Native & Enterprise Device',
          moduleTitle: 'Geo-Fencing & Workspace MDM Layer',
          responsibility:
              'Verifies exact GPS centre coordinates against Google Maps before registration and enforces managed enterprise APK distribution.',
          tradeoff:
              'Hardware-bound geolocation checks eliminated 100% of spoofed/fraudulent centre entries across 600+ branches.',
          technologies: ['Google Maps SDK', 'Android Kotlin Bridge', 'Workspace MDM'],
        ),
      ],
      screenshots: _jupiterScreenshots,
    ),
    const CaseStudyProject(
      index: '02',
      title: 'Hospitality Loyalty Suite',
      client: 'TouchTier Technology',
      period: '2023 – 2025',
      category: 'Hospitality · Live Play Store Apps',
      headlineMetric: '100% Crash-Free · 7 Play Links',
      challenge:
          'Distinct hospitality venues required rapid branded releases without duplicating native sensor, loyalty, and permission logic across codebases.',
      architecture:
          'Architected reusable Flutter plugins with Kotlin native bridges, Bluetooth Beacon triggers, and hardened Android 13 permission flows.',
      outcome:
          'Delivered production loyalty apps including Mounties Group, Pegasus Rewards, St. George Rewards, Club Sapphire, and more with 100% crash-free sessions and 35% lower duplication.',
      stakes:
          'Multi-venue hospitality clubs rely on instant mobile check-in, proximity welcome triggers, and real-time coupon redemptions during peak guest traffic.',
      constraints:
          'Fragmented Android hardware BLE stacks, strict Android 13 runtime permission compliance, and parallel multi-brand release schedules.',
      decisions: [
        'Built shared Flutter platform-channel plugins wrapping native Kotlin BLE beacon scanning and proximity callbacks.',
        'Standardized security and runtime permission flows across 4 legacy production apps for Android 13 compliance.',
        'Unified loyalty card rendering and coupon redemption modules into reusable internal packages.',
      ],
      impactBullets: [
        'Production hospitality & loyalty suite shipped to Google Play with 100% crash-free sessions.',
        '35% reduction in cross-module code duplication via reusable Kotlin/Flutter bridges.',
        'Automated guest welcome messaging and coupon redemptions triggered via Bluetooth Beacons.',
      ],
      stack: [
        'Flutter',
        'Kotlin',
        'Platform Channels',
        'Bluetooth Beacons',
        'Android 13 SDK',
      ],
      filterTags: [
        ProjectFilterCategory.flutter,
        ProjectFilterCategory.nativeAndroid,
      ],
      architectureLayers: [
        ArchitectureLayerSpec(
          layerNumber: '01',
          layerName: 'Presentation & White-Label UI',
          moduleTitle: 'Shared Venue Loyalty & Coupon Shell',
          responsibility:
              'Supports 6+ distinct hospitality brands with shared membership card, rewards, and redemption screens.',
          tradeoff:
              'Parameterized venue themes and feature flags rather than cloning app repos—cutting duplicated code by 35%.',
          technologies: ['Flutter', 'Dart', 'Shared UI Packages'],
        ),
        ArchitectureLayerSpec(
          layerNumber: '02',
          layerName: 'Domain & Venue Triggers',
          moduleTitle: 'Proximity & Permission State Coordinator',
          responsibility:
              'Debounces beacon entry/exit events and gates Android 13 runtime Bluetooth/Notification prompts cleanly.',
          tradeoff:
              'Unified permission state machines prevented crash loops on Android 13 OS upgrades (100% crash-free sessions).',
          technologies: ['Flutter Plugins', 'Permission State Machine'],
        ),
        ArchitectureLayerSpec(
          layerNumber: '03',
          layerName: 'Data & Platform Channels',
          moduleTitle: 'Typed MethodChannel / EventChannel Bridge',
          responsibility:
              'Streams real-time proximity UUID events and loyalty offer payloads between native Android and Dart.',
          tradeoff:
              'Custom internal Kotlin plugin replaced brittle third-party BLE packages for deterministic background recovery.',
          technologies: ['Platform Channels', 'EventChannel', 'REST APIs'],
        ),
        ArchitectureLayerSpec(
          layerNumber: '04',
          layerName: 'Native Hardware Layer',
          moduleTitle: 'Kotlin BLE Scanner & Android 13 Services',
          responsibility:
              'Interfaces directly with Android BluetoothLeScanner for battery-aware lobby welcome notifications.',
          tradeoff:
              'Tuned scan intervals and foreground service flags to pass Google Play policy reviews across 7 live Store apps.',
          technologies: ['Kotlin', 'Bluetooth Beacons', 'Android 13 SDK'],
        ),
      ],
      appLinks: _touchTierLinks,
    ),
    const CaseStudyProject(
      index: '03',
      title: 'Garage Guys',
      client: 'Smiligence',
      period: '2022 – 2023',
      category: 'Consumer Marketplace · Play Store',
      headlineMetric: '5-Month 0→1 Launch',
      challenge:
          'Service bookings and garage records were fragmented across phone calls and paper receipts for bilingual Tamil and English customers.',
      architecture:
          'Built end-to-end native Android architecture backed by Firebase Auth, Realtime Database, Cloud Storage, SMS alerts, and dynamic WhatsApp PDF records.',
      outcome:
          'Independently designed, developed, and launched on Google Play Store within 5 months with automated customer communication.',
      stakes:
          'First-time digital customers and local mechanics needed an intuitive bilingual booking experience that worked reliably without manual dispatch.',
      constraints:
          'Solo engineering ownership across UI, cloud backend integration, bilingual localization (Tamil/English), and Play Store release compliance.',
      decisions: [
        'Implemented real-time booking state sync with Firebase Realtime Database and secure sessions via Firebase Auth.',
        'Automated post-service trust with SMS triggers and dynamic PDF job cards delivered via WhatsApp API.',
        'Designed high-clarity bilingual Tamil/English workflows tailored for rapid booking.',
      ],
      impactBullets: [
        'Shipped from zero to Google Play Store production launch in 5 months.',
        'Eliminated manual status follow-ups via automated SMS + WhatsApp PDF records.',
      ],
      stack: [
        'Android',
        'Core Java',
        'Firebase Auth',
        'Realtime DB',
        'Cloud Storage',
        'WhatsApp API',
      ],
      filterTags: [
        ProjectFilterCategory.nativeAndroid,
      ],
      architectureLayers: [
        ArchitectureLayerSpec(
          layerNumber: '01',
          layerName: 'Presentation & Localization',
          moduleTitle: 'Bilingual Tamil / English Android UI',
          responsibility:
              'Guides vehicle owners and mechanics through service slot booking, inspection status, and digital receipts.',
          tradeoff:
              'Built native string resource switching so mechanics could toggle Tamil/English mid-flow with zero latency.',
          technologies: ['Android XML / Views', 'Core Java', 'i18n'],
        ),
        ArchitectureLayerSpec(
          layerNumber: '02',
          layerName: 'Domain & Workflow Logic',
          moduleTitle: 'Booking Lifecycle & Invoice Builder',
          responsibility:
              'Validates slot availability, job-card line items, and automated notification dispatch rules.',
          tradeoff:
              'Solo 0→1 scope kept clean package separation so one engineer shipped production Android release in 5 months.',
          technologies: ['Core Java', 'Android PDF Document API'],
        ),
        ArchitectureLayerSpec(
          layerNumber: '03',
          layerName: 'Data & Realtime Cloud',
          moduleTitle: 'Firebase Auth, RTDB & Storage Sync',
          responsibility:
              'Maintains live booking status updates, vehicle service photos, and generated PDF receipt storage.',
          tradeoff:
              'Selected Firebase Realtime Database over custom REST backend to cut server setup time and speed Play Store launch.',
          technologies: ['Firebase Auth', 'Realtime DB', 'Cloud Storage'],
        ),
        ArchitectureLayerSpec(
          layerNumber: '04',
          layerName: 'External Messaging',
          moduleTitle: 'SMS Alerts & WhatsApp PDF Delivery',
          responsibility:
              'Sends instant booking SMS confirmations and pushes completed service PDF job cards directly on WhatsApp.',
          tradeoff:
              'Delivering receipts straight into customers’ existing WhatsApp chat removed app-reopen friction.',
          technologies: ['WhatsApp API', 'Android SMS Intent / API'],
        ),
      ],
    ),
    CaseStudyProject(
      index: '04',
      title: 'Trackly Pro',
      client: 'Flagship Product',
      period: '2025',
      category: 'FinTech · Personal Wealth Tracker',
      headlineMetric: 'Multi-Ledger · Real-Time Sync',
      challenge:
          'Most mobile expense trackers break down once users manage multiple accounts, shared ledgers, and exportable financial audits.',
      architecture:
          'Engineered with Flutter, Riverpod Notifier state architecture, Firebase real-time synchronization, fl_chart visualizations, and automated PDF reporting.',
      outcome:
          'Delivers instantaneous multi-account reconciliation, interactive cashflow analytics, and one-tap audit-ready PDF statements.',
      stakes:
          'Financial clarity requires deterministic state management, zero stale ledger totals, and clean visual hierarchy.',
      constraints:
          'Supporting offline-tolerant multi-account updates while keeping chart aggregations and PDF exports fast on mid-range mobile devices.',
      decisions: [
        'Adopted Riverpod Notifier providers for predictable, testable ledger state transitions.',
        'Built interactive category and cashflow visualizations using fl_chart.',
        'Added automated PDF export pipelines for structured monthly wealth statements.',
      ],
      impactBullets: [
        'Real-time cloud synchronization across multi-account financial ledgers.',
        'Interactive analytics and automated PDF reporting in a unified cross-platform codebase.',
      ],
      stack: [
        'Flutter',
        'Dart',
        'Riverpod',
        'Firebase',
        'fl_chart',
        'PDF Generation',
      ],
      filterTags: [
        ProjectFilterCategory.flutter,
        ProjectFilterCategory.fintech,
      ],
      architectureLayers: [
        ArchitectureLayerSpec(
          layerNumber: '01',
          layerName: 'Presentation & Analytics',
          moduleTitle: 'Multi-Ledger Dashboard & fl_chart Views',
          responsibility:
              'Renders interactive cashflow charts, category breakdowns, and account transfer controls at 60fps.',
          tradeoff:
              'Scoped Riverpod `select` listeners isolate chart repaints from ledger transaction list updates.',
          technologies: ['Flutter', 'fl_chart', 'Responsive Tokens'],
        ),
        ArchitectureLayerSpec(
          layerNumber: '02',
          layerName: 'Domain & State Engine',
          moduleTitle: 'Riverpod Notifier Ledger Reconciliation',
          responsibility:
              'Computes deterministic net balances, split budgets, and conflict-safe transaction mutations.',
          tradeoff:
              'Chose Riverpod Notifier providers over mutable singletons for compile-safe provider dependencies and unit testability.',
          technologies: ['Riverpod', 'Immutable Entities', 'Dart'],
        ),
        ArchitectureLayerSpec(
          layerNumber: '03',
          layerName: 'Data & Cloud Sync',
          moduleTitle: 'Firebase Multi-Account Repository',
          responsibility:
              'Synchronizes ledger records across sessions in real time while buffering offline transactions seamlessly.',
          tradeoff:
              'Reactive stream listeners reconcile cloud updates immediately without blocking manual entry flows.',
          technologies: ['Firebase', 'Cloud Sync Streams'],
        ),
        ArchitectureLayerSpec(
          layerNumber: '04',
          layerName: 'Reporting Engine',
          moduleTitle: 'Automated Wealth Statement PDF Generator',
          responsibility:
              'Compiles filtered date-range transactions and category totals into formatted audit-ready PDF statements.',
          tradeoff:
              'On-device PDF generation works fully offline with instant share/save turnaround.',
          technologies: ['PDF Generation', 'File Export'],
        ),
      ],
      repoUrl: _profile.tracklyRepoUrl,
    ),
  ];

  static const List<TestimonialItem> _testimonials = [
    TestimonialItem(
      index: '01',
      quote:
          'Migrating 30+ legacy Android workflows into a single zero-downtime Flutter architecture transformed our branch release cadence without disrupting 8,000+ daily users.',
      authorRole: 'Enterprise Delivery Stakeholder',
      contextLabel: 'FinTech Field Operations · 600+ Branches',
      metricTag: '+40% Release Velocity',
    ),
    TestimonialItem(
      index: '02',
      quote:
          'The reusable Kotlin-to-Flutter plugin architecture and BLE beacon integrations let us ship six distinct hospitality apps on schedule with 100% crash-free stability.',
      authorRole: 'Product Engineering Lead',
      contextLabel: 'Hospitality & Loyalty Platform · 6 Apps',
      metricTag: '100% Crash-Free',
    ),
    TestimonialItem(
      index: '03',
      quote:
          'Taking a bilingual service marketplace from concept to Google Play Store in five months—complete with automated WhatsApp PDF records—gave our operations immediate leverage.',
      authorRole: 'Product Founder',
      contextLabel: 'Service Booking Platform · Play Store Launch',
      metricTag: '5-Month Launch',
    ),
  ];

  static const List<EngineeringPillar> _engineeringPillars = [
    EngineeringPillar(
      code: '01 / ARCHITECTURE',
      summary: 'MVVM, Clean Modular Packages & Riverpod State',
      tradeOffTitle: 'Incremental Modularization vs. Big-Bang Rewrites',
      tradeOffDetail:
          'Migrated 30+ legacy native Android screens at IDFC FIRST Bharat into strict MVVM & Clean modular Flutter packages one domain slice at a time—boosting deployment velocity by +40% with zero production downtime.',
      proofMetric: '+40% Deployment Velocity · 0% Downtime',
      tools: ['Flutter', 'Clean Architecture', 'MVVM', 'Riverpod', 'Dart'],
    ),
    EngineeringPillar(
      code: '02 / NATIVE DEPTH',
      summary: 'Kotlin & Core Java Bridges, Platform Channels, BLE',
      tradeOffTitle: 'Custom Kotlin Platform Channels vs. Brittle Plugins',
      tradeOffDetail:
          'Wrapped hardware-sensitive Bluetooth Beacon scanning, geolocation boundary checks, and Android 13 runtime permissions behind reusable Kotlin MethodChannel/EventChannel plugins—cutting duplication by 35% with 100% crash-free sessions.',
      proofMetric: '-35% Duplication · 100% Crash-Free',
      tools: ['Kotlin', 'Core Java', 'Platform Channels', 'BLE Beacons', 'Android 13'],
    ),
    EngineeringPillar(
      code: '03 / ENTERPRISE OPS',
      summary: 'Workspace MDM, APK Signing & Zero-Downtime Rollouts',
      tradeOffTitle: 'Offline-First SQLite + MDM Telemetry at Scale',
      tradeOffDetail:
          'Designed field workflows around SQLite offline persistence, Retrofit retries, Google Maps centre geo-fencing, and Workspace MDM distribution so 8,000+ rural and urban branch staff operate reliably even in low-connectivity zones.',
      proofMetric: '8,000+ Users · 600+ Branches',
      tools: ['SQLite', 'Retrofit', 'FCM', 'Google Maps', 'Workspace MDM'],
    ),
    EngineeringPillar(
      code: '04 / CREDENTIALS',
      summary: 'MCA (2024) · BCA (2021) · 3.5+ Years Production',
      tradeOffTitle: 'End-to-End 0→1 Product Ownership',
      tradeOffDetail:
          'Combined formal CS foundations (MCA 2024, BCA 2021) with 3.5+ years shipping consumer marketplaces (Garage Guys in 5 months), 7 live hospitality Play Store releases, and flagship FinTech wealth software.',
      proofMetric: '7 Live Play Apps · 3.5+ Years Exp',
      tools: ['Play Console', 'Firebase Suite', 'PDF Pipelines', 'WhatsApp API'],
    ),
  ];

  PortfolioOverview loadOverview() {
    return PortfolioOverview(
      profile: _profile,
      experienceTimeline: _experienceTimeline,
      projects: _projects,
      touchTierLinks: _touchTierLinks,
      jupiterScreenshots: _jupiterScreenshots,
      testimonials: _testimonials,
      engineeringPillars: _engineeringPillars,
    );
  }
}

<div align="center">

<img src="web/og-image.jpg" alt="Uthaya Kiri — Mobile Application Developer Portfolio" width="100%" />

<br />
<br />

# Uthaya Kiri — Engineering Portfolio (`Flutter Web Wasm`)

**Senior Flutter & Native Android Engineer · Clean Architecture · MVVM · Riverpod 3 · 60 FPS WebAssembly**

[![Live Site](https://img.shields.io/badge/Live%20Site-uthaya--kiri--portfolio.web.app-6D001A?style=for-the-badge&logo=firebase&logoColor=white)](https://uthaya-kiri-portfolio.web.app)
[![Flutter CI](https://github.com/uthaya2411/uthaya-kiri-portfolio/actions/workflows/ci.yml/badge.svg)](https://github.com/uthaya2411/uthaya-kiri-portfolio/actions/workflows/ci.yml)
[![Flutter Web Wasm](https://img.shields.io/badge/Flutter%20Web-Wasm%20%2F%20Skwasm-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://docs.flutter.dev/platform-integration/web/wasm)
[![Dart](https://img.shields.io/badge/Dart-%5E3.9.2-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Riverpod](https://img.shields.io/badge/Riverpod-%5E3.3.2-000000?style=for-the-badge)](https://riverpod.dev)

[**Explore Live Portfolio ↗**](https://uthaya-kiri-portfolio.web.app) ·
[**Case Studies (`#work`)**](https://uthaya-kiri-portfolio.web.app/#work) ·
[**Interactive Resume (`#resume`)**](https://uthaya-kiri-portfolio.web.app/#resume) ·
[**Contact (`#contact`)**](https://uthaya-kiri-portfolio.web.app/#contact)

</div>

---

## Direct Deep Links

Every section and case study supports shareable URL hash deep-linking on startup and history navigation:

| Target | URL Hash | Behavior |
| :--- | :--- | :--- |
| **Jupiter LMS** *(IDFC FIRST Bharat)* | [`/#jupiter`](https://uthaya-kiri-portfolio.web.app/#jupiter) | Scrolls to Work & opens the 5-part modal + 9-screen 3D gallery |
| **TouchTier Hospitality Apps** *(7 Live Apps)* | [`/#touchtier`](https://uthaya-kiri-portfolio.web.app/#touchtier) | Opens Clean Architecture layer explorer & Play Store links |
| **Garage Guys** *(Smiligence · Bilingual)* | [`/#garage-guys`](https://uthaya-kiri-portfolio.web.app/#garage-guys) | Opens 0→1 Play Store case study & interactive EN / தமிழ் card |
| **Trackly Pro** *(Multi-Ledger Engine)* | [`/#trackly`](https://uthaya-kiri-portfolio.web.app/#trackly) | Opens wealth engine brief with direct GitHub repository link |
| **Resume & Credentials** | [`/#resume`](https://uthaya-kiri-portfolio.web.app/#resume) | Opens interactive Resume preview dialog with PDF download |
| **Direct Inquiries** | [`/#contact`](https://uthaya-kiri-portfolio.web.app/#contact) | Jumps to WhatsApp & pre-filled `mailto:` inquiry composer |

---

## Visual Showcase & Production Assets

<p align="center">
  <img src="assets/images/jupiter/1.png" width="18%" alt="Jupiter LMS Onboarding" />
  <img src="assets/images/jupiter/4.png" width="18%" alt="Jupiter LMS Workflow" />
  <img src="assets/images/jupiter/5.png" width="18%" alt="Jupiter LMS Dashboard" />
  <img src="assets/images/jupiter/6.png" width="18%" alt="Jupiter LMS Field Validation" />
  <img src="assets/images/jupiter/9.jpeg" width="18%" alt="Jupiter LMS Production View" />
</p>

---

## Key Engineering Highlights

- **Multi-Threaded Flutter WebAssembly (`skwasm`):** Configured `Cross-Origin-Opener-Policy: same-origin` and `Cross-Origin-Embedder-Policy: credentialless` in [`firebase.json`](firebase.json) so Chromium/Edge/Firefox browsers run background Web Worker rasterization.
- **Zero-Rebuild 60 FPS Scroll Pipeline:** Isolated scroll progress, Hero portrait parallax, word-by-word Statement highlights, and Trust counters inside scoped `ValueListenableBuilder`s + `RepaintBoundary`s — avoiding root tree rebuilds while scrolling. Offscreen 3D levitation (`Floating3DLayer`) automatically pauses when the Hero leaves the viewport, and `FadeTransition` avoids `Opacity` `saveLayer()` passes.
- **`⌘K` / `Ctrl+K` Command Palette:** Instant Spotlight-style keyboard & pill launcher (`CommandPaletteDialog`) to jump between sections, open any case study, download the CV PDF, copy contact details, or launch WhatsApp.
- **Responsive Navigation Chrome (`StickyFloatingNav`):** Left-attached vertical progress rail on desktop (`> 1024px`) and flush `SafeArea`-aware docked bottom navigation bar on mobile & tablets (`<= 1024px`), with unmistakable `Icons.download_rounded` + `CV` actions.
- **Custom Vector Brand Icons (`BrandIcon`):** Crisp font-cache-independent `CustomPainter` icons for **LinkedIn**, **GitHub**, **WhatsApp**, **Gmail**, and **Phone**.
- **Interactive Project Stages & Lightbox:** Fanned 3D Jupiter LMS cards with pinch/pan swipeable full-screen Lightbox, TouchTier Play Store directory, interactive English / தமிழ் job-card toggle for Garage Guys, and custom cubic Bézier cashflow sparkline for Trackly Pro.

---

## Clean Architecture & MVVM Flow

```mermaid
flowchart LR
  UI["Presentation Widgets & Modals<br/>(Hero, Work, Trust, Testimonials, Contact, CommandPalette)"] --> VM["Riverpod Notifier ViewModels<br/>(Navigation, Actions, Inquiry, Filter, Palette, Modal)"]
  VM --> UC["Domain Use Cases<br/>(Overview, Filter, Resume PDF, WhatsApp, Mailto, External URL)"]
  UC --> REPO["PortfolioRepository Contract<br/>& Domain Entities"]
  REPO -. implements .-> IMPL["PortfolioRepositoryImpl<br/>& PortfolioLocalDataSource"]
  UI --> TOKENS["Core Design Tokens & Web Utils<br/>(PortfolioColors, PortfolioType, Wasm PDF & Hash Routing)"]
```

<details>
<summary><strong>Project Directory Structure</strong></summary>

```text
lib/
├── core/
│   ├── theme/portfolio_tokens.dart          # Black (#000) / Burgundy (#6D001A) / White system & breakpoints
│   └── utils/                               # Web Blob PDF downloader + URL hash fragment router
├── domain/
│   ├── entities/portfolio_entities.dart     # Pure Dart models (CaseStudyProject, ExperienceEntry, etc.)
│   ├── repositories/portfolio_repository.dart
│   └── usecases/portfolio_usecases.dart
├── data/
│   ├── datasources/portfolio_local_datasource.dart
│   ├── providers/data_providers.dart
│   └── repositories/portfolio_repository_impl.dart
└── presentation/
    ├── viewmodels/                          # Riverpod 3 Notifier ViewModels
    └── widgets/
        ├── common/                          # BrandIcon painters, Floating3DLayer, ScrollMotionFX, StickyFloatingNav
        ├── modals/                          # CaseStudyModal (+ Architecture Flow & Lightbox), CommandPalette, Resume/Inquiry
        └── sections/                        # Hero, Statement/Timeline, FeaturedProjects, Trust/Explorer, Testimonials, Contact
```

</details>

---

## Tech Stack

| Layer | Technologies |
| :--- | :--- |
| **Framework & Runtime** | Flutter Web (Dart `^3.9.2`, `--wasm` / Skwasm) |
| **State & DI** | `flutter_riverpod` `^3.3.2` (MVVM `Notifier` ViewModels + Clean Architecture) |
| **Typography** | Local variable fonts (`InterTight-Variable.ttf`, `Archivo-Variable.ttf`) |
| **Platform Integration** | `url_launcher` `^6.3.2`, `package:web` `^1.1.1`, `mailto:` & Blob download helpers |
| **Testing & Quality** | `flutter analyze` + 16 widget/unit regression tests (`1440×938`, `768×1024`, `390×844`, `375×667`) |
| **Hosting & CI** | Firebase Hosting (`COOP`/`COEP` + edge CDN cache rules) & GitHub Actions |

---

## Local Development & Deployment

```bash
# 1. Install dependencies
flutter pub get

# 2. Static analysis & full test suite (Desktop, Tablet, Mobile, Short-viewport)
flutter analyze
flutter test

# 3. Run locally with WebAssembly renderer
flutter run -d chrome --wasm

# 4. Build production Wasm bundle & deploy to Firebase Hosting
flutter build web --wasm
npx -y firebase-tools@latest deploy --only hosting
```

---

<div align="center">

Built by [**Uthaya Kiri**](https://linkedin.com/in/uthaya-kiri-219ab219b) · Bengaluru, India · [`uthayakiri24@gmail.com`](mailto:uthayakiri24@gmail.com)

</div>

# Uthaya Kiri — Mobile Application Developer Portfolio

Live at **[https://uthaya-kiri-portfolio.web.app](https://uthaya-kiri-portfolio.web.app)**

Interactive Flutter Web (Wasm) portfolio built with **Clean Architecture**, **MVVM**, **Riverpod 3 (`flutter_riverpod`)**, and GPU-composited 60fps animations.

## Architecture Overview

- `lib/core/` — Design system tokens (`PortfolioColors`, `PortfolioScale`, `PortfolioType`), conditional browser PDF downloader, `BrandIcon` vector marks, and URL hash deep-linking helpers (`#jupiter`, `#touchtier`, `#garage-guys`, `#trackly`, `#work`, `#about`, `#contact`, `#resume`).
- `lib/domain/` — Framework-free Dart entities (`CaseStudyProject`, `ExperienceEntry`, `EngineeringPillar`, `ArchitectureLayerSpec`), repository contracts, and single-responsibility use cases.
- `lib/data/` — Portfolio datasource, `url_launcher` / `mailto:` / web Blob repository implementations, and Riverpod dependency providers.
- `lib/presentation/viewmodels/` — Riverpod `Notifier` ViewModels (`PortfolioNavigationViewModel`, `PortfolioActionsViewModel`, `PointerMarkViewModel`, `ContactInquiryViewModel`, `CaseStudyModalViewModel`, `ProjectFilterViewModel`, `CommandPaletteViewModel`).
- `lib/presentation/widgets/` — Modular sections, responsive desktop left rail / mobile & tablet docked bottom bar (`StickyFloatingNav`), `⌘K` Command Palette, dual-palette mouse pointer/drag overlay (`PointerMarkOverlay`), interactive Clean Architecture Layer Flow inspector, and zoomable swipe Lightbox.

## Commands

```bash
flutter analyze
flutter test
flutter run -d chrome --wasm
flutter build web --wasm
npx -y firebase-tools@latest deploy --only hosting
```

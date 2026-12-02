import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Supported quick-command actions inside the Ctrl/Cmd+K Command Palette.
enum CommandActionKind {
  navHome,
  navWork,
  navAbout,
  navContact,
  projectJupiter,
  projectTouchTier,
  projectGarageGuys,
  projectTrackly,
  openResumeModal,
  downloadResume,
  copyEmail,
  copyPhone,
  openWhatsApp,
}

class PaletteCommandItem {
  const PaletteCommandItem({
    required this.kind,
    required this.category,
    required this.title,
    required this.subtitle,
    required this.keywords,
  });

  final CommandActionKind kind;
  final String category;
  final String title;
  final String subtitle;
  final String keywords;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return title.toLowerCase().contains(q) ||
        subtitle.toLowerCase().contains(q) ||
        category.toLowerCase().contains(q) ||
        keywords.toLowerCase().contains(q);
  }
}

class CommandPaletteUiState {
  const CommandPaletteUiState({
    this.query = '',
    this.selectedIndex = 0,
  });

  final String query;
  final int selectedIndex;

  CommandPaletteUiState copyWith({
    String? query,
    int? selectedIndex,
  }) {
    return CommandPaletteUiState(
      query: query ?? this.query,
      selectedIndex: selectedIndex ?? this.selectedIndex,
    );
  }
}

/// Manages filtering & keyboard index navigation in the Cmd/Ctrl+K palette.
class CommandPaletteViewModel extends Notifier<CommandPaletteUiState> {
  static const List<PaletteCommandItem> allCommands = [
    PaletteCommandItem(
      kind: CommandActionKind.projectJupiter,
      category: 'CASE STUDY',
      title: 'Jupiter LMS — IDFC FIRST Bharat',
      subtitle: '8,000+ enterprise users · 3D screenshot showcase & architecture',
      keywords: 'fintech idfc flutter android offline sqlite mdm',
    ),
    PaletteCommandItem(
      kind: CommandActionKind.projectTouchTier,
      category: 'CASE STUDY',
      title: 'Hospitality Loyalty Suite — TouchTier',
      subtitle: '7 live Play Store apps · Kotlin BLE beacons · 100% crash-free',
      keywords: 'touchtier play store kotlin ble hospitality',
    ),
    PaletteCommandItem(
      kind: CommandActionKind.projectGarageGuys,
      category: 'CASE STUDY',
      title: 'Garage Guys — Smiligence',
      subtitle: '5-month 0→1 Play Store app · Tamil/English · WhatsApp PDF',
      keywords: 'android java firebase tamil english whatsapp',
    ),
    PaletteCommandItem(
      kind: CommandActionKind.projectTrackly,
      category: 'CASE STUDY',
      title: 'Trackly Pro — Multi-Ledger Wealth Tracker',
      subtitle: 'Riverpod Notifier · Firebase sync · GitHub repository',
      keywords: 'riverpod flutter fintech wealth github chart pdf',
    ),
    PaletteCommandItem(
      kind: CommandActionKind.downloadResume,
      category: 'ACTION',
      title: 'Download Resume (PDF)',
      subtitle: 'Save Uthaya_Kiri_Resume.pdf directly',
      keywords: 'cv resume pdf download',
    ),
    PaletteCommandItem(
      kind: CommandActionKind.openResumeModal,
      category: 'ACTION',
      title: 'Preview Interactive Resume',
      subtitle: 'Open formatted credentials, timeline & key skills',
      keywords: 'cv preview modal resume mca bca',
    ),
    PaletteCommandItem(
      kind: CommandActionKind.copyEmail,
      category: 'CONTACT',
      title: 'Copy Email Address',
      subtitle: 'uthayakiri24@gmail.com',
      keywords: 'email copy mail contact',
    ),
    PaletteCommandItem(
      kind: CommandActionKind.copyPhone,
      category: 'CONTACT',
      title: 'Copy Phone Number',
      subtitle: '+91-9942467246',
      keywords: 'phone mobile call copy',
    ),
    PaletteCommandItem(
      kind: CommandActionKind.openWhatsApp,
      category: 'CONTACT',
      title: 'Chat on WhatsApp',
      subtitle: 'Start direct WhatsApp conversation with Uthaya',
      keywords: 'whatsapp message chat contact',
    ),
    PaletteCommandItem(
      kind: CommandActionKind.navHome,
      category: 'NAVIGATION',
      title: 'Jump to Hero / Home',
      subtitle: 'Return to top showcase & metrics (#home)',
      keywords: 'top home hero',
    ),
    PaletteCommandItem(
      kind: CommandActionKind.navWork,
      category: 'NAVIGATION',
      title: 'Jump to Case Studies',
      subtitle: 'Engineering work & filters (#work)',
      keywords: 'work projects portfolio cases',
    ),
    PaletteCommandItem(
      kind: CommandActionKind.navAbout,
      category: 'NAVIGATION',
      title: 'Jump to About & Trade-Off Explorer',
      subtitle: 'Engineering pillars, metrics & technical stack (#about)',
      keywords: 'about proof trust stack architecture',
    ),
    PaletteCommandItem(
      kind: CommandActionKind.navContact,
      category: 'NAVIGATION',
      title: 'Jump to Inquiries & Contact Form',
      subtitle: 'Send WhatsApp or Email project brief (#contact)',
      keywords: 'contact hire inquire email form',
    ),
  ];

  @override
  CommandPaletteUiState build() => const CommandPaletteUiState();

  void updateQuery(String q) {
    state = state.copyWith(query: q, selectedIndex: 0);
  }

  void moveSelection(int delta, int count) {
    if (count <= 0) return;
    final next = (state.selectedIndex + delta).clamp(0, count - 1);
    state = state.copyWith(selectedIndex: next);
  }

  void setSelectedIndex(int idx) {
    state = state.copyWith(selectedIndex: idx);
  }
}

final commandPaletteProvider =
    NotifierProvider.autoDispose<CommandPaletteViewModel, CommandPaletteUiState>(
  CommandPaletteViewModel.new,
);

final filteredPaletteCommandsProvider = Provider.autoDispose<List<PaletteCommandItem>>((ref) {
  final q = ref.watch(commandPaletteProvider.select((s) => s.query));
  return CommandPaletteViewModel.allCommands
      .where((cmd) => cmd.matches(q))
      .toList(growable: false);
});

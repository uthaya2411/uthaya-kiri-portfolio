import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'portfolio_content_viewmodel.dart';

/// State for the ContactSection inquiry builder.
class ContactInquiryState {
  const ContactInquiryState({
    this.selectedScopeIndex = 0,
    this.selectedTimelineIndex = 0,
    this.name = '',
    this.email = '',
    this.brief = '',
    this.submitted = false,
  });

  static const List<String> scopes = [
    'Senior / Lead Mobile Role',
    '0→1 Flutter App Build',
    'Android → Flutter Migration',
    'Architecture & Perf Audit',
  ];

  static const List<String> timelines = [
    'Immediate',
    '2–4 Weeks',
    'Flexible',
  ];

  final int selectedScopeIndex;
  final int selectedTimelineIndex;
  final String name;
  final String email;
  final String brief;
  final bool submitted;

  String get selectedScopeLabel => scopes[selectedScopeIndex];
  String get selectedTimelineLabel => timelines[selectedTimelineIndex];

  String composeWhatsAppMessage() {
    final buffer = StringBuffer()
      ..writeln('Hi Uthaya,')
      ..writeln('Scope: $selectedScopeLabel')
      ..writeln('Timeline: $selectedTimelineLabel');
    if (name.trim().isNotEmpty) buffer.writeln('From: ${name.trim()}');
    if (email.trim().isNotEmpty) buffer.writeln('Email: ${email.trim()}');
    if (brief.trim().isNotEmpty) buffer.writeln('Details: ${brief.trim()}');
    return buffer.toString().trim();
  }

  String composeEmailSubject() =>
      'Portfolio Inquiry: $selectedScopeLabel ($selectedTimelineLabel)';

  String composeEmailBody() => composeWhatsAppMessage();

  ContactInquiryState copyWith({
    int? selectedScopeIndex,
    int? selectedTimelineIndex,
    String? name,
    String? email,
    String? brief,
    bool? submitted,
  }) {
    return ContactInquiryState(
      selectedScopeIndex: selectedScopeIndex ?? this.selectedScopeIndex,
      selectedTimelineIndex:
          selectedTimelineIndex ?? this.selectedTimelineIndex,
      name: name ?? this.name,
      email: email ?? this.email,
      brief: brief ?? this.brief,
      submitted: submitted ?? this.submitted,
    );
  }
}

/// ViewModel managing the bottom contact inquiry workflow, WhatsApp, and mailto handoff.
class ContactInquiryViewModel extends Notifier<ContactInquiryState> {
  @override
  ContactInquiryState build() => const ContactInquiryState();

  void selectScope(int index) {
    state = state.copyWith(selectedScopeIndex: index);
  }

  void selectTimeline(int index) {
    state = state.copyWith(selectedTimelineIndex: index);
  }

  void updateName(String value) {
    state = state.copyWith(name: value);
  }

  void updateEmail(String value) {
    state = state.copyWith(email: value);
  }

  void updateBrief(String value) {
    state = state.copyWith(brief: value);
  }

  void submit() {
    state = state.copyWith(submitted: true);
    ref
        .read(portfolioActionsProvider.notifier)
        .emitToast('Inquiry ready · choose WhatsApp or Email');
  }

  void edit() {
    state = state.copyWith(submitted: false);
  }

  Future<bool> sendOnWhatsApp() {
    return ref
        .read(portfolioActionsProvider.notifier)
        .openWhatsAppChat(message: state.composeWhatsAppMessage());
  }

  Future<bool> sendViaEmail() {
    return ref.read(portfolioActionsProvider.notifier).openEmailInquiry(
          subject: state.composeEmailSubject(),
          body: state.composeEmailBody(),
        );
  }
}

final contactInquiryProvider =
    NotifierProvider<ContactInquiryViewModel, ContactInquiryState>(
  ContactInquiryViewModel.new,
);

/// State for the quick modal contact dialog.
class QuickInquiryState {
  const QuickInquiryState({
    this.email = '',
    this.notes = '',
    this.submitted = false,
  });

  final String email;
  final String notes;
  final bool submitted;

  String composeMessage(String title) {
    final buffer = StringBuffer()
      ..writeln('Hi Uthaya,')
      ..writeln('Topic: $title');
    if (email.trim().isNotEmpty) buffer.writeln('From: ${email.trim()}');
    if (notes.trim().isNotEmpty) buffer.writeln('Details: ${notes.trim()}');
    return buffer.toString().trim();
  }

  QuickInquiryState copyWith({
    String? email,
    String? notes,
    bool? submitted,
  }) {
    return QuickInquiryState(
      email: email ?? this.email,
      notes: notes ?? this.notes,
      submitted: submitted ?? this.submitted,
    );
  }
}

/// ViewModel managing quick-inquiry dialog state with WhatsApp & mailto handoff.
class QuickInquiryViewModel extends Notifier<QuickInquiryState> {
  @override
  QuickInquiryState build() => const QuickInquiryState();

  void updateEmail(String value) => state = state.copyWith(email: value);
  void updateNotes(String value) => state = state.copyWith(notes: value);

  void submit() {
    state = state.copyWith(submitted: true);
    ref.read(portfolioActionsProvider.notifier).emitToast('Inquiry note ready');
  }

  void reset() => state = const QuickInquiryState();

  Future<bool> sendViaEmail(String title) {
    return ref.read(portfolioActionsProvider.notifier).openEmailInquiry(
          subject: 'Portfolio Inquiry: $title',
          body: state.composeMessage(title),
        );
  }

  Future<bool> sendViaWhatsApp(String title) {
    return ref
        .read(portfolioActionsProvider.notifier)
        .openWhatsAppChat(message: state.composeMessage(title));
  }
}

final quickInquiryProvider =
    NotifierProvider.autoDispose<QuickInquiryViewModel, QuickInquiryState>(
  QuickInquiryViewModel.new,
);

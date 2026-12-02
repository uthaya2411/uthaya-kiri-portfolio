import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/providers/data_providers.dart';
import '../../domain/entities/portfolio_entities.dart';

final portfolioOverviewProvider = Provider<PortfolioOverview>((ref) {
  return ref.watch(getPortfolioOverviewUseCaseProvider).call();
});

final portfolioProfileProvider = Provider<PortfolioProfile>((ref) {
  return ref.watch(portfolioOverviewProvider).profile;
});

final experienceTimelineProvider = Provider<List<ExperienceEntry>>((ref) {
  return ref.watch(portfolioOverviewProvider).experienceTimeline;
});

final projectsProvider = Provider<List<CaseStudyProject>>((ref) {
  return ref.watch(portfolioOverviewProvider).projects;
});

final touchTierLinksProvider = Provider<List<ProjectAppLink>>((ref) {
  return ref.watch(portfolioOverviewProvider).touchTierLinks;
});

final jupiterScreenshotsProvider = Provider<List<ProjectScreenshot>>((ref) {
  return ref.watch(portfolioOverviewProvider).jupiterScreenshots;
});

final testimonialsProvider = Provider<List<TestimonialItem>>((ref) {
  return ref.watch(portfolioOverviewProvider).testimonials;
});

final engineeringPillarsProvider = Provider<List<EngineeringPillar>>((ref) {
  return ref.watch(portfolioOverviewProvider).engineeringPillars;
});

/// UI feedback state for external actions (PDF download, Clipboard copy, Email, WhatsApp).
class PortfolioActionState {
  const PortfolioActionState({
    this.isDownloadingResume = false,
    this.lastActionLabel,
    this.actionSequence = 0,
  });

  final bool isDownloadingResume;
  final String? lastActionLabel;
  final int actionSequence;

  PortfolioActionState copyWith({
    bool? isDownloadingResume,
    String? lastActionLabel,
    int? actionSequence,
  }) {
    return PortfolioActionState(
      isDownloadingResume: isDownloadingResume ?? this.isDownloadingResume,
      lastActionLabel: lastActionLabel ?? this.lastActionLabel,
      actionSequence: actionSequence ?? this.actionSequence,
    );
  }
}

/// ViewModel dispatching resume download, clipboard copy, email, WhatsApp, and URL commands.
class PortfolioActionsViewModel extends Notifier<PortfolioActionState> {
  @override
  PortfolioActionState build() => const PortfolioActionState();

  void emitToast(String message) {
    state = state.copyWith(
      lastActionLabel: message,
      actionSequence: state.actionSequence + 1,
    );
  }

  Future<bool> downloadResume() async {
    state = state.copyWith(isDownloadingResume: true);
    try {
      final ok = await ref.read(downloadResumeUseCaseProvider).call();
      state = state.copyWith(
        isDownloadingResume: false,
        lastActionLabel:
            ok ? 'Resume PDF downloaded' : 'Resume PDF ready (web download)',
        actionSequence: state.actionSequence + 1,
      );
      return ok;
    } catch (_) {
      state = state.copyWith(
        isDownloadingResume: false,
        lastActionLabel: 'Could not download resume',
        actionSequence: state.actionSequence + 1,
      );
      return false;
    }
  }

  void copyToClipboard(String value, {required String label}) {
    emitToast('$label copied: $value');
    Clipboard.setData(ClipboardData(text: value)).then<void>(
      (_) {},
      onError: (_) {},
    );
  }

  Future<bool> openWhatsAppChat({String? message}) async {
    emitToast('Opening WhatsApp chat');
    final launched = await ref.read(launchWhatsAppChatUseCaseProvider).call(
          customMessage: message,
        );
    return launched;
  }

  Future<bool> openEmailInquiry({
    required String subject,
    required String body,
  }) async {
    emitToast('Opening email draft');
    return ref.read(launchEmailInquiryUseCaseProvider).call(
          subject: subject,
          body: body,
        );
  }

  Future<bool> openExternalUrl(String url) {
    return ref.read(openExternalUrlUseCaseProvider).call(url);
  }
}

final portfolioActionsProvider =
    NotifierProvider<PortfolioActionsViewModel, PortfolioActionState>(
  PortfolioActionsViewModel.new,
);

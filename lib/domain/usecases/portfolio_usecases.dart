import '../entities/portfolio_entities.dart';
import '../repositories/portfolio_repository.dart';

/// Retrieves the full portfolio overview dataset.
class GetPortfolioOverviewUseCase {
  const GetPortfolioOverviewUseCase(this._repository);

  final PortfolioRepository _repository;

  PortfolioOverview call() => _repository.getPortfolioOverview();
}

/// Filters engineering case studies by domain category.
class FilterProjectsUseCase {
  const FilterProjectsUseCase();

  List<CaseStudyProject> call(
    List<CaseStudyProject> projects,
    ProjectFilterCategory filter,
  ) {
    if (filter == ProjectFilterCategory.all) return projects;
    return projects
        .where((project) => project.filterTags.contains(filter))
        .toList(growable: false);
  }
}

/// Downloads Uthaya Kiri's PDF resume using the platform adapter.
class DownloadResumeUseCase {
  const DownloadResumeUseCase(this._actions, this._portfolioRepository);

  final ExternalActionsRepository _actions;
  final PortfolioRepository _portfolioRepository;

  Future<bool> call() {
    final profile = _portfolioRepository.getPortfolioOverview().profile;
    return _actions.downloadResumePdf(
      assetPath: profile.resumeAssetPath,
      downloadFileName: profile.resumeDownloadFileName,
    );
  }
}

/// Opens a pre-populated WhatsApp chat directly to Uthaya Kiri.
class LaunchWhatsAppChatUseCase {
  const LaunchWhatsAppChatUseCase(this._actions, this._portfolioRepository);

  final ExternalActionsRepository _actions;
  final PortfolioRepository _portfolioRepository;

  static const String defaultGreeting =
      'Hi Uthaya, I saw your Flutter & Android portfolio and would like to connect.';

  Future<bool> call({String? customMessage}) {
    final profile = _portfolioRepository.getPortfolioOverview().profile;
    final body =
        (customMessage == null || customMessage.trim().isEmpty)
            ? defaultGreeting
            : customMessage.trim();
    return _actions.openWhatsAppChat(
      whatsAppDigits: profile.whatsAppDigits,
      message: body,
    );
  }
}

/// Opens a pre-populated mailto email draft directly to Uthaya Kiri.
class LaunchEmailInquiryUseCase {
  const LaunchEmailInquiryUseCase(this._actions, this._portfolioRepository);

  final ExternalActionsRepository _actions;
  final PortfolioRepository _portfolioRepository;

  Future<bool> call({
    required String subject,
    required String body,
  }) {
    final profile = _portfolioRepository.getPortfolioOverview().profile;
    return _actions.openEmailInquiry(
      toEmail: profile.email,
      subject: subject,
      body: body,
    );
  }
}

/// Launches external links safely (LinkedIn, GitHub, Play Store releases).
class OpenExternalUrlUseCase {
  const OpenExternalUrlUseCase(this._actions);

  final ExternalActionsRepository _actions;

  Future<bool> call(String url) => _actions.openExternalUrl(url);
}

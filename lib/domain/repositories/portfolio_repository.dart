import '../entities/portfolio_entities.dart';

/// Contract for sourcing structured portfolio domain data.
abstract interface class PortfolioRepository {
  PortfolioOverview getPortfolioOverview();
}

/// Contract for platform/external side effects (URLs, email, WhatsApp, PDF export).
abstract interface class ExternalActionsRepository {
  Future<bool> openExternalUrl(String url);
  Future<bool> openEmailInquiry({
    required String toEmail,
    required String subject,
    required String body,
  });
  Future<bool> openWhatsAppChat({
    required String whatsAppDigits,
    required String message,
  });
  Future<bool> downloadResumePdf({
    required String assetPath,
    required String downloadFileName,
  });
}

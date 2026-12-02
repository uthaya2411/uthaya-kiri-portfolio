import 'package:url_launcher/url_launcher.dart';
import '../../core/utils/resume_downloader.dart';
import '../../domain/entities/portfolio_entities.dart';
import '../../domain/repositories/portfolio_repository.dart';
import '../datasources/portfolio_local_datasource.dart';

/// Concrete implementation of [PortfolioRepository] backed by local portfolio records.
class PortfolioRepositoryImpl implements PortfolioRepository {
  const PortfolioRepositoryImpl(this._localDataSource);

  final PortfolioLocalDataSource _localDataSource;

  @override
  PortfolioOverview getPortfolioOverview() => _localDataSource.loadOverview();
}

/// Platform-backed implementation of [ExternalActionsRepository].
class ExternalActionsRepositoryImpl implements ExternalActionsRepository {
  const ExternalActionsRepositoryImpl();

  @override
  Future<bool> openExternalUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> openEmailInquiry({
    required String toEmail,
    required String subject,
    required String body,
  }) async {
    final encodedSubject = Uri.encodeComponent(subject);
    final encodedBody = Uri.encodeComponent(body);
    return openExternalUrl(
      'mailto:$toEmail?subject=$encodedSubject&body=$encodedBody',
    );
  }

  @override
  Future<bool> openWhatsAppChat({
    required String whatsAppDigits,
    required String message,
  }) {
    final encoded = Uri.encodeComponent(message);
    return openExternalUrl('https://wa.me/$whatsAppDigits?text=$encoded');
  }

  @override
  Future<bool> downloadResumePdf({
    required String assetPath,
    required String downloadFileName,
  }) {
    return downloadResumePdfAsset(
      assetPath: assetPath,
      downloadFileName: downloadFileName,
    );
  }
}

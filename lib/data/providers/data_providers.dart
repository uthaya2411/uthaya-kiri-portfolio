import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/portfolio_repository.dart';
import '../../domain/usecases/portfolio_usecases.dart';
import '../datasources/portfolio_local_datasource.dart';
import '../repositories/portfolio_repository_impl.dart';

final portfolioLocalDataSourceProvider = Provider<PortfolioLocalDataSource>(
  (ref) => const PortfolioLocalDataSource(),
);

final portfolioRepositoryProvider = Provider<PortfolioRepository>(
  (ref) => PortfolioRepositoryImpl(ref.watch(portfolioLocalDataSourceProvider)),
);

final externalActionsRepositoryProvider = Provider<ExternalActionsRepository>(
  (ref) => const ExternalActionsRepositoryImpl(),
);

final getPortfolioOverviewUseCaseProvider = Provider<GetPortfolioOverviewUseCase>(
  (ref) => GetPortfolioOverviewUseCase(ref.watch(portfolioRepositoryProvider)),
);

final filterProjectsUseCaseProvider = Provider<FilterProjectsUseCase>(
  (ref) => const FilterProjectsUseCase(),
);

final downloadResumeUseCaseProvider = Provider<DownloadResumeUseCase>(
  (ref) => DownloadResumeUseCase(
    ref.watch(externalActionsRepositoryProvider),
    ref.watch(portfolioRepositoryProvider),
  ),
);

final launchWhatsAppChatUseCaseProvider = Provider<LaunchWhatsAppChatUseCase>(
  (ref) => LaunchWhatsAppChatUseCase(
    ref.watch(externalActionsRepositoryProvider),
    ref.watch(portfolioRepositoryProvider),
  ),
);

final launchEmailInquiryUseCaseProvider = Provider<LaunchEmailInquiryUseCase>(
  (ref) => LaunchEmailInquiryUseCase(
    ref.watch(externalActionsRepositoryProvider),
    ref.watch(portfolioRepositoryProvider),
  ),
);

final openExternalUrlUseCaseProvider = Provider<OpenExternalUrlUseCase>(
  (ref) => OpenExternalUrlUseCase(ref.watch(externalActionsRepositoryProvider)),
);

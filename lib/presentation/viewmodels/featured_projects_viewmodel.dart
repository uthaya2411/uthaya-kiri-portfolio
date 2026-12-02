import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/providers/data_providers.dart';
import '../../domain/entities/portfolio_entities.dart';
import 'portfolio_content_viewmodel.dart';

/// Holds the active category filter for the Engineering Case Studies grid.
class ProjectFilterViewModel extends Notifier<ProjectFilterCategory> {
  @override
  ProjectFilterCategory build() => ProjectFilterCategory.all;

  void selectFilter(ProjectFilterCategory category) {
    if (state == category) return;
    state = category;
  }
}

final selectedProjectFilterProvider =
    NotifierProvider<ProjectFilterViewModel, ProjectFilterCategory>(
  ProjectFilterViewModel.new,
);

/// Projects filtered reactively via [FilterProjectsUseCase].
final filteredProjectsProvider = Provider<List<CaseStudyProject>>((ref) {
  final projects = ref.watch(projectsProvider);
  final activeFilter = ref.watch(selectedProjectFilterProvider);
  return ref.watch(filterProjectsUseCaseProvider).call(projects, activeFilter);
});

/// Count per category for filter badge labels.
final projectFilterCountProvider =
    Provider.family<int, ProjectFilterCategory>((ref, category) {
  final projects = ref.watch(projectsProvider);
  return ref.watch(filterProjectsUseCaseProvider).call(projects, category).length;
});

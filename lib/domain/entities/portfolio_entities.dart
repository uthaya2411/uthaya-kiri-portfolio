/// Filter categories for engineering case studies.
enum ProjectFilterCategory {
  all('All'),
  flutter('Flutter'),
  nativeAndroid('Android / Kotlin'),
  fintech('FinTech');

  const ProjectFilterCategory(this.label);

  final String label;
}

/// Interactive architecture layer breakdown for case study system diagrams.
class ArchitectureLayerSpec {
  const ArchitectureLayerSpec({
    required this.layerNumber,
    required this.layerName,
    required this.moduleTitle,
    required this.responsibility,
    required this.tradeoff,
    required this.technologies,
  });

  final String layerNumber;
  final String layerName;
  final String moduleTitle;
  final String responsibility;
  final String tradeoff;
  final List<String> technologies;
}

/// Pure Dart domain entities for Uthaya Kiri's portfolio application.
class PortfolioProfile {
  const PortfolioProfile({
    required this.name,
    required this.headline,
    required this.location,
    required this.email,
    required this.phoneDisplay,
    required this.whatsAppDigits,
    required this.linkedInUrl,
    required this.gitHubUrl,
    required this.tracklyRepoUrl,
    required this.resumeAssetPath,
    required this.resumeDownloadFileName,
    required this.educationSummary,
  });

  final String name;
  final String headline;
  final String location;
  final String email;
  final String phoneDisplay;
  final String whatsAppDigits;
  final String linkedInUrl;
  final String gitHubUrl;
  final String tracklyRepoUrl;
  final String resumeAssetPath;
  final String resumeDownloadFileName;
  final String educationSummary;
}

class ProjectScreenshot {
  const ProjectScreenshot({
    required this.assetPath,
    required this.title,
    required this.description,
  });

  final String assetPath;
  final String title;
  final String description;
}

class ProjectAppLink {
  const ProjectAppLink({
    required this.name,
    required this.url,
  });

  final String name;
  final String url;
}

class ExperienceEntry {
  const ExperienceEntry({
    required this.index,
    required this.period,
    required this.role,
    required this.company,
    required this.location,
    required this.summary,
    required this.metrics,
  });

  final String index;
  final String period;
  final String role;
  final String company;
  final String location;
  final String summary;
  final List<String> metrics;
}

class CaseStudyProject {
  const CaseStudyProject({
    required this.index,
    required this.title,
    required this.client,
    required this.period,
    required this.category,
    required this.headlineMetric,
    required this.challenge,
    required this.architecture,
    required this.outcome,
    required this.stakes,
    required this.constraints,
    required this.decisions,
    required this.impactBullets,
    required this.stack,
    this.filterTags = const [],
    this.architectureLayers = const [],
    this.screenshots = const [],
    this.appLinks = const [],
    this.repoUrl,
  });

  final String index;
  final String title;
  final String client;
  final String period;
  final String category;
  final String headlineMetric;
  final String challenge;
  final String architecture;
  final String outcome;
  final String stakes;
  final String constraints;
  final List<String> decisions;
  final List<String> impactBullets;
  final List<String> stack;
  final List<ProjectFilterCategory> filterTags;
  final List<ArchitectureLayerSpec> architectureLayers;
  final List<ProjectScreenshot> screenshots;
  final List<ProjectAppLink> appLinks;
  final String? repoUrl;
}

class TestimonialItem {
  const TestimonialItem({
    required this.index,
    required this.quote,
    required this.authorRole,
    required this.contextLabel,
    required this.metricTag,
  });

  final String index;
  final String quote;
  final String authorRole;
  final String contextLabel;
  final String metricTag;
}

class EngineeringPillar {
  const EngineeringPillar({
    required this.code,
    required this.summary,
    required this.tradeOffTitle,
    required this.tradeOffDetail,
    required this.proofMetric,
    required this.tools,
  });

  final String code;
  final String summary;
  final String tradeOffTitle;
  final String tradeOffDetail;
  final String proofMetric;
  final List<String> tools;
}

class PortfolioOverview {
  const PortfolioOverview({
    required this.profile,
    required this.experienceTimeline,
    required this.projects,
    required this.touchTierLinks,
    required this.jupiterScreenshots,
    required this.testimonials,
    required this.engineeringPillars,
  });

  final PortfolioProfile profile;
  final List<ExperienceEntry> experienceTimeline;
  final List<CaseStudyProject> projects;
  final List<ProjectAppLink> touchTierLinks;
  final List<ProjectScreenshot> jupiterScreenshots;
  final List<TestimonialItem> testimonials;
  final List<EngineeringPillar> engineeringPillars;
}

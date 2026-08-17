// lib/models/project_model.dart
// Data model representing a single portfolio project

/// Represents a project card in the Projects section
class ProjectModel {
  final String title;
  final String description;
  final String imagePath;
  final List<String> technologies;
  final List<String> features;
  final String? githubUrl;
  final String? liveDemoUrl;

  const ProjectModel({
    required this.title,
    required this.description,
    required this.imagePath,
    required this.technologies,
    required this.features,
    this.githubUrl,
    this.liveDemoUrl,
  });
}

class ProjectData {
  final String id;
  final String title;
  final String category;
  final String description;
  final bool is_public;
  final bool is_group;
  final List teammates;
  final String etc;
  final List roles_needed;
  final String timestamp;
  final List images;

  ProjectData(
      {required this.id,
      required this.title,
      required this.category,
      required this.description,
      required this.is_public,
      required this.is_group,
      required this.teammates,
      required this.etc,
      required this.roles_needed,
      required this.timestamp,
      required this.images});

  static List<ProjectData> parseAll(List projects) {
    return projects.map((project) => ProjectData.parse(project)).toList();
  }

  factory ProjectData.parse(projectData) {
    return ProjectData(
        id: projectData["id"],
        title: projectData["title"],
        category: projectData["category"],
        description: projectData["description"],
        is_public: projectData["is_public"],
        is_group: projectData["is_group"],
        teammates: projectData["teammates"],
        etc: projectData["etc"],
        roles_needed: projectData["roles_needed"],
        timestamp: projectData["timestamp"],
        images: projectData["images"]);
  }
}

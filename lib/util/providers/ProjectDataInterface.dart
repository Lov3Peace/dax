class ProjectData {
  final String id;
  final String creator;
  final String title;
  final String category;
  final String description;
  final bool isPublic;
  final bool isGroup;
  final List teammates;
  final String etc;
  final List rolesNeeded;
  final String timestamp;
  final List images;

  ProjectData(
      {required this.id,
      required this.creator,
      required this.title,
      required this.category,
      required this.description,
      required this.isPublic,
      required this.isGroup,
      required this.teammates,
      required this.etc,
      required this.rolesNeeded,
      required this.timestamp,
      required this.images});

  static List<ProjectData> parseAll(List projects) {
    return projects.map((project) => ProjectData.parse(project)).toList();
  }

  factory ProjectData.parse(projectData) {
    return ProjectData(
        id: projectData["id"],
        creator: projectData["username"],
        title: projectData["title"],
        category: projectData["category"],
        description: projectData["description"],
        isPublic: projectData["is_public"],
        isGroup: projectData["is_group"],
        teammates: projectData["teammates"],
        etc: projectData["etc"],
        rolesNeeded: projectData["roles_needed"],
        timestamp: projectData["timestamp"],
        images: projectData["images"]);
  }
}

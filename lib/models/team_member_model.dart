class TeamMemberModel {
  final String id;
  final String name;
  final String role;
  final String email;
  final String phone;
  final List<String> skills;
  final String avatarUrl;
  final int activeTasks;
  final int completedTasks;

  TeamMemberModel({
    required this.id,
    required this.name,
    required this.role,
    required this.email,
    required this.phone,
    required this.skills,
    required this.avatarUrl,
    required this.activeTasks,
    required this.completedTasks,
  });

  TeamMemberModel copyWith({
    String? id,
    String? name,
    String? role,
    String? email,
    String? phone,
    List<String>? skills,
    String? avatarUrl,
    int? activeTasks,
    int? completedTasks,
  }) {
    return TeamMemberModel(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      skills: skills ?? this.skills,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      activeTasks: activeTasks ?? this.activeTasks,
      completedTasks: completedTasks ?? this.completedTasks,
    );
  }
}
class UserProfile {
  final String name;
  final String title;
  final String experienceLevel;
  final String? imagePath;

  UserProfile({
    required this.name,
    required this.title,
    required this.experienceLevel,
    this.imagePath,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'title': title,
      'experienceLevel': experienceLevel,
      'imagePath': imagePath,
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] ?? 'Fossil Hunter',
      title: json['title'] ?? 'Beginner Fossil Hunter',
      experienceLevel: json['experienceLevel'] ?? 'Beginner',
      imagePath: json['imagePath'],
    );
  }

  static UserProfile get defaultProfile => UserProfile(
        name: 'Fossil Hunter',
        title: 'Beginner Fossil Hunter',
        experienceLevel: 'Beginner',
      );
}

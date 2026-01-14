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
      name: json['name'] ?? 'Olivia Smith',
      title: json['title'] ?? 'Amateur Fossil Hunter',
      experienceLevel: json['experienceLevel'] ?? 'Amateur',
      imagePath: json['imagePath'],
    );
  }

  static UserProfile get defaultProfile => UserProfile(
        name: 'Olivia Smith',
        title: 'Amateur Fossil Hunter',
        experienceLevel: 'Amateur',
      );
}

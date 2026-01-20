class QuizCategory {
  final String id;
  final String name;
  final String icon;
  final String description;
  final int totalQuestions;
  final int completedQuestions;

  QuizCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.description,
    required this.totalQuestions,
    this.completedQuestions = 0,
  });
}

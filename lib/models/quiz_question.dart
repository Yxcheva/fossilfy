class QuizQuestion {
  final String id;
  final String categoryId;
  final String questionText;
  final List<String> options;
  final int correctAnswerIndex;
  final String explanation;
  final String? imageUrl;

  QuizQuestion({
    required this.id,
    required this.categoryId,
    required this.questionText,
    required this.options,
    required this.correctAnswerIndex,
    required this.explanation,
    this.imageUrl,
  });
}

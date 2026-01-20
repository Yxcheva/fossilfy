import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/quiz_category.dart';
import '../models/quiz_question.dart';

class QuizService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<QuizCategory>> getCategories() {
    return _firestore
        .collection('quiz_categories')
        .orderBy('order')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return QuizCategory(
          id: doc.id,
          name: data['name'] ?? '',
          icon: data['icon'] ?? '',
          description: data['description'] ?? '',
          totalQuestions: data['totalQuestions'] ?? 0,
          completedQuestions: data['completedQuestions'] ?? 0,
        );
      }).toList();
    });
  }

  Stream<List<QuizQuestion>> getQuestionsByCategory(String categoryId) {
    return _firestore
        .collection('quiz_questions')
        .where('categoryId', isEqualTo: categoryId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return QuizQuestion(
          id: doc.id,
          categoryId: data['categoryId'] ?? '',
          questionText: data['questionText'] ?? '',
          options: List<String>.from(data['options'] ?? []),
          correctAnswerIndex: data['correctAnswerIndex'] ?? 0,
          explanation: data['explanation'] ?? '',
          imageUrl: data['imageUrl'],
        );
      }).toList();
    });
  }

  Future<List<String>> getFunFacts() async {
    try {
      final doc = await _firestore.collection('quiz_settings').doc('fun_facts').get();
      if (doc.exists) {
        return List<String>.from(doc.data()?['facts'] ?? []);
      }
      return ['Loading fun facts...'];
    } catch (e) {
      return ['Did you know? Fossils teach us about ancient life!'];
    }
  }
}

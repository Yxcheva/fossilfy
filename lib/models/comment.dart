import 'package:cloud_firestore/cloud_firestore.dart';

class Comment {
  final String id;
  final String userId;
  final String userName;
  final String? userPhotoUrl;
  final bool isExpert;
  final String text;
  final DateTime timestamp;
  final String fossilId;

  Comment({
    required this.id,
    required this.userId,
    required this.userName,
    this.userPhotoUrl,
    required this.isExpert,
    required this.text,
    required this.timestamp,
    required this.fossilId,
  });

  // Create Comment from Firestore document
  factory Comment.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Comment(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? 'Unknown User',
      userPhotoUrl: data['userPhotoUrl'],
      isExpert: data['isExpert'] ?? false,
      text: data['text'] ?? '',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      fossilId: data['fossilId'] ?? '',
    );
  }

  // Convert Comment to Firestore format
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'userName': userName,
      'userPhotoUrl': userPhotoUrl,
      'isExpert': isExpert,
      'text': text,
      'timestamp': Timestamp.fromDate(timestamp),
      'fossilId': fossilId,
    };
  }
}

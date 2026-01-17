import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/comment.dart';

class CommentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Add a new comment to a fossil
  Future<void> addComment(String fossilId, String text) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw Exception('User must be logged in to comment');
      }

      // Fetch user profile data for display
      final userProfileDoc = await _firestore
          .collection('user_profiles')
          .doc(currentUser.uid)
          .get();

      // Fetch user data to check if expert
      final userDoc = await _firestore
          .collection('users')
          .doc(currentUser.uid)
          .get();

      String userName = 'Unknown User';
      String? userPhotoUrl;
      bool isExpert = false;

      if (userProfileDoc.exists) {
        final profileData = userProfileDoc.data();
        userName = profileData?['name'] ?? userName;
        userPhotoUrl = profileData?['photoUrl'];
      }

      if (userDoc.exists) {
        final userData = userDoc.data();
        isExpert = userData?['isExpert'] ?? false;
      }

      // Add comment to the fossils/{fossilId}/comments subcollection
      await _firestore
          .collection('fossils')
          .doc(fossilId)
          .collection('comments')
          .add({
        'userId': currentUser.uid,
        'userName': userName,
        'userPhotoUrl': userPhotoUrl,
        'isExpert': isExpert,
        'text': text,
        'timestamp': FieldValue.serverTimestamp(),
        'fossilId': fossilId,
      });
    } catch (e) {
      print('Error adding comment: $e');
      rethrow;
    }
  }

  // Get all comments for a fossil (real-time stream)
  Stream<List<Comment>> getComments(String fossilId) {
    return _firestore
        .collection('fossils')
        .doc(fossilId)
        .collection('comments')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Comment.fromFirestore(doc)).toList();
    });
  }

  // Delete a comment
  Future<void> deleteComment(String fossilId, String commentId) async {
    try {
      await _firestore
          .collection('fossils')
          .doc(fossilId)
          .collection('comments')
          .doc(commentId)
          .delete();
    } catch (e) {
      print('Error deleting comment: $e');
      rethrow;
    }
  }

  // Get comment count for a fossil
  Future<int> getCommentCount(String fossilId) async {
    try {
      final snapshot = await _firestore
          .collection('fossils')
          .doc(fossilId)
          .collection('comments')
          .get();
      return snapshot.docs.length;
    } catch (e) {
      print('Error getting comment count: $e');
      return 0;
    }
  }
}

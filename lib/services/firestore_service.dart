import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/fossil_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String> submitFossil(FossilModel fossil) async {
    try {
      DocumentReference doc = await _firestore.collection('fossils').add(fossil.toFirestore());
      return doc.id;
    } catch (e) {
      throw 'Failed to submit fossil';
    }
  }

  Stream<List<FossilModel>> getUserFossils(String userId) {
    return _firestore
        .collection('fossils')
        .where('submittedBy', isEqualTo: userId)
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) => FossilModel.fromFirestore(doc)).toList();
        });
  }

  Stream<List<FossilModel>> getUserPendingFossils(String userId) {
    return _firestore
        .collection('fossils')
        .where('submittedBy', isEqualTo: userId)
        .where('status', isEqualTo: 'pending')
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) => FossilModel.fromFirestore(doc)).toList();
        });
  }

  Stream<List<FossilModel>> getUserApprovedFossils(String userId) {
    return _firestore
        .collection('fossils')
        .where('submittedBy', isEqualTo: userId)
        .where('status', isEqualTo: 'approved')
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) => FossilModel.fromFirestore(doc)).toList();
        });
  }

  Stream<List<FossilModel>> getAllApprovedFossils() {
    return _firestore
        .collection('fossils')
        .where('status', isEqualTo: 'approved')
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) => FossilModel.fromFirestore(doc)).toList();
        });
  }

  Stream<List<FossilModel>> searchFossils(String query) {
    String queryLower = query.toLowerCase();
    
    return _firestore
        .collection('fossils')
        .where('status', isEqualTo: 'approved')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => FossilModel.fromFirestore(doc))
              .where((fossil) {
                String name = fossil.name.toLowerCase();
                String? scientificName = fossil.scientificName?.toLowerCase();
                String? correctedName = fossil.correctedName?.toLowerCase();
                
                return name.contains(queryLower) ||
                    (scientificName?.contains(queryLower) ?? false) ||
                    (correctedName?.contains(queryLower) ?? false);
              })
              .toList();
        });
  }

  Stream<List<FossilModel>> getUnreviewedFossils() {
    return _firestore
        .collection('fossils')
        .where('status', isEqualTo: 'pending')
        .orderBy('submittedAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => FossilModel.fromFirestore(doc))
            .toList());
  }

  Stream<List<FossilModel>> getExpertReviewedFossils(String expertId) {
    return _firestore
        .collection('fossils')
        .where('expertId', isEqualTo: expertId)
        .where('status', isEqualTo: 'approved')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) => FossilModel.fromFirestore(doc)).toList();
        });
  }

  Future<void> updateExpertReview({
    required String fossilId,
    String? correctedName,
    String? expertComments,
  }) async {
    try {
      Map<String, dynamic> updates = {};
      
      if (correctedName != null && correctedName.trim().isNotEmpty) {
        updates['correctedName'] = correctedName.trim();
      }
      if (expertComments != null && expertComments.trim().isNotEmpty) {
        updates['expertComments'] = expertComments.trim();
      }

      if (updates.isNotEmpty) {
        await _firestore.collection('fossils').doc(fossilId).update(updates);
      }
    } catch (e) {
      throw 'Failed to update review';
    }
  }

  Future<void> markAsReviewed({
    required String fossilId,
    required String expertId,
    String? correctedName,
    String? expertComments,
  }) async {
    try {
      Map<String, dynamic> updates = {
        'status': 'approved',
        'expertId': expertId,
        'reviewedAt': FieldValue.serverTimestamp(),
      };

      if (correctedName != null && correctedName.trim().isNotEmpty) {
        updates['correctedName'] = correctedName.trim();
      }
      if (expertComments != null && expertComments.trim().isNotEmpty) {
        updates['expertComments'] = expertComments.trim();
      }

      await _firestore.collection('fossils').doc(fossilId).update(updates);
    } catch (e) {
      throw 'Failed to approve fossil';
    }
  }
}

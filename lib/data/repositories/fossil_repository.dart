import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/fossil_model.dart';

class FossilRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  final Map<String, List<FossilModel>> _cache = {};
  DateTime? _lastCacheUpdate;
  static const _cacheDuration = Duration(minutes: 5);

  bool _isCacheValid() {
    if (_lastCacheUpdate == null) return false;
    return DateTime.now().difference(_lastCacheUpdate!) < _cacheDuration;
  }

  Future<String> submitFossil(FossilModel fossil) async {
    try {
      DocumentReference doc = await _firestore
          .collection('fossils')
          .add(fossil.toFirestore());
      _clearCache();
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
        .limit(50)
        .snapshots()
        .map(_mapSnapshotToList);
  }

  Stream<List<FossilModel>> getUserPendingFossils(String userId) {
    return _firestore
        .collection('fossils')
        .where('submittedBy', isEqualTo: userId)
        .where('status', isEqualTo: 'pending')
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map(_mapSnapshotToList);
  }

  Stream<List<FossilModel>> getUserApprovedFossils(String userId) {
    return _firestore
        .collection('fossils')
        .where('submittedBy', isEqualTo: userId)
        .where('status', isEqualTo: 'approved')
        .orderBy('submittedAt', descending: true)
        .limit(50)
        .snapshots()
        .map(_mapSnapshotToList);
  }

  Stream<List<FossilModel>> getAllApprovedFossils() {
    return _firestore
        .collection('fossils')
        .where('status', isEqualTo: 'approved')
        .orderBy('submittedAt', descending: true)
        .limit(50)
        .snapshots()
        .map(_mapSnapshotToList);
  }

  Stream<List<FossilModel>> searchFossils(String query) {
    String queryLower = query.toLowerCase();
    
    return _firestore
        .collection('fossils')
        .where('status', isEqualTo: 'approved')
        .limit(50)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => FossilModel.fromFirestore(doc))
              .where((fossil) => _matchesQuery(fossil, queryLower))
              .toList();
        });
  }

  bool _matchesQuery(FossilModel fossil, String query) {
    return fossil.name.toLowerCase().contains(query) ||
        (fossil.scientificName?.toLowerCase().contains(query) ?? false) ||
        (fossil.correctedName?.toLowerCase().contains(query) ?? false);
  }

  Stream<List<FossilModel>> getUnreviewedFossils() {
    return _firestore
        .collection('fossils')
        .where('status', isEqualTo: 'pending')
        .orderBy('submittedAt', descending: false)
        .limit(50)
        .snapshots()
        .map(_mapSnapshotToList);
  }

  Stream<List<FossilModel>> getExpertReviewedFossils(String expertId) {
    return _firestore
        .collection('fossils')
        .where('expertId', isEqualTo: expertId)
        .where('status', isEqualTo: 'approved')
        .limit(50)
        .snapshots()
        .map(_mapSnapshotToList);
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
        _clearCache();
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
      _clearCache();
    } catch (e) {
      throw 'Failed to approve fossil';
    }
  }

  List<FossilModel> _mapSnapshotToList(QuerySnapshot snapshot) {
    return snapshot.docs
        .map((doc) => FossilModel.fromFirestore(doc))
        .toList();
  }

  void _clearCache() {
    _cache.clear();
    _lastCacheUpdate = null;
  }
}

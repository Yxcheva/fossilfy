import '../models/fossil_model.dart';
import '../data/repositories/fossil_repository.dart';

class FirestoreService {
  final FossilRepository _repository = FossilRepository();

  Future<String> submitFossil(FossilModel fossil) async {
    return await _repository.submitFossil(fossil);
  }

  Stream<List<FossilModel>> getUserFossils(String userId) {
    return _repository.getUserFossils(userId);
  }

  Stream<List<FossilModel>> getUserPendingFossils(String userId) {
    return _repository.getUserPendingFossils(userId);
  }

  Stream<List<FossilModel>> getUserApprovedFossils(String userId) {
    return _repository.getUserApprovedFossils(userId);
  }

  Stream<List<FossilModel>> getAllApprovedFossils() {
    return _repository.getAllApprovedFossils();
  }

  Stream<List<FossilModel>> searchFossils(String query) {
    return _repository.searchFossils(query);
  }

  Stream<List<FossilModel>> getUnreviewedFossils() {
    return _repository.getUnreviewedFossils();
  }

  Stream<List<FossilModel>> getExpertReviewedFossils(String expertId) {
    return _repository.getExpertReviewedFossils(expertId);
  }

  Future<void> updateExpertReview({
    required String fossilId,
    String? correctedName,
    String? expertComments,
  }) async {
    return await _repository.updateExpertReview(
      fossilId: fossilId,
      correctedName: correctedName,
      expertComments: expertComments,
    );
  }

  Future<void> markAsReviewed({
    required String fossilId,
    required String expertId,
    String? correctedName,
    String? expertComments,
  }) async {
    return await _repository.markAsReviewed(
      fossilId: fossilId,
      expertId: expertId,
      correctedName: correctedName,
      expertComments: expertComments,
    );
  }
}

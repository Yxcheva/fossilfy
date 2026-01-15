import '../models/user_profile.dart';
import '../data/repositories/user_repository.dart';

class UserProfileService {
  final UserRepository _repository = UserRepository();

  String? get currentUserId => _repository.currentUserId;

  Future<void> saveProfile(UserProfile profile) async {
    return await _repository.saveProfile(profile);
  }

  Future<UserProfile> loadProfile() async {
    return await _repository.loadProfile();
  }

  Future<UserProfile> loadUserProfile(String userId) async {
    return await _repository.loadUserProfile(userId);
  }

  void clearCache() {
    _repository.clearCache();
  }

  void clearUserCache(String userId) {
    _repository.clearUserCache(userId);
  }
}

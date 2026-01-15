import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_profile.dart';

class UserProfileService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  static UserProfile? _cachedProfile;

  String? get currentUserId => FirebaseAuth.instance.currentUser?.uid;

  Future<void> saveProfile(UserProfile profile) async {
    final userId = currentUserId;
    if (userId == null) throw 'Not logged in';

    await _firestore.collection('user_profiles').doc(userId).set(profile.toJson());
    _cachedProfile = profile;
  }

  Future<UserProfile> loadProfile() async {
    final userId = currentUserId;
    if (userId == null) return UserProfile.defaultProfile;

    if (_cachedProfile != null) {
      return _cachedProfile!;
    }

    try {
      final doc = await _firestore.collection('user_profiles').doc(userId).get();
      
      if (doc.exists && doc.data() != null) {
        _cachedProfile = UserProfile.fromJson(doc.data()!);
        return _cachedProfile!;
      }
    } catch (e) {
    }
    
    _cachedProfile = UserProfile.defaultProfile;
    return _cachedProfile!;
  }

  Future<UserProfile> loadUserProfile(String userId) async {
    try {
      final doc = await _firestore.collection('user_profiles').doc(userId).get();
      
      if (doc.exists && doc.data() != null) {
        return UserProfile.fromJson(doc.data()!);
      }
    } catch (e) {
      // If error, return default
    }
    
    return UserProfile.defaultProfile;
  }

  void clearCache() {
    _cachedProfile = null;
  }
}

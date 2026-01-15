import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/user_model.dart';
import '../../models/user_profile.dart';

class UserRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Cache
  UserProfile? _cachedProfile;
  String? _cachedProfileUserId;
  final Map<String, UserProfile> _userProfileCache = {};
  final Map<String, UserModel> _userModelCache = {};

  String? get currentUserId => FirebaseAuth.instance.currentUser?.uid;

  // Profile operations
  Future<void> saveProfile(UserProfile profile) async {
    final userId = currentUserId;
    if (userId == null) throw 'Not logged in';

    await _firestore
        .collection('user_profiles')
        .doc(userId)
        .set(profile.toJson());
    
    _cachedProfile = profile;
    _cachedProfileUserId = userId;
    _userProfileCache[userId] = profile;
  }

  Future<UserProfile> loadProfile() async {
    final userId = currentUserId;
    if (userId == null) return UserProfile.defaultProfile;

    // Return cached if available
    if (_cachedProfile != null && _cachedProfileUserId == userId) {
      return _cachedProfile!;
    }

    if (_userProfileCache.containsKey(userId)) {
      _cachedProfile = _userProfileCache[userId];
      _cachedProfileUserId = userId;
      return _cachedProfile!;
    }

    return await _loadProfileFromFirestore(userId);
  }

  Future<UserProfile> loadUserProfile(String userId) async {
    // Check cache first
    if (_userProfileCache.containsKey(userId)) {
      return _userProfileCache[userId]!;
    }

    return await _loadProfileFromFirestore(userId);
  }

  Future<UserProfile> _loadProfileFromFirestore(String userId) async {
    try {
      final doc = await _firestore
          .collection('user_profiles')
          .doc(userId)
          .get();
      
      if (doc.exists && doc.data() != null) {
        final profile = UserProfile.fromJson(doc.data()!);
        _userProfileCache[userId] = profile;
        
        if (userId == currentUserId) {
          _cachedProfile = profile;
          _cachedProfileUserId = userId;
        }
        
        return profile;
      }
    } catch (e) {
      // Silent fail, return default
    }
    
    final defaultProfile = UserProfile.defaultProfile;
    _userProfileCache[userId] = defaultProfile;
    return defaultProfile;
  }

  // User model operations
  Future<UserModel?> getUserData(String uid) async {
    // Check cache first
    if (_userModelCache.containsKey(uid)) {
      return _userModelCache[uid];
    }

    try {
      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(uid)
          .get();
      
      if (!doc.exists) return null;
      
      final user = UserModel.fromMap(doc.data() as Map<String, dynamic>, uid);
      _userModelCache[uid] = user;
      return user;
    } catch (e) {
      return null;
    }
  }

  Future<UserModel?> createUser({
    required String uid,
    required String email,
    required String username,
  }) async {
    try {
      UserModel newUser = UserModel(
        uid: uid,
        email: email,
        username: username,
        role: 'user',
        createdAt: DateTime.now(),
      );

      await _firestore.collection('users').doc(uid).set(newUser.toMap());
      _userModelCache[uid] = newUser;
      return newUser;
    } catch (e) {
      throw 'Failed to create user';
    }
  }

  void clearCache() {
    _cachedProfile = null;
    _cachedProfileUserId = null;
    _userProfileCache.clear();
    _userModelCache.clear();
  }

  void clearUserCache(String userId) {
    _userProfileCache.remove(userId);
    _userModelCache.remove(userId);
    if (_cachedProfileUserId == userId) {
      _cachedProfile = null;
      _cachedProfileUserId = null;
    }
  }
}

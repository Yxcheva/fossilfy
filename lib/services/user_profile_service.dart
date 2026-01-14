import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';

class UserProfileService {
  static const String _profileKey = 'user_profile';
  
  static UserProfile? _cachedProfile;

  // Save profile
  Future<void> saveProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    final profileJson = jsonEncode(profile.toJson());
    await prefs.setString(_profileKey, profileJson);
    _cachedProfile = profile;
  }

  // Load profile
  Future<UserProfile> loadProfile() async {
    if (_cachedProfile != null) {
      return _cachedProfile!;
    }

    final prefs = await SharedPreferences.getInstance();
    final profileJson = prefs.getString(_profileKey);
    
    if (profileJson != null) {
      final profileData = jsonDecode(profileJson) as Map<String, dynamic>;
      _cachedProfile = UserProfile.fromJson(profileData);
      return _cachedProfile!;
    }
    
    _cachedProfile = UserProfile.defaultProfile;
    return _cachedProfile!;
  }

  // Clear cache (useful for logout or reset)
  void clearCache() {
    _cachedProfile = null;
  }
}

import 'package:flutter/material.dart';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/fossil_model.dart';
import '../models/user_model.dart';
import '../models/user_profile.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import '../services/user_profile_service.dart';
import 'collection_screen.dart';
import 'edit_profile_screen.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final FirestoreService _firestoreService = FirestoreService();
  final UserProfileService _profileService = UserProfileService();
  final AuthService _authService = AuthService();
  
  List<FossilModel> myCollection = [];
  List<FossilModel> recentFinds = [];
  UserProfile? _userProfile;
  UserModel? _userModel;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    String? userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    // Load user model
    _userModel = await _authService.getUserData(userId);

    // Load profile
    final profile = await _profileService.loadProfile();

    // Load user's approved fossils
    _firestoreService.getUserApprovedFossils(userId).listen((fossils) {
      setState(() {
        myCollection = fossils;
        recentFinds = fossils.take(2).toList();
      });
    });

    setState(() {
      _userProfile = profile;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SingleChildScrollView(
        child: Stack(
          children: [
            Column(
              children: [
                _buildGreenHeader(),
                _buildWhiteContent(),
              ],
            ),
          
            Positioned(
              top: 130,
              left: 0,
              right: 0,
              child: _buildProfileImage(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGreenHeader() {
    return Container(
      height: 210,
      decoration: const BoxDecoration(
        color: Color(0xFF6FC874),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(top: 10, left: 20, right: 20, bottom: 20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  
                  GestureDetector(
                    onTap: () async {
                      final updated = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const EditProfileScreen(),
                        ),
                      );
                      if (updated == true) {
                        _loadData();
                      }
                    },
                    child: const Icon(
                      Icons.edit,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileImage() {
    if (_isLoading) {
      return Center(
        child: Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 6),
            color: const Color.fromARGB(255, 48, 48, 48),
          ),
          child: const CircularProgressIndicator(
            color: Colors.white,
          ),
        ),
      );
    }

    return Center(
      child: Container(
        width: 200,
        height: 200,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 6),
          color: _userProfile?.imagePath != null 
              ? Colors.white 
              : const Color.fromARGB(255, 48, 48, 48),
        ),
        child: ClipOval(
          child: _userProfile?.imagePath != null
              ? Image.file(
                  File(_userProfile!.imagePath!),
                  fit: BoxFit.cover,
                )
              : const Icon(
                  Icons.person,
                  size: 80,
                  color: Color.fromARGB(255, 255, 255, 255),
                ),
        ),
      ),
    );
  }

  Widget _buildWhiteContent() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(40),
          topRight: Radius.circular(40),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 120, left: 20, right: 20, bottom: 20),
        child: Column(
          children: [
            _buildProfileInfo(),
            const SizedBox(height: 30),
            _buildRecentFindsSection(),
            _buildMenuSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileInfo() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        Text(
          _userProfile?.name ?? _userModel?.username ?? 'Fossil Hunter',
          style: const TextStyle(
            fontSize: 35,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _userProfile?.title ?? 'Amateur Fossil Hunter',
          style: TextStyle(
            fontSize: 20,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        _buildExperienceStars(),
        const SizedBox(height: 30),
        Text(
          '${myCollection.length}',
          style: const TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Fossils Found',
          style: TextStyle(
            fontSize: 16,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildExperienceStars() {
    int starCount = 0;
    String experienceLevel = _userProfile?.experienceLevel ?? 'Amateur';
    
    switch (experienceLevel) {
      case 'Beginner':
        starCount = 1;
        break;
      case 'Amateur':
        starCount = 2;
        break;
      case 'Intermediate':
        starCount = 3;
        break;
      case 'Advanced':
        starCount = 4;
        break;
      case 'Expert':
        starCount = 5;
        break;
      default:
        starCount = 2;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        5,
        (index) => Icon(
          index < starCount ? Icons.star : Icons.star_border,
          color: const Color(0xFF6FC874),
          size: 20,
        ),
      ),
    );
  }

  Widget _buildRecentFindsSection() {
    if (recentFinds.isEmpty) {
      return const SizedBox();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 5, vertical: 10),
          child: Text(
            'Recent Finds',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),
        SizedBox(
          height: 180,
          child: Row(
            children: recentFinds.map((fossil) => Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 5),
                child: _buildFossilCard(fossil),
              ),
            )).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildFossilCard(FossilModel fossil) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: AspectRatio(
        aspectRatio: 0.85,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              fossil.imageUrls.first,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => Container(
                color: Colors.grey[300],
                child: const Icon(Icons.image, size: 50, color: Colors.white54),
              ),
            ),

            Positioned(
              bottom: 0, left: 0, right: 0,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black.withOpacity(0.8), Colors.transparent],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      fossil.correctedName ?? fossil.name,
                      style: const TextStyle(
                        color: Colors.white, 
                        fontWeight: FontWeight.bold, 
                        fontSize: 16
                      ),
                    ),
                    if (fossil.scientificName != null)
                      Text(
                        fossil.scientificName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white70, 
                          fontSize: 11
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuSection() {
    return Column(
      children: [
        const SizedBox(height: 20),
        _buildMenuTile(
          'Try Fossil Quiz',
          Icons.quiz,
          () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Quiz feature coming soon!')),
            );
          },
        ),
        const SizedBox(height: 10),
        _buildMenuTile(
          'Become an expert',
          Icons.school,
          () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Expert section coming soon!')),
            );
          },
          hasDropdown: true,
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CollectionScreen(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6FC874),
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            child: const Text(
              'View Collections Page',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuTile(String title, IconData icon, VoidCallback onTap, {bool hasDropdown = false}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.black54),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
        trailing: Icon(
          hasDropdown ? Icons.keyboard_arrow_down : Icons.arrow_forward_ios,
          color: Colors.black54,
          size: hasDropdown ? 28 : 16,
        ),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      ),
    );
  }
}

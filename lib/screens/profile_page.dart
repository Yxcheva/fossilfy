import 'package:flutter/material.dart';
import 'dart:io';
import '../models/fossil.dart';
import '../services/fossil_service.dart';
import '../models/user_profile.dart';
import '../services/user_profile_service.dart';
import 'collection_screen.dart';
import 'edit_profile_screen.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final FossilService _fossilService = FossilService();
  final UserProfileService _profileService = UserProfileService();
  
  late List<Fossil> myCollection;
  late List<Fossil> recentFinds;
  UserProfile? _userProfile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    myCollection = _fossilService.getMyCollection();
    recentFinds = myCollection.take(2).toList(); // Get 2 most recent
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final profile = await _profileService.loadProfile();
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
              top: 130, // Moved down from 120 to accommodate larger image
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
      height: 210, // Increased from 180 to move green section down
      decoration: const BoxDecoration(
        color: Color(0xFF6FC874), // Exact green from your screenshot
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
                      // Reload profile if it was updated
                      if (updated == true) {
                        _loadProfile();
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
        padding: const EdgeInsets.only(top: 120, left: 20, right: 20, bottom: 20), // Increased from 80 to 120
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
          _userProfile?.name ?? 'Olivia Smith',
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
        // Use a fixed height container to maintain aspect ratio
        SizedBox(
          height: 180, // Adjust height to match aspect ratio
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

  Widget _buildFossilCard(Fossil fossil) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: AspectRatio(
        aspectRatio: 0.85, // Same aspect ratio as collection page
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background color matching collection page style
            Container(
              color: Color(fossil.colorSeed),
              child: const Icon(Icons.image, size: 50, color: Colors.white54),
            ),

            // Bottom gradient with fossil info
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
                      fossil.name,
                      style: const TextStyle(
                        color: Colors.white, 
                        fontWeight: FontWeight.bold, 
                        fontSize: 16
                      ),
                    ),
                    Text(
                      fossil.scientificName,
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
        const SizedBox(height: 20), // Added padding above "Try Fossil Quiz"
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
        // View Full Collection Button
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
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/user_profile_service.dart';
import '../models/user_model.dart';
import '../models/user_profile.dart';
import '../models/fossil_model.dart';
import '../widgets/review_panel.dart';
import 'fossil_detail_screen.dart';
import 'profile_page.dart';

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final UserProfileService _profileService = UserProfileService();
  final TextEditingController _searchController = TextEditingController();

  bool _showPanel = false;
  int _selectedToggleIndex = 0;
  bool _isSearching = false;
  UserProfile? _currentUserProfile;

  @override
  void initState() {
    super.initState();
    _loadCurrentUserProfile();
  }

  Future<void> _loadCurrentUserProfile() async {
    final profile = await _profileService.loadProfile();
    setState(() {
      _currentUserProfile = profile;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String? currentUserId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                _buildHeader(currentUserId),
                _buildSearchBar(),
                _buildToggleSwitch(),
                Expanded(child: _buildGrid(currentUserId)),
              ],
            ),
          ),

          if (_showPanel)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _showPanel = false),
                child: ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
                    child: Container(color: Colors.black.withOpacity(0.2)),
                  ),
                ),
              ),
            ),

          if (_showPanel && currentUserId != null)
            Align(
              alignment: Alignment.bottomCenter,
              child: StreamBuilder<List<FossilModel>>(
                stream: _firestoreService.getUserPendingFossils(currentUserId),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const SizedBox();
                  }
                  return ReviewPanel(
                    pendingItems: snapshot.data!,
                    onClose: () => setState(() => _showPanel = false),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(String? currentUserId) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(width: 40),
          const Spacer(),
          GestureDetector(
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfilePage()),
              );
              _loadCurrentUserProfile();
            },
            child: _currentUserProfile?.imagePath != null
                ? CircleAvatar(
                    radius: 18,
                    backgroundImage: NetworkImage(_currentUserProfile!.imagePath!),
                    backgroundColor: Colors.grey[300],
                  )
                : const CircleAvatar(
                    backgroundColor: Colors.black,
                    radius: 18,
                    child: Icon(Icons.person, color: Colors.white, size: 20),
                  ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () async {
              await AuthService().signOut();
            },
            child: const CircleAvatar(
              backgroundColor: Colors.black,
              radius: 18,
              child: Icon(Icons.logout, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Finds", style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.black)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: "Search...",
                    hintStyle: const TextStyle(color: Colors.grey),
                    filled: true,
                    fillColor: Colors.grey[200],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onChanged: (value) {
                    setState(() => _isSearching = value.isNotEmpty);
                  },
                ),
              ),
              const SizedBox(width: 10),
              const Icon(Icons.filter_alt_outlined, size: 28),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToggleSwitch() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      height: 40,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          _buildToggleButton("All Finds", 0),
          _buildToggleButton("My Collection", 1),
        ],
      ),
    );
  }

  Widget _buildToggleButton(String text, int index) {
    final isSelected = _selectedToggleIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedToggleIndex = index),
        child: Container(
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            boxShadow: isSelected ? [const BoxShadow(color: Colors.black12, blurRadius: 4)] : [],
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.black : Colors.grey[600],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGrid(String? currentUserId) {
    if (currentUserId == null) {
      return const Center(child: Text('Please log in'));
    }

    Stream<List<FossilModel>> stream;

    if (_isSearching && _searchController.text.isNotEmpty) {
      stream = _firestoreService.searchFossils(_searchController.text);
    } else if (_selectedToggleIndex == 0) {
      stream = _firestoreService.getAllApprovedFossils();
    } else {
      stream = _firestoreService.getUserApprovedFossils(currentUserId);
    }

    return StreamBuilder<List<FossilModel>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No fossils found'));
        }

        List<FossilModel> fossils = snapshot.data!;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 24, bottom: 10, right: 24),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "${fossils.length} results",
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  childAspectRatio: 0.75,
                ),
                itemCount: fossils.length,
                itemBuilder: (context, index) {
                  final fossil = fossils[index];
                  return _buildGridItem(fossil);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildGridItem(FossilModel fossil) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FossilDetailScreen(fossil: fossil),
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              fossil.imageUrls.first,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return Container(
                  color: Colors.grey[300],
                  child: const Center(child: CircularProgressIndicator()),
                );
              },
              errorBuilder: (context, error, stack) => Container(
                color: Colors.grey[300],
                child: const Icon(Icons.broken_image, size: 50),
              ),
            ),

            Positioned(
              top: 10,
              left: 10,
              child: FutureBuilder<UserProfile>(
                future: _profileService.loadUserProfile(fossil.submittedBy),
                builder: (context, snapshot) {
                  if (snapshot.hasData && snapshot.data!.imagePath != null) {
                    return CircleAvatar(
                      radius: 14,
                      backgroundColor: Colors.white,
                      child: CircleAvatar(
                        radius: 12,
                        backgroundImage: NetworkImage(snapshot.data!.imagePath!),
                        backgroundColor: Colors.grey[400],
                      ),
                    );
                  }
                  
                  return FutureBuilder<UserModel?>(
                    future: AuthService().getUserData(fossil.submittedBy),
                    builder: (context, userSnapshot) {
                      String initial = '?';
                      if (userSnapshot.hasData && userSnapshot.data != null && userSnapshot.data!.username.isNotEmpty) {
                        initial = userSnapshot.data!.username[0];
                      }
                      return CircleAvatar(
                        radius: 14,
                        backgroundColor: Colors.white,
                        child: CircleAvatar(
                          radius: 12,
                          backgroundColor: Colors.grey[400],
                          child: Text(
                            initial.toUpperCase(),
                            style: const TextStyle(fontSize: 10, color: Colors.white),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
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
                  children: [
                    Text(
                      fossil.correctedName ?? fossil.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    if (fossil.scientificName != null)
                      Text(
                        fossil.scientificName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white70, fontSize: 11),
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
}

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/fossil_model.dart';
import '../models/user_model.dart';
import '../models/user_profile.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import '../services/user_profile_service.dart';
import 'fossil_detail_screen.dart';
import 'edit_profile_screen.dart';

class ProfilePage extends StatefulWidget {
  final String? viewingUserId;
  
  const ProfilePage({super.key, this.viewingUserId});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final FirestoreService _firestoreService = FirestoreService();
  final UserProfileService _profileService = UserProfileService();
  final AuthService _authService = AuthService();
  
  List<FossilModel> myFinds = [];
  List<FossilModel> myReviews = [];
  UserProfile? _userProfile;
  UserModel? _userModel;
  bool _isLoading = true;
  bool _isOwnProfile = true;
  bool _isExpert = false;
  late String _targetUserId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    String? currentUserId = FirebaseAuth.instance.currentUser?.uid;
    _targetUserId = widget.viewingUserId ?? currentUserId ?? '';
    
    _isOwnProfile = (_targetUserId == currentUserId);

    if (_targetUserId.isEmpty) return;

    _userModel = await _authService.getUserData(_targetUserId);
    _isExpert = _userModel?.role == 'expert';
    
    final profile = await _profileService.loadUserProfile(_targetUserId);

    _firestoreService.getUserApprovedFossils(_targetUserId).listen((fossils) {
      if (mounted) {
        setState(() {
          myFinds = fossils;
        });
      }
    });

    if (_isExpert) {
      _firestoreService.getExpertReviewedFossils(_targetUserId).listen((fossils) {
        if (mounted) {
          setState(() {
            myReviews = fossils;
          });
        }
      });
    }

    if (mounted) {
      setState(() {
        _userProfile = profile;
        _isLoading = false;
      });
    }
  }

  Future<void> _handleLogout() async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _authService.signOut();
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
    }
  }

  void _navigateToCollection() {
    if (_isOwnProfile) {
      Navigator.pop(context);
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => UserCollectionScreen(
            userId: _targetUserId,
            showFinds: true,
          ),
        ),
      );
    }
  }

  void _viewAllFinds() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UserCollectionScreen(
          userId: _targetUserId,
          showFinds: true,
        ),
      ),
    );
  }

  void _viewAllReviews() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UserCollectionScreen(
          userId: _targetUserId,
          showFinds: false,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildGreenHeader(),
            const SizedBox(height: 120),
            _buildWhiteContent(),
          ],
        ),
      ),
    );
  }

  Widget _buildGreenHeader() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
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
                      if (_isOwnProfile)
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
        ),
        Positioned(
          top: 110,
          left: 0,
          right: 0,
          child: Center(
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
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: Colors.white))
                    : _userProfile?.imagePath != null
                        ? Image.network(
                            _userProfile!.imagePath!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stack) {
                              return const Icon(
                                Icons.person,
                                size: 80,
                                color: Colors.white,
                              );
                            },
                          )
                        : const Icon(
                            Icons.person,
                            size: 80,
                            color: Colors.white,
                          ),
              ),
            ),
          ),
        ),
      ],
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
        padding: const EdgeInsets.only(top: 20, left: 20, right: 20, bottom: 20),
        child: Column(
          children: [
            _buildProfileInfo(),
            const SizedBox(height: 30),
            if (_isExpert && myReviews.isNotEmpty) ...[
              _buildRecentReviewsSection(),
              const SizedBox(height: 20),
            ],
            if (myFinds.isNotEmpty) _buildRecentFindsSection(),
            const SizedBox(height: 20),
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

    int totalCount = myFinds.length + (_isExpert ? myReviews.length : 0);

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
          _userProfile?.title ?? (_isExpert ? 'Expert Reviewer' : 'Beginner Fossil Hunter'),
          style: TextStyle(
            fontSize: 20,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        _buildExperienceStars(),
        const SizedBox(height: 30),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildStatColumn(myFinds.length.toString(), 'Finds'),
            if (_isExpert) ...[
              const SizedBox(width: 40),
              _buildStatColumn(myReviews.length.toString(), 'Reviews'),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildStatColumn(String count, String label) {
    return Column(
      children: [
        Text(
          count,
          style: const TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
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
    String experienceLevel = _userProfile?.experienceLevel ?? 'Beginner';
    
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
        starCount = 1;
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

  Widget _buildRecentReviewsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Reviews',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              GestureDetector(
                onTap: _viewAllReviews,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0xFF6FC874),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: myReviews.length,
            itemBuilder: (context, index) {
              final fossil = myReviews[index];
              return Container(
                width: 140,
                margin: const EdgeInsets.only(right: 10),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FossilDetailScreen(fossil: fossil),
                      ),
                    );
                  },
                  child: _buildFossilCard(fossil, isReview: true),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRecentFindsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Finds',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              GestureDetector(
                onTap: _viewAllFinds,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0xFF6FC874),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: myFinds.length,
            itemBuilder: (context, index) {
              final fossil = myFinds[index];
              return Container(
                width: 140,
                margin: const EdgeInsets.only(right: 10),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FossilDetailScreen(fossil: fossil),
                      ),
                    );
                  },
                  child: _buildFossilCard(fossil, isReview: false),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFossilCard(FossilModel fossil, {required bool isReview}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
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
          if (isReview)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF6FC874),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.verified, color: Colors.white, size: 12),
                    SizedBox(width: 4),
                    Text(
                      'Reviewed',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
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
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    fossil.correctedName ?? fossil.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  if (fossil.scientificName != null)
                    Text(
                      fossil.scientificName!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuSection() {
    return Column(
      children: [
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
        if (!_isExpert)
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
        if (!_isExpert) const SizedBox(height: 10),
        if (_isOwnProfile) ...[
          _buildMenuTile(
            'Logout',
            Icons.logout,
            _handleLogout,
            isDestructive: true,
          ),
          const SizedBox(height: 20),
        ],
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _navigateToCollection,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6FC874),
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            child: Text(
              _isOwnProfile ? 'Back to Collection' : 'View Collection',
              style: const TextStyle(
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

  Widget _buildMenuTile(
    String title,
    IconData icon,
    VoidCallback onTap,
    {bool hasDropdown = false, bool isDestructive = false}
  ) {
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
        leading: Icon(
          icon,
          color: isDestructive ? Colors.red : Colors.black54,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: isDestructive ? Colors.red : Colors.black,
          ),
        ),
        trailing: Icon(
          hasDropdown ? Icons.keyboard_arrow_down : Icons.arrow_forward_ios,
          color: isDestructive ? Colors.red : Colors.black54,
          size: hasDropdown ? 28 : 16,
        ),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      ),
    );
  }
}

class UserCollectionScreen extends StatelessWidget {
  final String userId;
  final bool showFinds;

  const UserCollectionScreen({
    super.key,
    required this.userId,
    this.showFinds = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          showFinds ? 'Collection' : 'Expert Reviews',
          style: const TextStyle(color: Colors.black),
        ),
      ),
      body: StreamBuilder<List<FossilModel>>(
        stream: showFinds
            ? FirestoreService().getUserApprovedFossils(userId)
            : FirestoreService().getExpertReviewedFossils(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(showFinds ? 'No fossils found' : 'No reviews yet'),
            );
          }

          final fossils = snapshot.data!;

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: fossils.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final fossil = fossils[index];
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => FossilDetailScreen(fossil: fossil),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Stack(
                          children: [
                            AspectRatio(
                              aspectRatio: 16 / 9,
                              child: Image.network(
                                fossil.imageUrls.first,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stack) => Container(
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.image, size: 50),
                                ),
                              ),
                            ),
                            if (!showFinds)
                              Positioned(
                                top: 12,
                                right: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF6FC874),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.verified, color: Colors.white, size: 14),
                                      SizedBox(width: 4),
                                      Text(
                                        'Reviewed',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              fossil.correctedName ?? fossil.name,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            if (fossil.scientificName != null)
                              Text(
                                fossil.scientificName!,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey[700],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

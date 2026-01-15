import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/user_profile_service.dart';
import '../models/user_model.dart';
import '../models/fossil_model.dart';
import '../models/user_profile.dart';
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
  int _toggleIndex = 0;
  String? _selectedSort;
  final Set<String> _selectedTypes = {};
  bool _isSearching = false;
  UserProfile? _currentUserProfile;
  String? _lastLoadedUserId;

  @override
  void initState() {
    super.initState();
    _loadCurrentUserProfile();
  }

  Future<void> _loadCurrentUserProfile() async {
    String? currentUserId = FirebaseAuth.instance.currentUser?.uid;
    
    if (currentUserId != _lastLoadedUserId) {
      _profileService.clearCache();
      _lastLoadedUserId = currentUserId;
    }
    
    final profile = await _profileService.loadProfile();
    if (mounted) {
      setState(() {
        _currentUserProfile = profile;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFilterModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      const Align(
                        alignment: Alignment.center,
                        child: Text(
                          "Filters",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const CircleAvatar(
                            radius: 16,
                            backgroundColor: Colors.black,
                            child: Icon(Icons.close, color: Colors.white, size: 18),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text("Sort by", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _FilterPill(
                        label: "Newest first",
                        selected: _selectedSort == "Newest first",
                        onTap: () => setModalState(() => _selectedSort = "Newest first"),
                      ),
                      _FilterPill(
                        label: "Oldest first",
                        selected: _selectedSort == "Oldest first",
                        onTap: () => setModalState(() => _selectedSort = "Oldest first"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const Text("Fossil type", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _FilterPill(
                        label: "Mammals",
                        selected: _selectedTypes.contains("Mammals"),
                        onTap: () => setModalState(() {
                          _selectedTypes.contains("Mammals")
                              ? _selectedTypes.remove("Mammals")
                              : _selectedTypes.add("Mammals");
                        }),
                      ),
                      _FilterPill(
                        label: "Marine mammals",
                        selected: _selectedTypes.contains("Marine mammals"),
                        onTap: () => setModalState(() {
                          _selectedTypes.contains("Marine mammals")
                              ? _selectedTypes.remove("Marine mammals")
                              : _selectedTypes.add("Marine mammals");
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 120,
                        height: 44,
                        child: ElevatedButton(
                          onPressed: () {
                            setModalState(() {
                              _selectedSort = null;
                              _selectedTypes.clear();
                            });
                            setState(() {
                              _selectedSort = null;
                              _selectedTypes.clear();
                            });
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                          ),
                          child: const Text("Delete", style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ),
                      const SizedBox(width: 14),
                      SizedBox(
                        width: 120,
                        height: 44,
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {});
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6FC874),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                          ),
                          child: const Text("Confirm", style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    String? currentUserId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                _buildHeader(currentUserId),
                _buildSearchBar(),
                _buildToggleSwitch(),
                Expanded(child: _buildList(currentUserId)),
              ],
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              ignoring: !_showPanel,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 250),
                opacity: _showPanel ? 1 : 0,
                child: GestureDetector(
                  onTap: () => setState(() => _showPanel = false),
                  child: Container(color: Colors.black.withOpacity(0.2)),
                ),
              ),
            ),
          ),
          if (currentUserId != null)
            AnimatedSlide(
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOutCubic,
              offset: _showPanel ? Offset.zero : const Offset(0, 1),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: StreamBuilder<List<FossilModel>>(
                  stream: _firestoreService.getUserPendingFossils(currentUserId),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const SizedBox();
                    return ReviewPanel(
                      pendingItems: snapshot.data!,
                      onClose: () => setState(() => _showPanel = false),
                    );
                  },
                ),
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
          GestureDetector(
            onTap: () => setState(() => _showPanel = true),
            child: const Icon(Icons.notifications_none, size: 24, color: Colors.black),
          ),
          GestureDetector(
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfilePage()),
              );
              _loadCurrentUserProfile();
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _currentUserProfile?.imagePath != null
                    ? Colors.white
                    : const Color.fromARGB(255, 48, 48, 48),
              ),
              child: ClipOval(
                child: _currentUserProfile?.imagePath != null
                    ? Image.network(
                        _currentUserProfile!.imagePath!,
                        fit: BoxFit.cover,
                        key: ValueKey(_currentUserProfile!.imagePath),
                        errorBuilder: (context, error, stack) {
                          return const Icon(Icons.person, size: 24, color: Colors.white);
                        },
                      )
                    : const Icon(Icons.person, size: 24, color: Colors.white),
              ),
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
          const Text("Finds", style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: Colors.black)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 45,
                  decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(30)),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _isSearching = val.isNotEmpty),
                    decoration: InputDecoration(
                      hintText: "Search...",
                      hintStyle: const TextStyle(color: Colors.grey),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      suffixIcon: IconButton(
                        onPressed: _showFilterModal,
                        icon: const Icon(Icons.filter_alt_outlined, color: Colors.black),
                      ),
                    ),
                  ),
                ),
              ),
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
      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          _buildToggleButton("All Finds", 0),
          _buildToggleButton("My Collection", 1),
        ],
      ),
    );
  }

  Widget _buildToggleButton(String text, int index) {
    final isSelected = _toggleIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _toggleIndex = index),
        child: Container(
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            boxShadow: isSelected ? [const BoxShadow(color: Colors.black12, blurRadius: 2)] : [],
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

  Widget _buildList(String? currentUserId) {
    if (currentUserId == null) {
      return const Center(child: Text('Please log in'));
    }

    Stream<List<FossilModel>> stream;
    if (_isSearching && _searchController.text.isNotEmpty) {
      stream = _firestoreService.searchFossils(_searchController.text);
    } else if (_toggleIndex == 0) {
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

        if (_selectedSort == "Oldest first") {
          fossils = fossils.reversed.toList();
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 24, bottom: 10, right: 24),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text("${fossils.length} results", style: const TextStyle(color: Colors.grey)),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                itemCount: fossils.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final fossil = fossils[index];
                  return _buildListItem(fossil);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildListItem(FossilModel fossil) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => FossilDetailScreen(fossil: fossil)),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25)),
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
                        child: const Icon(Icons.image, size: 50, color: Colors.white54),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: const [BoxShadow(color: Color(0x11000000), blurRadius: 10, offset: Offset(0, 4))],
                      ),
                      child: Text(
                        "${fossil.submittedAt.day}/${fossil.submittedAt.month}/${fossil.submittedAt.year}",
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(5, 10, 5, 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 38,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            fossil.correctedName ?? fossil.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500, height: 1.0),
                          ),
                          Text(
                            fossil.scientificName ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 13, height: 1.0, color: Colors.grey[700], fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
                    child: const Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const _FilterPill({required this.label, this.selected = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.black : Colors.white,
          border: Border.all(color: Colors.black, width: 1),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: selected ? Colors.white : Colors.black),
        ),
      ),
    );
  }
}

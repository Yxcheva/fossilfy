import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_service.dart';
import '../services/user_profile_service.dart';
import '../models/fossil_model.dart';
import '../models/user_profile.dart';
import '../widgets/review_panel.dart';
import '../core/constants/app_colors.dart';
import 'collection/widgets/collection_header.dart';
import 'collection/widgets/search_bar_widget.dart';
import 'collection/widgets/toggle_switch.dart';
import 'collection/widgets/fossil_card.dart';
import 'collection/widgets/filter_modal.dart';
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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

  void _showFilterModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return FilterModal(
          selectedSort: _selectedSort,
          selectedTypes: _selectedTypes,
          onApply: (sort, types) {
            setState(() {
              _selectedSort = sort;
              _selectedTypes.clear();
              _selectedTypes.addAll(types);
            });
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    String? currentUserId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                CollectionHeader(
                  onNotificationTap: () => setState(() => _showPanel = true),
                  onProfileTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ProfilePage()),
                    );
                    _loadCurrentUserProfile();
                  },
                  userProfile: _currentUserProfile,
                  badge: currentUserId != null
                      ? StreamBuilder<List<FossilModel>>(
                          stream: _firestoreService.getUserPendingFossils(currentUserId),
                          builder: (context, snapshot) {
                            int count = snapshot.data?.length ?? 0;
                            if (count == 0) return const SizedBox.shrink();
                            return GestureDetector(
                              onTap: () => setState(() => _showPanel = true),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF6CC26D),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black12,
                                      blurRadius: 8,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  "$count",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            );
                          },
                        )
                      : null,
                ),
                SearchBarWidget(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _isSearching = val.isNotEmpty),
                  onFilterTap: _showFilterModal,
                ),
                ToggleSwitch(
                  selectedIndex: _toggleIndex,
                  onToggle: (index) => setState(() => _toggleIndex = index),
                ),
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
                child: Text(
                  "${fossils.length} results",
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                itemCount: fossils.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final fossil = fossils[index];
                  return FossilCard(
                    fossil: fossil,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => FossilDetailScreen(fossil: fossil),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

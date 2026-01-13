import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/fossil.dart';
import '../services/fossil_service.dart';
import 'review_panel.dart';
import 'profile_page.dart';

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  final FossilService _service = FossilService();
  final TextEditingController _searchController = TextEditingController();
  
  List<Fossil> _masterList = [];
  List<Fossil> _displayList = [];
  List<Fossil> _pendingItems = [];
  
  bool _showPanel = false;
  int _toggleIndex = 0; 

  @override
  void initState() {
    super.initState();
    _pendingItems = _service.getPending();
    _masterList = _service.getAllApproved();
    _displayList = List.from(_masterList);
  }

  void _filterData() {
    String query = _searchController.text.toLowerCase();
    
    List<Fossil> source = _toggleIndex == 0 
        ? _service.getAllApproved() 
        : _service.getMyCollection();

    setState(() {
      if (query.isEmpty) {
        _displayList = source;
      } else {
        _displayList = source.where((item) {
          return item.name.toLowerCase().contains(query) || 
                 item.scientificName.toLowerCase().contains(query) ||
                 item.finderName.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  void _onToggleChanged(int index) {
    setState(() {
      _toggleIndex = index;
    });
    _filterData();
  }

  void _showFilterModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Filter & Sort", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text("Date: Newest First"),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                leading: const Icon(Icons.sort_by_alpha),
                title: const Text("Name: A-Z"),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                _buildSearchBar(),
                _buildToggleSwitch(),
                _buildResultCount(),
                Expanded(child: _buildGrid()),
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
                    child: Container(
                      color: Colors.black.withOpacity(0.2),
                    ),
                  ),
                ),
              ),
            ),

          if (_showPanel)
            Align(
              alignment: Alignment.bottomCenter,
              child: ReviewPanel(
                pendingItems: _pendingItems,
                onClose: () => setState(() => _showPanel = false),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => setState(() => _showPanel = true),
            child: Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: Color(0xFF6CC26D),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                "${_pendingItems.length}",
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfilePage()),
              );
            },
            child: const CircleAvatar(
              backgroundColor: Colors.black,
              radius: 16,
              child: Icon(Icons.person, color: Colors.white, size: 20),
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
                child: Container(
                  height: 45,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => _filterData(),
                    decoration: const InputDecoration(
                      hintText: "Search...",
                      hintStyle: TextStyle(color: Colors.grey),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      prefixIcon: Icon(Icons.search, color: Colors.grey),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: _showFilterModal,
                child: const Icon(Icons.filter_alt_outlined, size: 28),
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
    final isSelected = _toggleIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => _onToggleChanged(index),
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

  Widget _buildResultCount() {
    return Padding(
      padding: const EdgeInsets.only(left: 24, bottom: 10, right: 24),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text("${_displayList.length} results", style: const TextStyle(color: Colors.grey)),
      ),
    );
  }

  Widget _buildGrid() {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
        childAspectRatio: 0.85, 
      ),
      itemCount: _displayList.length,
      itemBuilder: (context, index) {
        final item = _displayList[index];
        return ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Container(
                color: Color(item.colorSeed),
                child: const Icon(Icons.image, size: 50, color: Colors.white54),
              ),
              
              Positioned(
                top: 10,
                left: 10,
                child: CircleAvatar(
                  radius: 14,
                  backgroundColor: Colors.white,
                  child: CircleAvatar(
                    radius: 12,
                    backgroundColor: Colors.grey[400],
                    child: Text(item.finderName.isNotEmpty ? item.finderName[0] : "?", 
                      style: const TextStyle(fontSize: 10, color: Colors.white)),
                  ),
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
                    children: [
                      Text(
                        item.name,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(
                        item.scientificName,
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
        );
      },
    );
  }
}

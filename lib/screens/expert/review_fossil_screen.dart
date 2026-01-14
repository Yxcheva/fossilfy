import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/firestore_service.dart';
import '../../models/fossil_model.dart';
import 'edit_fossil_screen.dart';
import 'confirmation_screen.dart';
import 'widgets/common_widgets.dart';

class ReviewFossilScreen extends StatefulWidget {
  final FossilModel fossil;
  const ReviewFossilScreen({super.key, required this.fossil});

  @override
  State<ReviewFossilScreen> createState() => _ReviewFossilScreenState();
}

class _ReviewFossilScreenState extends State<ReviewFossilScreen> {
  late FossilModel _fossil;
  final FirestoreService _firestoreService = FirestoreService();
  final PageController _page = PageController();
  int _pageIndex = 0;
  bool _isImageExpanded = false;

  @override
  void initState() {
    super.initState();
    _fossil = widget.fossil;
  }

  Future<void> _edit() async {
    final updated = await Navigator.of(context).push<FossilModel>(
      MaterialPageRoute(
        builder: (_) => EditFossilScreen(fossil: _fossil),
      ),
    );
    
    if (updated != null) {
      // Navigate to confirmation screen
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ConfirmationScreen(fossil: updated),
        ),
      );
    }
  }

  Future<void> _confirm() async {
    String? currentUserId = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserId == null) return;

    try {
      await _firestoreService.markAsReviewed(
        fossilId: _fossil.id,
        expertId: currentUserId,
        correctedName: null,
        expertComments: null,
      );

      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ConfirmationScreen(fossil: _fossil),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  void _toggleImageExpanded() {
    setState(() => _isImageExpanded = !_isImageExpanded);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              const collapsedAspectRatio = 16 / 11;
              const expandedAspectRatio = 4 / 5;
              final collapsedWidth = constraints.maxWidth;
              final collapsedHeight = collapsedWidth / collapsedAspectRatio;
              final availableHeight = constraints.maxHeight - (kToolbarHeight + 12);
              var expandedWidth = collapsedWidth;
              var expandedHeight = expandedWidth / expandedAspectRatio;
              if (expandedHeight > availableHeight) {
                expandedHeight = availableHeight;
                expandedWidth = expandedHeight * expandedAspectRatio;
              }
              final imageWidth = _isImageExpanded ? expandedWidth : collapsedWidth;
              final imageHeight = _isImageExpanded ? expandedHeight : collapsedHeight;
              final detailsHeight = math.max(
                0.0,
                constraints.maxHeight - (kToolbarHeight + 12 + imageHeight),
              );

              return Column(
                children: [
                  Row(
                    children: [
                      CircleIconButton(
                        icon: Icons.arrow_back,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const Spacer(),
                      CircleIconButton(icon: Icons.more_horiz, onTap: _toggleImageExpanded),
                    ],
                  ),
                  const SizedBox(height: 12),

                  AnimatedSize(
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeInOutCubic,
                    alignment: Alignment.topCenter,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: SizedBox(
                        width: imageWidth,
                        height: imageHeight,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Stack(
                            children: [
                              PageView.builder(
                                controller: _page,
                                itemCount: _fossil.imageUrls.length,
                                onPageChanged: (i) => setState(() => _pageIndex = i),
                                itemBuilder: (_, i) =>
                                    Image.network(
                                      _fossil.imageUrls[i], 
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stack) {
                                        return Container(
                                          color: Colors.grey[300],
                                          child: const Icon(Icons.broken_image, size: 50),
                                        );
                                      },
                                    ),
                              ),
                              Positioned(
                                right: 10,
                                top: 10,
                                child: CircleIconButton(
                                  icon: Icons.open_in_full,
                                  onTap: _toggleImageExpanded,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 500),
                    reverseDuration: const Duration(milliseconds: 350),
                    switchInCurve: Curves.easeInOutCubic,
                    switchOutCurve: Curves.easeInOutCubic,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SizeTransition(
                          sizeFactor: animation,
                          axisAlignment: -1,
                          child: child,
                        ),
                      );
                    },
                    child: _isImageExpanded
                        ? const SizedBox.shrink()
                        : SizedBox(
                            key: const ValueKey('details'),
                            height: detailsHeight,
                            child: Column(
                              children: [
                                const SizedBox(height: 10),
                                Dots(count: _fossil.imageUrls.length, index: _pageIndex),
                                const SizedBox(height: 10),

                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    _fossil.name,
                                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                                  ),
                                ),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    _fossil.location,
                                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                                  ),
                                ),
                                const SizedBox(height: 14),

                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    'User identification',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.grey.shade800,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: _fossil.tags.map((t) => ChipPill(label: t)).toList(),
                                  ),
                                ),
                                const SizedBox(height: 14),

                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    'AI review results',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.grey.shade800,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),

                                Expanded(
                                  child: SingleChildScrollView(
                                    child: Text(
                                      _fossil.aiDescription,
                                      style: TextStyle(
                                        fontSize: 13,
                                        height: 1.35,
                                        color: Colors.grey.shade800,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(child: PrimaryButton(label: 'Approve', onTap: _confirm)),
                                    const SizedBox(width: 10),
                                    SizedBox(
                                      width: 96,
                                      child: SecondaryButton(
                                        label: 'Edit',
                                        onTap: _edit,
                                        background: Colors.black,
                                        foreground: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

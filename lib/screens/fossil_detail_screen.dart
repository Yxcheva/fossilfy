import 'package:flutter/material.dart';
import '../models/fossil_model.dart';
import '../services/auth_service.dart';
import '../services/user_profile_service.dart';
import '../models/user_model.dart';
import '../models/user_profile.dart';
import '../core/constants/app_colors.dart';
import '../core/utils/date_formatter.dart';
import '../core/widgets/cached_image.dart';
import 'ar/ar_view_screen.dart';
import '../widgets/comments_section.dart';

class FossilDetailScreen extends StatefulWidget {
  final FossilModel fossil;

  const FossilDetailScreen({super.key, required this.fossil});

  @override
  State<FossilDetailScreen> createState() => _FossilDetailScreenState();
}

class _FossilDetailScreenState extends State<FossilDetailScreen> {
  final PageController _pageController = PageController();
  final UserProfileService _profileService = UserProfileService();
  int _currentPage = 0;
  bool _isImageExpanded = false;
  bool _commentsExpanded = false;

  void _openARView() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ARViewScreen(
          fossilName: widget.fossil.correctedName ?? widget.fossil.name,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImageCarousel(),
              const SizedBox(height: 15),
              if (widget.fossil.imageUrls.length > 1) _buildPageIndicator(),
              const SizedBox(height: 25),
              _buildFossilInfo(),
              const SizedBox(height: 20),
              _buildMatchBadge(),
              const SizedBox(height: 20),
              _buildSubmitterInfo(),
              const SizedBox(height: 25),
              if (widget.fossil.tags.isNotEmpty) _buildUserIdentification(),
              _buildAIAnalysis(),
              if (widget.fossil.expertComments != null &&
                  widget.fossil.expertComments!.isNotEmpty &&
                  widget.fossil.expertId != null)
                _buildExpertReview(),

              const Divider(height: 40, thickness: 1),
              _buildCommentsToggleRow(),
              if (_commentsExpanded) ...[
                const SizedBox(height: 12),
                CommentsSection(fossilId: widget.fossil.id),
                const SizedBox(height: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCommentsToggleRow() {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => setState(() => _commentsExpanded = !_commentsExpanded),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(
              _commentsExpanded ? Icons.chat_bubble : Icons.chat_bubble_outline,
              color: AppColors.primary,
            ),
            const SizedBox(width: 10),
            Text(
              'Comments',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey[900],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageCarousel() {
    return GestureDetector(
      onTap: () => setState(() => _isImageExpanded = !_isImageExpanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: _isImageExpanded ? 500 : 300,
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              onPageChanged: (index) => setState(() => _currentPage = index),
              itemCount: widget.fossil.imageUrls.length,
              itemBuilder: (context, index) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: CachedImage(
                    imageUrl: widget.fossil.imageUrls[index],
                    fit: BoxFit.cover,
                  ),
                );
              },
            ),
            Positioned(
              bottom: 16,
              right: 16,
              child: GestureDetector(
                onTap: _openARView,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.view_in_ar,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'View in AR',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        widget.fossil.imageUrls.length,
        (index) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: _currentPage == index ? 20 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: _currentPage == index ? AppColors.primary : Colors.grey[300],
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }

  Widget _buildFossilInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.fossil.correctedName ?? widget.fossil.name,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (widget.fossil.scientificName != null)
          Text(
            widget.fossil.scientificName!,
            style: TextStyle(
              fontSize: 18,
              fontStyle: FontStyle.italic,
              color: Colors.grey[600],
            ),
          ),
        const SizedBox(height: 15),
        Row(
          children: [
            Icon(Icons.location_on, size: 20, color: Colors.grey[600]),
            const SizedBox(width: 5),
            Text(
              widget.fossil.location,
              style: TextStyle(fontSize: 16, color: Colors.grey[700]),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMatchBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '${widget.fossil.matchPercent}% AI Match',
        style: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildSubmitterInfo() {
    return FutureBuilder<UserProfile>(
      future: _profileService.loadUserProfile(widget.fossil.submittedBy),
      builder: (context, profileSnapshot) {
        return FutureBuilder<UserModel?>(
          future: AuthService().getUserData(widget.fossil.submittedBy),
          builder: (context, userSnapshot) {
            String displayName = 'Unknown User';
            Widget avatar;

            if (profileSnapshot.hasData) {
              displayName = profileSnapshot.data!.name;
              if (profileSnapshot.data!.imagePath != null) {
                avatar = CircleAvatar(
                  radius: 15,
                  backgroundImage: NetworkImage(
                    profileSnapshot.data!.imagePath!,
                  ),
                  backgroundColor: Colors.grey[400],
                );
              } else {
                avatar = CircleAvatar(
                  radius: 15,
                  backgroundColor: Colors.grey[400],
                  child: Text(
                    displayName[0].toUpperCase(),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              }
            } else if (userSnapshot.hasData && userSnapshot.data != null) {
              displayName = userSnapshot.data!.username;
              avatar = CircleAvatar(
                radius: 15,
                backgroundColor: Colors.grey[400],
                child: Text(
                  displayName[0].toUpperCase(),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            } else {
              avatar = CircleAvatar(
                radius: 15,
                backgroundColor: Colors.grey[400],
                child: const Icon(Icons.person, size: 12, color: Colors.white),
              );
            }

            return Row(
              children: [
                avatar,
                const SizedBox(width: 10),
                Text(
                  'Submitted by $displayName',
                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildUserIdentification() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'User Identification',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: widget.fossil.tags.map((tag) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(tag, style: const TextStyle(fontSize: 13)),
            );
          }).toList(),
        ),
        const SizedBox(height: 25),
      ],
    );
  }

  Widget _buildAIAnalysis() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'AI Analysis',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Text(
          widget.fossil.aiDescription,
          style: TextStyle(fontSize: 15, height: 1.5, color: Colors.grey[800]),
        ),
        const SizedBox(height: 25),
      ],
    );
  }

  Widget _buildExpertReview() {
    return FutureBuilder<UserProfile>(
      future: _profileService.loadUserProfile(widget.fossil.expertId!),
      builder: (context, expertProfileSnapshot) {
        return FutureBuilder<UserModel?>(
          future: AuthService().getUserData(widget.fossil.expertId!),
          builder: (context, expertUserSnapshot) {
            String expertName = 'Expert';
            Widget expertAvatar;

            if (expertProfileSnapshot.hasData) {
              expertName = expertProfileSnapshot.data!.name;
              if (expertProfileSnapshot.data!.imagePath != null) {
                expertAvatar = CircleAvatar(
                  radius: 20,
                  backgroundImage: NetworkImage(
                    expertProfileSnapshot.data!.imagePath!,
                  ),
                  backgroundColor: AppColors.primary,
                );
              } else {
                expertAvatar = CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    expertName[0].toUpperCase(),
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              }
            } else if (expertUserSnapshot.hasData &&
                expertUserSnapshot.data != null) {
              expertName = expertUserSnapshot.data!.username;
              expertAvatar = CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.primary,
                child: Text(
                  expertName[0].toUpperCase(),
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            } else {
              expertAvatar = const CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.primary,
                child: Icon(Icons.person, size: 20, color: Colors.white),
              );
            }

            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primary, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      expertAvatar,
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  expertName,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.verified,
                                  color: AppColors.primary,
                                  size: 18,
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Expert Review',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (widget.fossil.correctedName != null &&
                      widget.fossil.correctedName != widget.fossil.name) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F7F7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 16, color: Colors.grey[600]),
                          const SizedBox(width: 8),
                          Text(
                            'Corrected: ',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[700],
                            ),
                          ),
                          Expanded(
                            child: Text(
                              widget.fossil.correctedName!,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Text(
                    widget.fossil.expertComments!,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: Colors.grey[800],
                    ),
                  ),
                  if (widget.fossil.reviewedAt != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Reviewed ${DateFormatter.formatDate(widget.fossil.reviewedAt!)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }
}

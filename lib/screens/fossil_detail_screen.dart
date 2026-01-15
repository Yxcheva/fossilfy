import 'package:flutter/material.dart';
import '../models/fossil_model.dart';
import '../services/auth_service.dart';
import '../services/user_profile_service.dart';
import '../models/user_model.dart';
import '../models/user_profile.dart';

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
              GestureDetector(
                onTap: () => setState(() => _isImageExpanded = !_isImageExpanded),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: _isImageExpanded ? 500 : 300,
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() => _currentPage = index);
                    },
                    itemCount: widget.fossil.imageUrls.length,
                    itemBuilder: (context, index) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.network(
                          widget.fossil.imageUrls[index],
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) {
                            return Container(
                              color: Colors.grey[300],
                              child: const Icon(Icons.broken_image, size: 50),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 15),

              if (widget.fossil.imageUrls.length > 1)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    widget.fossil.imageUrls.length,
                    (index) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _currentPage == index ? 20 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _currentPage == index
                            ? const Color(0xFF6CC26D)
                            : Colors.grey[300],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 25),

              Text(
                widget.fossil.correctedName ?? widget.fossil.name,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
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
              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F5E8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${widget.fossil.matchPercent}% AI Match',
                  style: const TextStyle(
                    color: Color(0xFF6FC874),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              FutureBuilder<UserProfile>(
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
                            backgroundImage: NetworkImage(profileSnapshot.data!.imagePath!),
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
              ),
              const SizedBox(height: 25),

              if (widget.fossil.tags.isNotEmpty) ...[
                const Text(
                  'User Identification',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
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
                      child: Text(
                        tag,
                        style: const TextStyle(fontSize: 13),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 25),
              ],

              const Text(
                'AI Analysis',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                widget.fossil.aiDescription,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 25),

              if (widget.fossil.expertComments != null && 
                  widget.fossil.expertComments!.isNotEmpty &&
                  widget.fossil.expertId != null) ...[
                FutureBuilder<UserProfile>(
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
                              backgroundImage: NetworkImage(expertProfileSnapshot.data!.imagePath!),
                              backgroundColor: const Color(0xFF6FC874),
                            );
                          } else {
                            expertAvatar = CircleAvatar(
                              radius: 20,
                              backgroundColor: const Color(0xFF6FC874),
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
                        } else if (expertUserSnapshot.hasData && expertUserSnapshot.data != null) {
                          expertName = expertUserSnapshot.data!.username;
                          expertAvatar = CircleAvatar(
                            radius: 20,
                            backgroundColor: const Color(0xFF6FC874),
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
                            backgroundColor: Color(0xFF6FC874),
                            child: Icon(Icons.person, size: 20, color: Colors.white),
                          );
                        }

                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFF6FC874),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF6FC874).withOpacity(0.1),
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
                                              color: Color(0xFF6FC874),
                                              size: 18,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFE6F5E8),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: const Text(
                                            'Expert Review',
                                            style: TextStyle(
                                              color: Color(0xFF6FC874),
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
                                            color: Color(0xFF6FC874),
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
                                  'Reviewed ${_formatDate(widget.fossil.reviewedAt!)}',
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
                ),
                const SizedBox(height: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) return 'today';
    if (diff.inDays == 1) return 'yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${date.day}/${date.month}/${date.year}';
  }
}

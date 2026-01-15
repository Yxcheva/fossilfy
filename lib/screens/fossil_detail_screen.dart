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
              SizedBox(
                height: 300,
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

              // Fossil name
              Text(
                widget.fossil.correctedName ?? widget.fossil.name,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              // Scientific name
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

              // Location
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
                  widget.fossil.expertComments!.isNotEmpty) ...[
                const Text(
                  'Expert Review',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F3F3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF6FC874),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'Verified',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.verified, color: Color(0xFF6FC874), size: 16),
                          const SizedBox(width: 4),
                          const Text(
                            'Expert',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.fossil.expertComments!,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: Colors.grey[800],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

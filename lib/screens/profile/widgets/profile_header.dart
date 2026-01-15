import 'package:flutter/material.dart';
import '../../../models/user_profile.dart';
import '../../../core/constants/app_colors.dart';

class ProfileHeader extends StatelessWidget {
  final UserProfile? userProfile;
  final bool isLoading;
  final VoidCallback onBackPressed;
  final VoidCallback? onEditPressed;

  const ProfileHeader({
    super.key,
    required this.userProfile,
    required this.isLoading,
    required this.onBackPressed,
    this.onEditPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 210,
          decoration: const BoxDecoration(color: AppColors.primary),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 10, left: 20, right: 20, bottom: 20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: onBackPressed,
                        child: const Icon(Icons.arrow_back, color: Colors.white, size: 32),
                      ),
                      if (onEditPressed != null)
                        GestureDetector(
                          onTap: onEditPressed,
                          child: const Icon(Icons.edit, color: Colors.white, size: 32),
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
                color: userProfile?.imagePath != null ? Colors.white : AppColors.greyDark,
              ),
              child: ClipOval(
                child: isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : userProfile?.imagePath != null
                        ? Image.network(
                            userProfile!.imagePath!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stack) {
                              return const Icon(Icons.person, size: 80, color: Colors.white);
                            },
                          )
                        : const Icon(Icons.person, size: 80, color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

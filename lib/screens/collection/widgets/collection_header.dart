import 'package:flutter/material.dart';
import '../../../models/user_profile.dart';
import '../../../core/constants/app_colors.dart';

class CollectionHeader extends StatelessWidget {
  final VoidCallback onNotificationTap;
  final VoidCallback onProfileTap;
  final UserProfile? userProfile;
  final Widget? badge;

  const CollectionHeader({
    super.key,
    required this.onNotificationTap,
    required this.onProfileTap,
    this.userProfile,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onNotificationTap,
                child: const Icon(Icons.notifications_none, size: 24, color: Colors.black),
              ),
              if (badge != null) ...[
                const SizedBox(width: 12),
                badge!,
              ],
            ],
          ),
          GestureDetector(
            onTap: onProfileTap,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: userProfile?.imagePath != null
                    ? Colors.white
                    : AppColors.greyDark,
              ),
              child: ClipOval(
                child: userProfile?.imagePath != null
                    ? Image.network(
                        userProfile!.imagePath!,
                        fit: BoxFit.cover,
                        key: ValueKey(userProfile!.imagePath),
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
}

import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class ExperienceStars extends StatelessWidget {
  final String experienceLevel;

  const ExperienceStars({
    super.key,
    required this.experienceLevel,
  });

  @override
  Widget build(BuildContext context) {
    int starCount = _getStarCount(experienceLevel);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        5,
        (index) => Icon(
          index < starCount ? Icons.star : Icons.star_border,
          color: AppColors.primary,
          size: 20,
        ),
      ),
    );
  }

  int _getStarCount(String level) {
    switch (level) {
      case 'Beginner':
        return 1;
      case 'Amateur':
        return 2;
      case 'Intermediate':
        return 3;
      case 'Advanced':
        return 4;
      case 'Expert':
        return 5;
      default:
        return 1;
    }
  }
}

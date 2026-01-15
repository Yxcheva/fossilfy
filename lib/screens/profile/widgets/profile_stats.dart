import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class ProfileStats extends StatelessWidget {
  final int findsCount;
  final int reviewsCount;
  final bool isExpert;

  const ProfileStats({
    super.key,
    required this.findsCount,
    required this.reviewsCount,
    required this.isExpert,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildStatColumn(findsCount.toString(), 'Finds'),
        if (isExpert) ...[
          const SizedBox(width: 40),
          _buildStatColumn(reviewsCount.toString(), 'Reviews'),
        ],
      ],
    );
  }

  Widget _buildStatColumn(String count, String label) {
    return Column(
      children: [
        Text(
          count,
          style: const TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

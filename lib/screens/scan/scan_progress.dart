import 'package:flutter/material.dart';

class ScanProgress extends StatelessWidget {
  final int currentStep;
  final int totalSteps = 5;

  const ScanProgress({super.key, required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 40.0),
      child: Row(
        children: List.generate(totalSteps, (index) {
          return Expanded(
            child: Container(
              height: 5,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: index < currentStep ? const Color(0xFF6CC26D) : Colors.grey[300],
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          );
        }),
      ),
    );
  }
}
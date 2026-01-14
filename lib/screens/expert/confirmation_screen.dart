import 'package:flutter/material.dart';
import '../../models/fossil_model.dart';
import 'widgets/common_widgets.dart';

class ConfirmationScreen extends StatelessWidget {
  final FossilModel fossil;
  const ConfirmationScreen({super.key, required this.fossil});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            children: [
              Row(
                children: [
                  const Spacer(),
                  CircleIconButton(
                    icon: Icons.close,
                    onTap: () => Navigator.of(context).popUntil((route) => route.isFirst),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: AspectRatio(
                  aspectRatio: 16 / 11,
                  child: Image.network(
                    fossil.imageUrls.first,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey[300],
                      child: const Icon(Icons.broken_image, size: 50),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'You successfully reviewed a\nfossil!',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Back to Home',
                onTap: () => Navigator.of(context).popUntil((route) => route.isFirst),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

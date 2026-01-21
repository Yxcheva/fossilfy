import 'dart:async';
import 'package:flutter/material.dart';
import 'scan_progress.dart';
import 'final_confirmation_screen.dart';

class AnalysisScreen extends StatefulWidget {
  final Map<String, String> userAnswers;

  const AnalysisScreen({super.key, required this.userAnswers});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  bool _isLoading = true;
  
  // Reference image from Firebase Storage
  final String referenceImageUrl = 'https://firebasestorage.googleapis.com/v0/b/fossilfy-adf61.firebasestorage.app/o/reference_images%2Frare-fossil-shark-tooth-from-the-upper-eocene-of-morocco-north-africa-sku-v4297-otodus-carcharocles-cf-sokolovi-p7142-20757_zoom-2.jpg?alt=media&token=0b749e17-1f3f-49b6-8bbb-ca14d649ffae';

  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("AI Analysis", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          const ScanProgress(currentStep: 4),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: Color(0xFF6CC26D)),
                        SizedBox(height: 20),
                        Text("AI is analyzing your images..."),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Text("Likely Match", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 20),
                        
                        // IMAGE WITH PROPER ASPECT RATIO
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: double.infinity,
                            constraints: BoxConstraints(
                              maxHeight: MediaQuery.of(context).size.height * 0.35,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey[300]!, width: 2),
                            ),
                            child: Image.network(
                              referenceImageUrl,
                              fit: BoxFit.contain,
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(60),
                                    child: CircularProgressIndicator(
                                      value: loadingProgress.expectedTotalBytes != null
                                          ? loadingProgress.cumulativeBytesLoaded / 
                                            loadingProgress.expectedTotalBytes!
                                          : null,
                                      color: const Color(0xFF6CC26D),
                                    ),
                                  ),
                                );
                              },
                              errorBuilder: (context, error, stackTrace) {
                                return _buildPlaceholder();
                              },
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 20),
                        const Text("Shark Tooth", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                        const Text(
                          "(Carcharhinus spp.)",
                          style: TextStyle(fontSize: 18, fontStyle: FontStyle.italic, color: Colors.grey),
                        ),
                        const SizedBox(height: 20),
                        const Text("82%", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                        const Text("Confidence", style: TextStyle(color: Colors.grey)),
                        const SizedBox(height: 20),
                        const Text("1–3 million years old", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        const Text("Estimated Age", style: TextStyle(color: Colors.grey)),
                        const SizedBox(height: 30),
                        const Text(
                          "Shark teeth are common fossils found along Dutch beaches. They are usually triangular, dark-colored, and have a smooth enamel surface.",
                          textAlign: TextAlign.justify,
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: !_isLoading
          ? FloatingActionButton(
              backgroundColor: const Color(0xFF6CC26D),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FinalConfirmationScreen(userAnswers: widget.userAnswers),
                ),
              ),
              child: const Icon(Icons.arrow_forward, color: Colors.white),
            )
          : null,
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      padding: const EdgeInsets.all(40),
      color: Colors.grey[200],
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image_outlined, size: 60, color: Colors.grey[400]),
          const SizedBox(height: 12),
          Text(
            "Shark Tooth Reference",
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Image failed to load",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

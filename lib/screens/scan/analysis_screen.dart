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
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            'https://upload.wikimedia.org/wikipedia/commons/thumb/9/9e/Carcharodon_carcharias_teeth.jpg/800px-Carcharodon_carcharias_teeth.jpg',
                            height: 200,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 200,
                                width: double.infinity,
                                color: Colors.grey[300],
                                alignment: Alignment.center,
                                child: const Text("Shark Tooth Reference Image"),
                              );
                            },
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
}

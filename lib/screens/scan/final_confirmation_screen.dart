import 'dart:io';
import 'package:flutter/material.dart';
import 'scan_data.dart';
import 'scan_progress.dart';

class FinalConfirmationScreen extends StatelessWidget {
  const FinalConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sent to Expert", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white, elevation: 0, iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          const ScanProgress(currentStep: 5),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text("Your find has been sent for expert verification!", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                  const SizedBox(height: 30),
                  Container(
                    height: 200, width: 200,
                    decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(20)),
                    child: takenPhotos.isNotEmpty
                        ? ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.file(File(takenPhotos.first.path), fit: BoxFit.cover))
                        : const Center(child: Text("Your Image")),
                  ),
                  const SizedBox(height: 40),
                  const ExpansionTile(
                    title: Text("View AI Prediction"),
                    children: [Padding(padding: EdgeInsets.all(16.0), child: Text("The AI has identified this as a Shark Tooth with 82% confidence."))],
                  ),
                  const ExpansionTile(
                    title: Text("What Next?"),
                    children: [Padding(padding: EdgeInsets.all(16.0), child: Text("An expert paleontologist will review your find and confirm the identification."))],
                  ),
                  const ExpansionTile(
                    title: Text("When will it be verified?"),
                    children: [Padding(padding: EdgeInsets.all(16.0), child: Text("Verification typically takes 2-3 business days."))],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF6CC26D),
        onPressed: () {
          takenPhotos.clear();
          Navigator.popUntil(context, (route) => route.isFirst);
        },
        child: const Icon(Icons.arrow_forward, color: Colors.white),
      ),
    );
  }
}
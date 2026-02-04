import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/storage_service.dart';
import '../../services/firestore_service.dart';
import '../../models/fossil_model.dart';
import 'scan_data.dart';
import 'scan_progress.dart';

class FinalConfirmationScreen extends StatefulWidget {
  final Map<String, String> userAnswers;

  const FinalConfirmationScreen({
    super.key,
    required this.userAnswers,
  });

  @override
  State<FinalConfirmationScreen> createState() => _FinalConfirmationScreenState();
}

class _FinalConfirmationScreenState extends State<FinalConfirmationScreen> {
  bool _isSubmitting = false;
  bool _submitted = false;
  String? _error;

  // Reference image URL
  static const String _referenceImageUrl = 
    'https://firebasestorage.googleapis.com/v0/b/fossilfy-adf61.firebasestorage.app/o/reference_images%2Fclose-up-of-eindhoven-netherlands-map-with-red-pin-travel-concept-GDAW1E.jpg?alt=media&token=7b7c105f-7603-415a-9570-8c303a244377';

  List<String> _extractTags() {
    List<String> tags = [];
    
    widget.userAnswers.forEach((question, answer) {
      if (answer.isNotEmpty && 
          answer != 'The map is correct' && 
          !question.toLowerCase().contains('what do you think')) {
        tags.add(answer);
      }
    });
    
    return tags;
  }

  String _getUserFossilName() {
    for (var entry in widget.userAnswers.entries) {
      if (entry.key.toLowerCase().contains('what do you think')) {
        return entry.value.trim();
      }
    }
    return 'Unknown Fossil';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Review & Submit", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          const ScanProgress(currentStep: 5),
          Expanded(
            child: _isSubmitting
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: Color(0xFF6CC26D)),
                        SizedBox(height: 20),
                        Text('Uploading your find...'),
                      ],
                    ),
                  )
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error, color: Colors.red, size: 60),
                            const SizedBox(height: 20),
                            Text('Error: $_error'),
                            const SizedBox(height: 20),
                            ElevatedButton(
                              onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                              child: const Text('Go Back'),
                            ),
                          ],
                        ),
                      )
                    : _submitted
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.check_circle, color: Color(0xFF6CC26D), size: 80),
                                const SizedBox(height: 20),
                                const Text(
                                  'Your find has been submitted!',
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 10),
                                const Text('An expert will review it soon.'),
                                const SizedBox(height: 30),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF6CC26D),
                                  ),
                                  onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                                  child: const Text('Back to Collection'),
                                ),
                              ],
                            ),
                          )
                        : SingleChildScrollView(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Your Photos',
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 15),
                                SizedBox(
                                  height: 120,
                                  child: ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: takenPhotos.length,
                                    itemBuilder: (context, index) {
                                      return Container(
                                        margin: const EdgeInsets.only(right: 10),
                                        width: 120,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: Colors.grey[300]!),
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(12),
                                          child: Image.file(
                                            File(takenPhotos[index].path),
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(height: 30),
                                const Text(
                                  'Location Reference',
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 15),
                                Container(
                                  height: 200,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.grey[300]!),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.network(
                                      _referenceImageUrl,
                                      fit: BoxFit.cover,
                                      loadingBuilder: (context, child, loadingProgress) {
                                        if (loadingProgress == null) return child;
                                        return Center(
                                          child: CircularProgressIndicator(
                                            value: loadingProgress.expectedTotalBytes != null
                                                ? loadingProgress.cumulativeBytesLoaded /
                                                    loadingProgress.expectedTotalBytes!
                                                : null,
                                            color: const Color(0xFF6CC26D),
                                          ),
                                        );
                                      },
                                      errorBuilder: (context, error, stackTrace) {
                                        return Center(
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Icon(Icons.map, size: 50, color: Colors.grey[400]),
                                              const SizedBox(height: 8),
                                              Text(
                                                'Map unavailable',
                                                style: TextStyle(color: Colors.grey[600]),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 30),
                                const Text(
                                  'Your Identification',
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 15),
                                Container(
                                  padding: const EdgeInsets.all(15),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE6F5E8),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(Icons.person, color: Color(0xFF6FC874)),
                                          const SizedBox(width: 8),
                                          const Text(
                                            'Your Guess:',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        _getUserFossilName(),
                                        style: const TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 20),
                                const Text(
                                  'Your Answers',
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 15),
                                ...widget.userAnswers.entries.where((entry) => 
                                  !entry.key.toLowerCase().contains('what do you think')
                                ).map((entry) {
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 15),
                                    padding: const EdgeInsets.all(15),
                                    decoration: BoxDecoration(
                                      color: Colors.grey[100],
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          entry.key,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          entry.value,
                                          style: TextStyle(
                                            color: Colors.grey[700],
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                                const SizedBox(height: 30),
                                const Text(
                                  'AI Analysis',
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 15),
                                Container(
                                  padding: const EdgeInsets.all(15),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE6F5E8),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Shark Tooth',
                                        style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const Text(
                                        '(Carcharhinus spp.)',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontStyle: FontStyle.italic,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF6FC874),
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            child: const Text(
                                              '82% Match',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      const Text(
                                        'Shark teeth are common fossils found along Dutch beaches. They are usually triangular, dark-colored, and have a smooth enamel surface.',
                                        style: TextStyle(fontSize: 14, height: 1.5),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 30),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: _submitFossil,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF6CC26D),
                                      padding: const EdgeInsets.symmetric(vertical: 15),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const Text(
                                      'Submit for Expert Review',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitFossil() async {
    setState(() => _isSubmitting = true);

    try {
      User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) throw 'Not logged in';

      if (takenPhotos.isEmpty) throw 'No photos to submit';

      String fossilId = DateTime.now().millisecondsSinceEpoch.toString();

      List<String> imageUrls = await StorageService().uploadFossilImages(
        userId: currentUser.uid,
        fossilId: fossilId,
        images: takenPhotos,
      );

      List<String> userTags = _extractTags();
      String userFossilName = _getUserFossilName();

      FossilModel fossil = FossilModel(
        id: fossilId,
        name: userFossilName,
        scientificName: 'Carcharhinus spp.',
        location: 'Zandvoort Beach, NL',
        imageUrls: imageUrls,
        submittedBy: currentUser.uid,
        submittedAt: DateTime.now(),
        status: 'pending',
        aiDescription: 'Shark teeth are common fossils found along Dutch beaches. '
            'They are usually triangular, dark-colored, and have a smooth enamel surface.',
        matchPercent: 82,
        tags: userTags,
        userAnswers: widget.userAnswers,
      );

      await FirestoreService().submitFossil(fossil);

      setState(() {
        _isSubmitting = false;
        _submitted = true;
      });

      takenPhotos.clear();
    } catch (e) {
      setState(() {
        _isSubmitting = false;
        _error = e.toString();
      });
    }
  }
}

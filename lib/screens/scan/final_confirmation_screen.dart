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

  @override
  void initState() {
    super.initState();
    _submitFossil();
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

      FossilModel fossil = FossilModel(
        id: fossilId,
        name: 'Shark Tooth', 
        scientificName: 'Carcharhinus spp.',
        location: 'Zandvoort Beach, NL', 
        imageUrls: imageUrls,
        submittedBy: currentUser.uid,
        submittedAt: DateTime.now(),
        status: 'pending',
        aiDescription: 'Shark teeth are common fossils found along Dutch beaches. '
            'They are usually triangular, dark-colored, and have a smooth enamel surface.',
        matchPercent: 82, 
        tags: ['Triangular', 'Smooth', 'Dark Grey'],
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Submission", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          const ScanProgress(currentStep: 5),
          Expanded(
            child: Center(
              child: _isSubmitting
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        CircularProgressIndicator(color: Color(0xFF6CC26D)),
                        SizedBox(height: 20),
                        Text('Uploading your find...'),
                      ],
                    )
                  : _error != null
                      ? Column(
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
                        )
                      : Column(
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
            ),
          ),
        ],
      ),
    );
  }
}
import 'dart:io';
import 'package:flutter/material.dart';
import 'scan_data.dart';
import 'scan_progress.dart';
import 'chatbot_screen.dart';

class PhotoGalleryScreen extends StatefulWidget {
  const PhotoGalleryScreen({super.key});

  @override
  State<PhotoGalleryScreen> createState() => _PhotoGalleryScreenState();
}

class _PhotoGalleryScreenState extends State<PhotoGalleryScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Photos Taken", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          const ScanProgress(currentStep: 2),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10,
              ),
              itemCount: takenPhotos.length,
              itemBuilder: (context, index) {
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(File(takenPhotos[index].path), fit: BoxFit.cover),
                    Positioned(
                      top: 5, right: 5,
                      child: GestureDetector(
                        onTap: () => setState(() => takenPhotos.removeAt(index)),
                        child: const CircleAvatar(
                          radius: 12, backgroundColor: Colors.black54,
                          child: Icon(Icons.close, size: 16, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF6CC26D),
        onPressed: () {
          if (takenPhotos.isNotEmpty) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const ChatbotScreen()));
          }
        },
        child: const Icon(Icons.arrow_forward, color: Colors.white),
      ),
    );
  }
}
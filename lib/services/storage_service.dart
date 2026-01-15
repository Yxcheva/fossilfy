import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<List<String>> uploadFossilImages({
    required String userId,
    required String fossilId,
    required List<XFile> images,
  }) async {
    List<String> downloadUrls = [];

    try {
      for (int i = 0; i < images.length; i++) {
        String fileName = 'image_$i.jpg';
        String path = 'fossils/$userId/$fossilId/$fileName';

        File file = File(images[i].path);
        UploadTask uploadTask = _storage.ref(path).putFile(file);

        TaskSnapshot snapshot = await uploadTask;
        String downloadUrl = await snapshot.ref.getDownloadURL();
        downloadUrls.add(downloadUrl);
      }

      return downloadUrls;
    } catch (e) {
      throw 'Failed to upload images';
    }
  }

  Future<String> uploadProfilePicture({
    required String userId,
    required File imageFile,
  }) async {
    try {
      String path = 'profile_pictures/$userId/profile.jpg';
      UploadTask uploadTask = _storage.ref(path).putFile(imageFile);
      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw 'Failed to upload profile picture';
    }
  }

  Future<void> deleteProfilePicture(String userId) async {
    try {
      String path = 'profile_pictures/$userId/profile.jpg';
      await _storage.ref(path).delete();
    } catch (e) {
    }
  }

  Future<void> deleteFossilImages({
    required String userId,
    required String fossilId,
  }) async {
    try {
      String path = 'fossils/$userId/$fossilId';
      await _storage.ref(path).listAll().then((result) async {
        for (var ref in result.items) {
          await ref.delete();
        }
      });
    } catch (e) {
    }
  }
}

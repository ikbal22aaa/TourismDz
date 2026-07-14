import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class StorageService {
  static final StorageService instance = StorageService._init();
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  StorageService._init();

  Future<XFile?> pickImage() async {
    return await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1024, maxHeight: 1024);
  }

  Future<String?> uploadImage(String path, String fileName) async {
    try {
      final ref = _storage.ref().child('uploads/$fileName');
      final uploadTask = await ref.putFile(File(path));
      return await uploadTask.ref.getDownloadURL();
    } catch (_) {
      return null;
    }
  }

  Future<List<String>> uploadMultipleImages(List<XFile> images, String folder) async {
    List<String> urls = [];
    for (int i = 0; i < images.length; i++) {
      final fileName = '$folder/${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
      final url = await uploadImage(images[i].path, fileName);
      if (url != null) urls.add(url);
    }
    return urls;
  }
}

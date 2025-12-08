// to upload image
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:http/http.dart' as http;

// class ImageGallery extends StatefulWidget {
//   @override
//   _ImageGalleryState createState() => _ImageGalleryState();
// }

// class _ImageGalleryState extends State<ImageGallery> {
//   final ImagePicker _picker = ImagePicker();
//   List<File> _localImages = [];

//   @override
//   void initState() {
//     super.initState();
//     FirebaseMessaging.instance.subscribeToTopic('allUsers');

//     FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//       final String? imageUrl = message.data['imageUrl'];
//       if (imageUrl != null) {
//         _saveImageLocally(imageUrl);
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text('📸 New image added!')));
//       }
//     });
//   }

//   Future<void> uploadImage() async {
//     final XFile? pickedFile = await _picker.pickImage(
//       source: ImageSource.gallery,
//     );
//     if (pickedFile == null) return;

//     File file = File(pickedFile.path);
//     String fileName = DateTime.now().millisecondsSinceEpoch.toString();
//     final storageRef = FirebaseStorage.instance.ref().child(
//       'images/$fileName.jpg',
//     );

//     await storageRef.putFile(file);
//     final downloadUrl = await storageRef.getDownloadURL();

//     await FirebaseFirestore.instance.collection('images').add({
//       'url': downloadUrl,
//       'timestamp': FieldValue.serverTimestamp(),
//     });

//     ScaffoldMessenger.of(
//       context,
//     ).showSnackBar(SnackBar(content: Text('✅ Image uploaded successfully!')));
//   }

//   Future<void> _saveImageLocally(String imageUrl) async {
//     try {
//       final response = await http.get(Uri.parse(imageUrl));
//       final directory = await getApplicationDocumentsDirectory();
//       final fileName = imageUrl.split('/').last.split('?').first;
//       final file = File('${directory.path}/$fileName');

//       await file.writeAsBytes(response.bodyBytes);
//       setState(() {
//         _localImages.add(file);
//       });
//     } catch (e) {
//       print("Error saving image locally: $e");
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("📷 Image Gallery"),
//         actions: [IconButton(icon: Icon(Icons.upload), onPressed: uploadImage)],
//       ),
//       body: StreamBuilder<QuerySnapshot>(
//         stream:
//             FirebaseFirestore.instance
//                 .collection('images')
//                 .orderBy('timestamp', descending: true)
//                 .snapshots(),
//         builder: (context, snapshot) {
//           if (!snapshot.hasData)
//             return Center(child: CircularProgressIndicator());

//           final docs = snapshot.data!.docs;
//           final firestoreImages =
//               docs.map((doc) => doc['url'] as String).toList();

//           return ListView(
//             children: [
//               ...firestoreImages.map((url) => Image.network(url)).toList(),
//               ..._localImages.map((file) => Image.file(file)).toList(),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

class UploadImageAdvanced extends StatefulWidget {
  const UploadImageAdvanced({super.key});

  @override
  State<UploadImageAdvanced> createState() => _UploadImageAdvancedState();
}

class _UploadImageAdvancedState extends State<UploadImageAdvanced> {
  File? _imageFile;
  double _progress = 0.0;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _imageFile = File(picked.path));
    }
  }

  Future<void> _uploadImage() async {
    if (_imageFile == null) return;

    final fileName = 'images/${DateTime.now().millisecondsSinceEpoch}.jpg';
    final storageRef = FirebaseStorage.instance.ref().child(fileName);

    final uploadTask = storageRef.putFile(_imageFile!);

    uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
      setState(() {
        _progress = snapshot.bytesTransferred / snapshot.totalBytes;
      });
    });

    try {
      final snapshot = await uploadTask;
      final url = await snapshot.ref.getDownloadURL();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('تم رفع الصورة بنجاح!')));
      print('Download URL: $url');
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('فشل الرفع: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUploading = _progress > 0 && _progress < 1;

    return Scaffold(
      appBar: AppBar(title: const Text("رفع صورة بواجهة جذابة")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child:
                      _imageFile != null
                          ? ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Image.file(_imageFile!, fit: BoxFit.cover),
                          )
                          : Container(
                            key: const ValueKey("placeholder"),
                            height: 250,
                            width: 250,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: Colors.teal[50],
                            ),
                            child: const Icon(
                              Icons.image,
                              size: 100,
                              color: Colors.teal,
                            ),
                          ),
                ),
              ),
            ),
            if (isUploading)
              LinearPercentIndicator(
                lineHeight: 10.0,
                percent: _progress,
                backgroundColor: Colors.grey[300],
                progressColor: Colors.teal,
                animation: true,
              ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.photo),
                  label: const Text("اختر صورة"),
                  onPressed: _pickImage,
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.upload),
                  label: const Text("ارفع"),
                  onPressed: _uploadImage,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

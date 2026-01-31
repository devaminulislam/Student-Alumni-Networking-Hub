import 'dart:io';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileService {
  final cloudinary = CloudinaryPublic(
    "dc91ptx1l",
    "flutter_upload",
    cache: false,
  );

  Future<String> uploadProfilePic(File file) async {
    try {
      CloudinaryResponse uploadResult = await cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          file.path,
          folder: "profile_pictures",
          resourceType: CloudinaryResourceType.Image,
        ),
      );
      return uploadResult.secureUrl;
    } catch (e) {
      throw Exception("Cloudinary upload failed: $e");
    }
  }

  // Fetch user profile
  Future<Map<String, dynamic>?> getProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    final studentDoc = await FirebaseFirestore.instance
        .collection("students")
        .doc(user.uid)
        .get();

    if (studentDoc.exists) return studentDoc.data();

    final alumniDoc = await FirebaseFirestore.instance
        .collection("alumni")
        .doc(user.uid)
        .get();

    if (alumniDoc.exists) return alumniDoc.data();

    return null;
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final studentDoc = await FirebaseFirestore.instance
        .collection("students")
        .doc(user.uid)
        .get();
    if (studentDoc.exists) {
      await studentDoc.reference.update(data);
      return;
    }

    final alumniDoc = await FirebaseFirestore.instance
        .collection("alumni")
        .doc(user.uid)
        .get();
    if (alumniDoc.exists) {
      await alumniDoc.reference.update(data);
    }
  }
}

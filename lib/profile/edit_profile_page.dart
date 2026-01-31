import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloudinary_public/cloudinary_public.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  bool isLoading = true;
  Map<String, dynamic>? userData;
  File? selectedImage;

  late TextEditingController nameController;
  late TextEditingController mobileController;
  late TextEditingController instituteController;
  late TextEditingController departmentController;
  late TextEditingController genderController;
  late TextEditingController expertiseController;
  late TextEditingController companyController;
  late TextEditingController experienceController;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final cloudinary = CloudinaryPublic(
    "dc91ptx1l",
    "flutter_upload",
    cache: false,
  );

  @override
  void initState() {
    super.initState();
    fetchUserData();
  }

  Future<void> fetchUserData() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (!doc.exists) return;

    userData = doc.data();
    nameController = TextEditingController(text: userData!['name']);
    mobileController = TextEditingController(text: userData!['mobile']);
    instituteController = TextEditingController(text: userData!['institute']);
    departmentController = TextEditingController(text: userData!['department']);
    genderController = TextEditingController(text: userData!['gender']);
    expertiseController = TextEditingController(
      text: userData!['expertise'] ?? '',
    );
    companyController = TextEditingController(text: userData!['company'] ?? '');
    experienceController = TextEditingController(
      text: userData!['experience'] ?? '',
    );

    setState(() => isLoading = false);
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (pickedFile != null) {
      setState(() => selectedImage = File(pickedFile.path));
    }
  }

  Future<String?> uploadImage(File file) async {
    try {
      CloudinaryResponse res = await cloudinary.uploadFile(
        CloudinaryFile.fromFile(file.path, folder: "profile_pictures"),
      );
      return res.secureUrl;
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Image upload failed: $e")));
      return null;
    }
  }

  Future<void> saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => isLoading = true);

    String? photoUrl = userData!['photoUrl'];
    if (selectedImage != null) {
      final uploadedUrl = await uploadImage(selectedImage!);
      if (uploadedUrl != null) photoUrl = uploadedUrl;
    }

    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore.collection('users').doc(user.uid).update({
      'name': nameController.text.trim(),
      'mobile': mobileController.text.trim(),
      'institute': instituteController.text.trim(),
      'department': departmentController.text.trim(),
      'gender': genderController.text.trim(),
      'expertise': expertiseController.text.trim(),
      'company': companyController.text.trim(),
      'experience': experienceController.text.trim(),
      'photoUrl': photoUrl,
    });

    setState(() => isLoading = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Profile updated!')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final userType = userData!['userType'];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Edit Profile",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.blueAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 55,
                    backgroundImage: selectedImage != null
                        ? FileImage(selectedImage!)
                        : (userData!['photoUrl'] != null
                                  ? NetworkImage(userData!['photoUrl'])
                                  : const AssetImage(
                                      "assets/images/profile.png",
                                    ))
                              as ImageProvider,
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.camera_alt,
                      color: Colors.blueAccent,
                    ),
                    onPressed: pickImage,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              textField("Name", nameController),
              textField("Mobile", mobileController),
              textField("Institute", instituteController),
              textField("Department", departmentController),
              textField("Gender", genderController),
              if (userType == 'Alumni') ...[
                textField("Expertise", expertiseController),
                textField("Company", companyController),
                textField("Experience", experienceController),
              ],
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: saveProfile,
                child: const Text("Save Changes"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget textField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        validator: (value) =>
            value == null || value.isEmpty ? "$label cannot be empty" : null,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}

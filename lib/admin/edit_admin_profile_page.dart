import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class EditAdminProfilePage extends StatefulWidget {
  final Map<String, dynamic> adminData;
  const EditAdminProfilePage({super.key, required this.adminData});

  @override
  State<EditAdminProfilePage> createState() => _EditAdminProfilePageState();
}

class _EditAdminProfilePageState extends State<EditAdminProfilePage> {
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController mobileCtrl = TextEditingController();
  final TextEditingController instituteCtrl = TextEditingController();
  final TextEditingController departmentCtrl = TextEditingController();
  String gender = "Male";

  File? imageFile;
  bool updating = false;

  @override
  void initState() {
    super.initState();
    nameCtrl.text = widget.adminData["name"] ?? "";
    mobileCtrl.text = widget.adminData["mobile"] ?? "";
    instituteCtrl.text = widget.adminData["institute"] ?? "";
    departmentCtrl.text = widget.adminData["department"] ?? "";
    gender = widget.adminData["gender"] ?? "Male";
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    mobileCtrl.dispose();
    instituteCtrl.dispose();
    departmentCtrl.dispose();
    super.dispose();
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => imageFile = File(picked.path));
    }
  }

  Future<String?> uploadToCloudinary(File file) async {
    const cloudName = "dc91ptx1l";
    const uploadPreset = "flutter_upload";

    final url = "https://api.cloudinary.com/v1_1/$cloudName/image/upload";

    final request = http.MultipartRequest('POST', Uri.parse(url));
    request.files.add(await http.MultipartFile.fromPath('file', file.path));
    request.fields['upload_preset'] = uploadPreset;

    final response = await request.send();
    final resBody = await response.stream.bytesToString();
    final data = jsonDecode(resBody);

    if (response.statusCode == 200) {
      return data['secure_url'];
    } else {
      throw Exception("Cloudinary upload failed: ${data['error']}");
    }
  }

  Future<void> updateProfile() async {
    if (nameCtrl.text.trim().isEmpty || mobileCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Name and Mobile cannot be empty")),
      );
      return;
    }

    setState(() => updating = true);

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("User not logged in")));
      setState(() => updating = false);
      return;
    }

    try {
      String? imageUrl = widget.adminData['profileImage'];
      if (imageFile != null) {
        imageUrl = await uploadToCloudinary(imageFile!);
      }

      await FirebaseFirestore.instance
          .collection("admin")
          .doc(user.uid)
          .update({
            "name": nameCtrl.text.trim(),
            "mobile": mobileCtrl.text.trim(),
            "institute": instituteCtrl.text.trim(),
            "department": departmentCtrl.text.trim(),
            "gender": gender,
            "profileImage": imageUrl ?? "",
          });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully!")),
      );
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }

    setState(() => updating = false);
  }

  @override
  Widget build(BuildContext context) {
    ImageProvider profileImage;
    if (imageFile != null) {
      profileImage = FileImage(imageFile!);
    } else if (widget.adminData['profileImage'] != null &&
        widget.adminData['profileImage'] != "") {
      profileImage = NetworkImage(widget.adminData['profileImage']);
    } else {
      profileImage = const AssetImage("assets/images/profile.png");
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Edit Admin Profile")),
      body: updating
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: pickImage,
                    child: CircleAvatar(
                      radius: 50,
                      backgroundImage: profileImage,
                    ),
                  ),
                  const SizedBox(height: 20),
                  buildField("Name", nameCtrl),
                  buildField("Mobile", mobileCtrl),
                  buildField("Institute", instituteCtrl),
                  buildField("Department", departmentCtrl),
                  buildGenderDropdown(),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: updateProfile,
                    child: const Text("Save Changes"),
                  ),
                ],
              ),
            ),
    );
  }

  Widget buildField(String label, TextEditingController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget buildGenderDropdown() {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButton<String>(
        value: gender,
        isExpanded: true,
        underline: const SizedBox(),
        items: const [
          DropdownMenuItem(value: "Male", child: Text("Male")),
          DropdownMenuItem(value: "Female", child: Text("Female")),
          DropdownMenuItem(value: "Other", child: Text("Other")),
        ],
        onChanged: (val) {
          if (val != null) setState(() => gender = val);
        },
      ),
    );
  }
}

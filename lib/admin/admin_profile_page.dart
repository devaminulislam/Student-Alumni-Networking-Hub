import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'edit_admin_profile_page.dart';

class AdminProfilePage extends StatefulWidget {
  const AdminProfilePage({super.key});

  @override
  State<AdminProfilePage> createState() => _AdminProfilePageState();
}

class _AdminProfilePageState extends State<AdminProfilePage> {
  bool isLoading = true;
  String? errorMessage;
  Map<String, dynamic>? adminData;

  @override
  void initState() {
    super.initState();
    fetchAdminProfile();
  }

  Future<void> fetchAdminProfile() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        setState(() {
          errorMessage = "No logged-in admin found";
          isLoading = false;
        });
        return;
      }

      final uid = user.uid;

      final docSnap = await FirebaseFirestore.instance
          .collection("admin")
          .doc(uid)
          .get();

      if (docSnap.exists) {
        adminData = docSnap.data();
      } else {
        errorMessage = "Admin profile not found";
      }
    } catch (e) {
      errorMessage = "Error loading profile: $e";
    }

    setState(() => isLoading = false);
  }

  Future<void> deleteProfile() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Profile"),
        content: const Text("Are you sure you want to delete your profile?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance
            .collection("admin")
            .doc(user.uid)
            .delete();

        await user.delete();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profile deleted successfully!")),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final profileImage =
        (adminData != null &&
            adminData!['profileImage'] != null &&
            adminData!['profileImage'] != "")
        ? NetworkImage(adminData!['profileImage'])
        : const AssetImage("assets/images/profile.png") as ImageProvider;

    return Scaffold(
      appBar: AppBar(title: const Text("Admin Profile")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(
              child: Text(
                errorMessage!,
                style: const TextStyle(color: Colors.red, fontSize: 18),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  CircleAvatar(radius: 50, backgroundImage: profileImage),
                  const SizedBox(height: 20),
                  buildTile("Name", adminData!['name']),
                  buildTile("Email", adminData!['email']),
                  buildTile("Mobile", adminData!['mobile']),
                  buildTile("Institute", adminData!['institute']),
                  buildTile("Department", adminData!['department']),
                  buildTile("Gender", adminData!['gender']),
                  buildTile("User Type", adminData!['userType']),
                ],
              ),
            ),
      floatingActionButton: adminData == null
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FloatingActionButton(
                  heroTag: "edit",
                  child: const Icon(Icons.edit),
                  onPressed: () async {
                    final updated = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            EditAdminProfilePage(adminData: adminData!),
                      ),
                    );

                    if (updated == true) {
                      fetchAdminProfile();
                    }
                  },
                ),
                const SizedBox(height: 10),
                FloatingActionButton(
                  heroTag: "delete",
                  backgroundColor: Colors.red,
                  child: const Icon(Icons.delete),
                  onPressed: deleteProfile,
                ),
              ],
            ),
    );
  }

  Widget buildTile(String title, String? value) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text(
            "$title: ",
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          Expanded(
            child: Text(value ?? "N/A", style: const TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }
}

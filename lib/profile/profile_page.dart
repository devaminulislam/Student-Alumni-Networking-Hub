import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'edit_profile_page.dart';

class ProfilePage extends StatelessWidget {
  final String? profileUid;

  const ProfilePage({super.key, this.profileUid});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return const Scaffold(body: Center(child: Text("User not logged in")));
    }

    final uidToShow = profileUid ?? currentUser.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blueAccent,
        actions: [
          if (currentUser.uid == uidToShow)
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EditProfilePage()),
                );
              },
            ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: fetchUserData(uidToShow),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text("No user data found"));
          }

          final userData = snapshot.data!;
          final userType = userData['userType'];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 55,
                  backgroundImage: userData['photoUrl'] != null
                      ? NetworkImage(userData['photoUrl'])
                      : const AssetImage("assets/images/profile.png")
                            as ImageProvider,
                ),
                const SizedBox(height: 20),
                profileTile("Name", userData['name']),
                profileTile("Email", userData['email']),
                profileTile("Mobile", userData['mobile']),
                profileTile("Institute", userData['institute']),
                profileTile("Department", userData['department']),
                profileTile("Gender", userData['gender']),
                profileTile("User Type", userType),
                if (userType == 'Alumni') ...[
                  profileTile("Expertise", userData['expertise'] ?? "-"),
                  profileTile("Company", userData['company'] ?? "-"),
                  profileTile("Experience", userData['experience'] ?? "-"),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Future<Map<String, dynamic>?> fetchUserData(String uid) async {
    // Check students first
    final studentDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();
    if (studentDoc.exists) return studentDoc.data();

    // Check alumni next
    final alumniDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();
    if (alumniDoc.exists) return alumniDoc.data();

    return null;
  }

  Widget profileTile(String title, dynamic value) {
    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text(
            "$title: ",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              value?.toString() ?? "",
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}

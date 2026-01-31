import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AlumniProfilePage extends StatelessWidget {
  final String uid;

  const AlumniProfilePage({
    super.key,
    required this.uid,
    required Map<String, dynamic> alumniData,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final alumniData = snapshot.data!.data() as Map<String, dynamic>;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              alumniData["name"] ?? "Alumni Profile",
              style: const TextStyle(color: Colors.white),
            ),
            flexibleSpace: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF2193b0), Color(0xFF6dd5ed)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),

          body: SingleChildScrollView(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFFFFFF), Color(0xFFe0f7fa)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6dd5ed), Color(0xFF2193b0)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.white,
                          backgroundImage:
                              alumniData["photoUrl"] != null &&
                                  alumniData["photoUrl"].toString().isNotEmpty
                              ? NetworkImage(alumniData["photoUrl"])
                              : null,
                          child:
                              alumniData["photoUrl"] == null ||
                                  alumniData["photoUrl"].toString().isEmpty
                              ? const Icon(
                                  Icons.person,
                                  size: 40,
                                  color: Color(0xFF2193b0),
                                )
                              : null,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            alumniData["name"] ?? "No Name",
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  Card(
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          infoTile("Email", alumniData["email"]),
                          divider(),
                          infoTile("Phone", alumniData["mobile"]),
                          divider(),
                          infoTile("Institute", alumniData["institute"]),
                          divider(),
                          infoTile("Department", alumniData["department"]),
                          divider(),
                          infoTile("Gender", alumniData["gender"]),
                          divider(),
                          infoTile("Company", alumniData["company"]),
                          divider(),
                          infoTile("Expertise", alumniData["expertise"]),
                          divider(),
                          infoTile("Experience", alumniData["experience"]),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget infoTile(String title, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF2193b0),
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(
              value ?? "Not Available",
              textAlign: TextAlign.right,
              style: const TextStyle(color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget divider() {
    return const Divider(color: Colors.black12);
  }
}

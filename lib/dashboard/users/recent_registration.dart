import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';

class RecentRegistrationsPage extends StatelessWidget {
  const RecentRegistrationsPage({super.key});

  // Merge students + alumni streams
  Stream<List<Map<String, dynamic>>> getRecentRegistrationsStream() {
    final controller = StreamController<List<Map<String, dynamic>>>();
    QuerySnapshot? latestStudents;
    QuerySnapshot? latestAlumni;

    void emitIfReady() {
      if (latestStudents == null || latestAlumni == null) return;

      final combined = [
        ...latestStudents!.docs.map(
          (d) => {...d.data() as Map<String, dynamic>, 'role': 'Student'},
        ),
        ...latestAlumni!.docs.map(
          (d) => {...d.data() as Map<String, dynamic>, 'role': 'Alumni'},
        ),
      ];

      combined.sort((a, b) {
        final aTime = a['createdAt'] as Timestamp?;
        final bTime = b['createdAt'] as Timestamp?;
        return (bTime?.compareTo(aTime ?? Timestamp(0, 0))) ?? 0;
      });

      controller.add(combined);
    }

    FirebaseFirestore.instance.collection('students').snapshots().listen((
      snap,
    ) {
      latestStudents = snap;
      emitIfReady();
    });

    FirebaseFirestore.instance.collection('alumni').snapshots().listen((snap) {
      latestAlumni = snap;
      emitIfReady();
    });

    return controller.stream;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Recent Registrations',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF2193b0), // blue accent
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: getRecentRegistrationsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF2193b0)),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                "No recent registrations",
                style: TextStyle(color: Color(0xFF2193b0), fontSize: 18),
              ),
            );
          }

          final docs = snapshot.data!;
          final totalCount = docs.length;

          return Column(
            children: [
              // Total count display
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'Total Registrations: $totalCount',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2193b0),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index];
                    final createdAt = data['createdAt'] as Timestamp?;
                    final role = data['role'] ?? 'Student/Alumni';

                    return Card(
                      color: Colors.white,
                      elevation: 4,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFF2193b0),
                          child: const Icon(Icons.person, color: Colors.white),
                        ),
                        title: Text(
                          data['name'] ?? 'No Name',
                          style: const TextStyle(
                            color: Color(0xFF2193b0),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          '${data['email'] ?? 'No Email'}\nRole: $role',
                          style: const TextStyle(color: Colors.black87),
                        ),
                        isThreeLine: true,
                        trailing: Text(
                          createdAt != null
                              ? '${createdAt.toDate().day}/${createdAt.toDate().month}/${createdAt.toDate().year}'
                              : '',
                          style: const TextStyle(color: Colors.black87),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

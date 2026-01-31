import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../dashboard/quick_actions/alumni_profile_page.dart';

class AlumniManagementPage extends StatefulWidget {
  const AlumniManagementPage({super.key});

  @override
  State<AlumniManagementPage> createState() => _AlumniManagementPageState();
}

class _AlumniManagementPageState extends State<AlumniManagementPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final CollectionReference alumniCollection = FirebaseFirestore.instance
      .collection('alumni');

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> approveAlumni(String alumniId) async {
    try {
      await alumniCollection.doc(alumniId).update({'approved': true});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alumni approved successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to approve alumni: $e')));
    }
  }

  Future<void> rejectAlumni(String alumniId) async {
    try {
      await alumniCollection.doc(alumniId).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alumni rejected successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to reject alumni: $e')));
    }
  }

  Widget buildAlumniList({required bool approved}) {
    return StreamBuilder<QuerySnapshot>(
      stream: alumniCollection
          .where('approved', isEqualTo: approved)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Text(
              approved ? 'No approved alumni.' : 'No pending alumni.',
            ),
          );
        }

        final alumniDocs = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.all(10),
          itemCount: alumniDocs.length,
          itemBuilder: (context, index) {
            final alumni = alumniDocs[index].data() as Map<String, dynamic>;
            final alumniId = alumniDocs[index].id;

            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 3,
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.deepPurple[200],
                  child: Text(
                    alumni['name'] != null && alumni['name'].isNotEmpty
                        ? alumni['name'][0].toUpperCase()
                        : '?',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                title: Text(alumni['name'] ?? 'N/A'),
                subtitle: Text(alumni['email'] ?? 'No Email'),

                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          AlumniProfilePage(uid: alumniId, alumniData: {}),
                    ),
                  );
                },

                trailing: approved
                    ? const Text(
                        "Approved",
                        style: TextStyle(color: Colors.green),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.check, color: Colors.green),
                            onPressed: () => approveAlumni(alumniId),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.red),
                            onPressed: () => rejectAlumni(alumniId),
                          ),
                        ],
                      ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alumni Management'),
        backgroundColor: Colors.blue,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Pending'),
            Tab(text: 'Approved'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          buildAlumniList(approved: false),
          buildAlumniList(approved: true),
        ],
      ),
    );
  }
}

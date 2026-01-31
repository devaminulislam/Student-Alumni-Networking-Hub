import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManageUsersPage extends StatelessWidget {
  const ManageUsersPage({super.key});

  Future<void> deleteUser(String collection, String docId) async {
    await FirebaseFirestore.instance.collection(collection).doc(docId).delete();
  }

  @override
  Widget build(BuildContext context) {
    final collections = ['students', 'alumni'];

    return DefaultTabController(
      length: collections.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Manage Users"),
          bottom: TabBar(
            tabs: collections.map((e) => Tab(text: e.toUpperCase())).toList(),
          ),
        ),
        body: TabBarView(
          children: collections.map((collection) {
            return StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection(collection)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return const Center(child: CircularProgressIndicator());
                final docs = snapshot.data!.docs;
                if (docs.isEmpty) return const Center(child: Text("No users"));

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: ListTile(
                        title: Text(data['name'] ?? "No Name"),
                        subtitle: Text(data['email'] ?? ""),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () =>
                              deleteUser(collection, docs[index].id),
                        ),
                      ),
                    );
                  },
                );
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}

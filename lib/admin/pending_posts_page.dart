import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PendingPostsPage extends StatelessWidget {
  const PendingPostsPage({super.key});

  Future<void> approvePost(String collection, String docId) async {
    await FirebaseFirestore.instance.collection(collection).doc(docId).update({
      'status': 'approved',
    });
  }

  Future<void> rejectPost(String collection, String docId) async {
    await FirebaseFirestore.instance.collection(collection).doc(docId).delete();
  }

  @override
  Widget build(BuildContext context) {
    final collections = ['jobs', 'announcements', 'events'];

    return DefaultTabController(
      length: collections.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Pending Posts"),
          bottom: TabBar(
            tabs: collections.map((e) => Tab(text: e.toUpperCase())).toList(),
          ),
        ),
        body: TabBarView(
          children: collections.map((collection) {
            return StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection(collection)
                  .where('status', isEqualTo: 'pending')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return const Center(child: CircularProgressIndicator());
                final docs = snapshot.data!.docs;
                if (docs.isEmpty)
                  return const Center(child: Text("No pending posts"));

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: ListTile(
                        title: Text(data['title'] ?? "No Title"),
                        subtitle: Text(data['description'] ?? ""),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.check,
                                color: Colors.green,
                              ),
                              onPressed: () =>
                                  approvePost(collection, docs[index].id),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, color: Colors.red),
                              onPressed: () =>
                                  rejectPost(collection, docs[index].id),
                            ),
                          ],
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

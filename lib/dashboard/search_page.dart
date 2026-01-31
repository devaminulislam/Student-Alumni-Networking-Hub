import 'package:alumni_networking_hub/dashboard/quick_actions/alumni_details.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  String searchQuery = "";

  List<Map<String, dynamic>> allUsers = [];

  @override
  void initState() {
    super.initState();
    fetchAllUsers();
  }

  Future<void> fetchAllUsers() async {
    final List<Map<String, dynamic>> results = [];

    final studentSnap = await FirebaseFirestore.instance
        .collection('students')
        .get();
    for (var doc in studentSnap.docs) {
      final data = doc.data();
      results.add({...data, 'role': 'student', 'uid': doc.id});
    }

    final alumniSnap = await FirebaseFirestore.instance
        .collection('alumni')
        .get();
    for (var doc in alumniSnap.docs) {
      final data = doc.data();
      results.add({...data, 'role': 'alumni', 'uid': doc.id});
    }

    setState(() {
      allUsers = results;
    });
  }

  List<Map<String, dynamic>> getFilteredUsers(String query) {
    final lowerQuery = query.toLowerCase();
    return allUsers.where((user) {
      final name = user['name']?.toString().toLowerCase() ?? '';
      final expertise = user['expertise']?.toString().toLowerCase() ?? '';
      return name.contains(lowerQuery) || expertise.contains(lowerQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredUsers = searchQuery.isEmpty
        ? allUsers
        : getFilteredUsers(searchQuery);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search ', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blueAccent,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _controller,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: "Search by Name or Expertise",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (val) {
                setState(() {
                  searchQuery = val.trim();
                });
              },
            ),
          ),

          Expanded(
            child: filteredUsers.isEmpty
                ? const Center(child: Text("No users found"))
                : ListView.builder(
                    itemCount: filteredUsers.length,
                    itemBuilder: (context, index) {
                      var data = filteredUsers[index];
                      bool isStudent = data['role'] == 'student';

                      return ListTile(
                        leading: Icon(
                          isStudent ? Icons.person : Icons.school,
                          color: isStudent ? Colors.green : Colors.orange,
                        ),
                        title: Text(data['name'] ?? ''),
                        subtitle: data['expertise'] != null
                            ? Text(data['expertise'])
                            : null,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  AlumniDetails(profileUid: data['uid']),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

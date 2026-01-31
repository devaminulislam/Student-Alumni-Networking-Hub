import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../auth/login/login_page.dart';
import '../dashboard/dashboard_page.dart';
import '../profile/profile_page.dart';

class CustomDrawer extends StatelessWidget {
  final Map<String, dynamic>? userData;
  const CustomDrawer({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: UserAccountsDrawerHeader(
              accountName: Text(userData?['name'] ?? "Guest User"),
              accountEmail: Text(userData?['email'] ?? "guest@example.com"),
              currentAccountPicture: CircleAvatar(
                radius: 30,
                backgroundImage:
                    userData != null && userData!['photoUrl'] != null
                    ? NetworkImage(userData!['photoUrl'])
                    : const AssetImage("assets/images/profile.png")
                          as ImageProvider,
              ),
              decoration: const BoxDecoration(color: Colors.blueAccent),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Profile'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfilePage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Home'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => DashboardPage()),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () => Navigator.pop(context),
          ),
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout'),
            onTap: () async {
              Navigator.pop(context);
              await FirebaseAuth.instance.signOut();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
            },
          ),
        ],
      ),
    );
  }
}

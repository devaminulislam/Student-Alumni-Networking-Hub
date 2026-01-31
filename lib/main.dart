import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'admin/admin_profile_page.dart';

import 'admin/alumni_management_page.dart';
import 'admin/student_management.dart';
import 'auth/login/login_page.dart';
import 'firebase/firebase_options.dart';
import 'splash/splash_screen.dart';

import 'admin/admin_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const AlumniNetworkingHub());
}

class AlumniNetworkingHub extends StatelessWidget {
  const AlumniNetworkingHub({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Alumni Networking Hub',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
      ),
      home: const SplashScreen(),
      routes: {
        '/login': (context) => const LoginPage(),
        '/adminDashboard': (context) => const AdminDashboard(),
        '/studentManagement': (context) => const StudentManagementPage(),
        '/alumniManagement': (context) => const AlumniManagementPage(),
        '/adminProfile': (context) => const AdminProfilePage(),
      },
    );
  }
}

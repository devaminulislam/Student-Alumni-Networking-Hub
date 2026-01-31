import 'package:alumni_networking_hub/dashboard/quick_actions/internship_opportunities_page.dart';
import 'package:alumni_networking_hub/dashboard/quick_actions/scholarship_details_page.dart';
import 'package:alumni_networking_hub/dashboard/quick_actions/scholarship_list_page.dart'
    hide InternshipOpportunitiesPage;
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'quick_actions/manage_events_page.dart';
import 'quick_actions/jobs_details.dart';
import 'quick_actions/alumni_details.dart';
import 'quick_actions/students_details.dart';
import 'users/recent_registration.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double horizontalPadding = screenWidth * 0.03;
    int crossAxisCount = (screenWidth ~/ 150).clamp(2, 4);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF434343), Color(0xFF5B86E5)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: 20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text(
                'Overview',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 15),

              SizedBox(
                height: 120,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('alumni')
                            .snapshots(),
                        builder: (context, snapshot) {
                          int totalAlumni = snapshot.hasData
                              ? snapshot.data!.docs.length
                              : 0;
                          return summaryCard(
                            context,
                            'Alumni',
                            totalAlumni,
                            Colors.orange,
                            120,
                            null,
                          );
                        },
                      ),
                      SizedBox(width: horizontalPadding),
                      StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('students')
                            .snapshots(),
                        builder: (context, snapshot) {
                          int totalStudents = snapshot.hasData
                              ? snapshot.data!.docs.length
                              : 0;
                          return summaryCard(
                            context,
                            'Student',
                            totalStudents,
                            Colors.green,
                            120,
                            null,
                          );
                        },
                      ),
                      SizedBox(width: horizontalPadding),
                      StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('jobs')
                            .snapshots(),
                        builder: (context, snapshot) {
                          int totalJobs = snapshot.hasData
                              ? snapshot.data!.docs.length
                              : 0;
                          return summaryCard(
                            context,
                            'Jobs',
                            totalJobs,
                            Colors.red,
                            120,
                            null,
                          );
                        },
                      ),
                      SizedBox(width: horizontalPadding),
                      StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('students')
                            .snapshots(),
                        builder: (context, snapshot) {
                          int recentCount = snapshot.hasData
                              ? snapshot.data!.docs.length
                              : 0;
                          return summaryCard(
                            context,
                            'Recent Registrations',
                            recentCount,
                            Colors.teal,
                            120,
                            const RecentRegistrationsPage(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 25),
              const Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 15),

              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('announcements')
                    .snapshots(),
                builder: (context, annSnapshot) {
                  final actions = [
                    buildActionCard(
                      context,
                      Icons.school,
                      'Alumni Details',
                      Colors.blue,
                      const AlumniDetails(profileUid: null),
                    ),
                    buildActionCard(
                      context,
                      Icons.people_alt,
                      'Students Details',
                      Colors.green,
                      const StudentDetails(),
                    ),
                    buildActionCard(
                      context,
                      Icons.work,
                      'Jobs',
                      Colors.orange,
                      const JobsDetails(jobId: ''),
                    ),
                    buildActionCard(
                      context,
                      Icons.event,
                      'Events',
                      Colors.deepPurple,
                      ManageEventsPage(),
                    ),
                    buildActionCard(
                      context,
                      Icons.workspace_premium,
                      'Internship Opportunities',
                      Colors.purple,
                      const InternshipOpportunitiesPage(),
                    ),
                    buildActionCard(
                      context,
                      Icons.school_outlined,
                      'Scholarships',
                      Colors.teal,
                      ScholarshipListPage(),
                    ),
                  ];

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: actions.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: horizontalPadding,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1,
                    ),
                    itemBuilder: (context, index) => actions[index],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget summaryCard(
    BuildContext context,
    String title,
    int count,
    Color color,
    double width,
    Widget? page,
  ) {
    Widget cardContent = Container(
      width: width,
      height: width,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(2, 2)),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            count.toString(),
            style: const TextStyle(
              fontSize: 22,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(color: Colors.white, fontSize: 15),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );

    if (page != null) {
      return InkWell(
        onTap: () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
        child: cardContent,
      );
    }
    return cardContent;
  }

  Widget buildActionCard(
    BuildContext context,
    IconData icon,
    String title,
    Color color,
    Widget page,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

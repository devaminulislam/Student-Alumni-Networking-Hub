import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';

class InternshipOpportunitiesPage extends StatelessWidget {
  const InternshipOpportunitiesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Internship Opportunities",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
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
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(color: Color(0xFFE3F2FD)),
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('jobs')
              .where('employmentType', isEqualTo: 'Internship')
              .orderBy('createdAt', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF2193b0)),
              );
            }

            final internships = snapshot.data!.docs;

            if (internships.isEmpty) {
              return const Center(
                child: Text(
                  "No internship opportunities",
                  style: TextStyle(color: Colors.black54),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: internships.length,
              itemBuilder: (context, index) {
                final data = internships[index].data() as Map<String, dynamic>;
                final skills = (data['skills'] ?? '')
                    .toString()
                    .split(',')
                    .map((e) => e.trim())
                    .toList();

                final createdAt = data['createdAt'] != null
                    ? DateFormat.yMMMd().format(data['createdAt'].toDate())
                    : 'Unknown';

                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 4,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shadowColor: Colors.black26,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                data['title'] ?? '',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2193b0),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "${data['company'] ?? ''} • ${data['location'] ?? ''}",
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Chip(
                              label: Text(data['locationType'] ?? 'Onsite'),
                              backgroundColor: Colors.lightBlue.shade100,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "Posted: $createdAt",
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 20),

                        const Text(
                          "Description",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          data['description'] ?? '',
                          textAlign: TextAlign.justify,
                        ),
                        const SizedBox(height: 8),

                        if (skills.isNotEmpty)
                          Wrap(
                            spacing: 6,
                            children: skills
                                .map(
                                  (s) => Chip(
                                    label: Text(s),
                                    backgroundColor: Colors.blue.shade50,
                                  ),
                                )
                                .toList(),
                          ),
                        const SizedBox(height: 12),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.send, color: Colors.white),
                            label: const Text(
                              "Apply Now",
                              style: TextStyle(color: Colors.white),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2193b0),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () async {
                              final email = data['companyEmail'] ?? '';
                              if (email.isEmpty) return;

                              final Uri emailUri = Uri(
                                scheme: 'mailto',
                                path: email,
                                queryParameters: {
                                  'subject': 'Internship Application',
                                },
                              );

                              await launchUrl(
                                emailUri,
                                mode: LaunchMode.externalApplication,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

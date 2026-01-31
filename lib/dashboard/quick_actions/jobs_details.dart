import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import 'package:url_launcher/url_launcher.dart';

import 'internship_opportunities_page.dart';

class JobsDetails extends StatefulWidget {
  const JobsDetails({super.key, required jobId});

  @override
  State<JobsDetails> createState() => _JobsDetailsState();
}

class _JobsDetailsState extends State<JobsDetails> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _companyController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _requirementController = TextEditingController();
  final TextEditingController _skillsController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  String? _selectedEmploymentType;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool _isAlumni = false;
  String? uid;

  @override
  void initState() {
    super.initState();
    uid = _auth.currentUser?.uid;
    _checkAlumni();
  }

  Future<void> _checkAlumni() async {
    if (uid == null) return;
    final doc = await _firestore.collection('alumni').doc(uid).get();
    setState(() {
      _isAlumni = doc.exists;
    });
  }

  Future<void> _addJob() async {
    if (_titleController.text.isEmpty ||
        _descController.text.isEmpty ||
        _selectedEmploymentType == null ||
        uid == null)
      return;

    String id = const Uuid().v4();

    await _firestore.collection('jobs').doc(id).set({
      'id': id,
      'title': _titleController.text,
      'description': _descController.text,
      'company': _companyController.text,
      'location': _locationController.text,
      'requirement': _requirementController.text,
      'employmentType': _selectedEmploymentType,
      'skills': _skillsController.text,
      'companyEmail': _emailController.text,
      'postedBy': uid,
      'createdAt': FieldValue.serverTimestamp(),
    });

    _clearControllers();
    Navigator.pop(context);
  }

  Future<void> _updateJob(String id) async {
    if (_titleController.text.isEmpty ||
        _descController.text.isEmpty ||
        _selectedEmploymentType == null)
      return;

    await _firestore.collection('jobs').doc(id).update({
      'title': _titleController.text,
      'description': _descController.text,
      'company': _companyController.text,
      'location': _locationController.text,
      'requirement': _requirementController.text,
      'employmentType': _selectedEmploymentType,
      'skills': _skillsController.text,
      'companyEmail': _emailController.text,
    });

    _clearControllers();
    Navigator.pop(context);
  }

  Future<void> _deleteJob(String id) async {
    await _firestore.collection('jobs').doc(id).delete();
  }

  void _clearControllers() {
    _titleController.clear();
    _descController.clear();
    _companyController.clear();
    _locationController.clear();
    _requirementController.clear();
    _skillsController.clear();
    _emailController.clear();
    _selectedEmploymentType = null;
  }

  void _showJobDialog({String? id, Map<String, dynamic>? jobData}) {
    if (!_isAlumni) return;

    if (jobData != null) {
      _titleController.text = jobData['title'] ?? '';
      _descController.text = jobData['description'] ?? '';
      _companyController.text = jobData['company'] ?? '';
      _locationController.text = jobData['location'] ?? '';
      _requirementController.text = jobData['requirement'] ?? '';
      _skillsController.text = jobData['skills'] ?? '';
      _emailController.text = jobData['companyEmail'] ?? '';
      _selectedEmploymentType = jobData['employmentType'];
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(id == null ? "Post Job" : "Update Job"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: "Job Title"),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _companyController,
                decoration: const InputDecoration(labelText: "Company Name"),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _locationController,
                decoration: const InputDecoration(labelText: "Location"),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _selectedEmploymentType,
                items: const [
                  DropdownMenuItem(
                    value: 'Full-time',
                    child: Text('Full-time'),
                  ),
                  DropdownMenuItem(
                    value: 'Part-time',
                    child: Text('Part-time'),
                  ),
                  DropdownMenuItem(
                    value: 'Internship',
                    child: Text('Internship'),
                  ),
                ],
                onChanged: (val) =>
                    setState(() => _selectedEmploymentType = val),
                decoration: const InputDecoration(labelText: "Employment Type"),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _descController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "Job Description",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _requirementController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "Requirement (comma separated)",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _skillsController,
                decoration: const InputDecoration(
                  labelText: "Skills Required (comma separated)",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: "Company Email"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _clearControllers();
            },
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              if (id == null) {
                _addJob();
              } else {
                _updateJob(id);
              }
            },
            child: Text(id == null ? "Add" : "Update"),
          ),
        ],
      ),
    );
  }

  Widget _buildJobCard(Map<String, dynamic> data) {
    final postedBy = data['postedBy'] ?? '';
    final requirementList = (data['requirement'] ?? '')
        .split(',')
        .map((e) => e.trim())
        .toList();
    final skillsList = (data['skills'] ?? '')
        .split(',')
        .map((e) => e.trim())
        .toList();

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data['title'] ?? '',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Company: ${data['company'] ?? ''}",
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            Text(
              "Location: ${data['location'] ?? ''}",
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            Text(
              "Employment: ${data['employmentType'] ?? ''}",
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Job Description:",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    data['description'] ?? '',
                    textAlign: TextAlign.justify,
                    style: const TextStyle(height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            if (requirementList.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Requirement:",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ...requirementList.map(
                    (e) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text("- $e"),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 4),
            if (skillsList.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Skills:",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ...skillsList.map(
                    (e) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 1),
                      child: Text("- $e"),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 4),
            GestureDetector(
              onTap: () async {
                final email = data['companyEmail'] ?? '';
                if (email.isNotEmpty) {
                  final Uri emailUri = Uri(
                    scheme: 'mailto',
                    path: email,
                    queryParameters: {'subject': 'Job Inquiry'},
                  );
                  try {
                    if (!await launchUrl(
                      emailUri,
                      mode: LaunchMode.externalApplication,
                    )) {
                      throw 'Could not launch email app';
                    }
                  } catch (e) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(e.toString())));
                  }
                }
              },
              child: Text(
                "Company Email: ${data['companyEmail'] ?? ''}",
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Colors.blue,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
            const SizedBox(height: 6),

            if ((data['employmentType'] ?? '') == 'Internship')
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const InternshipOpportunitiesPage(),
                    ),
                  );
                },
                child: const Text(
                  "View Internship Opportunities",
                  style: TextStyle(
                    color: Colors.teal,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),

            if (_isAlumni && uid == postedBy)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () =>
                        _showJobDialog(id: data['id'], jobData: data),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deleteJob(data['id']),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Jobs", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF5B86E5),
      ),
      floatingActionButton: _isAlumni
          ? FloatingActionButton(
              backgroundColor: const Color(0xFF5B86E5),
              foregroundColor: Colors.white,
              child: const Icon(Icons.add),
              onPressed: () => _showJobDialog(),
            )
          : null,
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('jobs')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Error loading jobs"));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final jobs = snapshot.data!.docs;
          if (jobs.isEmpty) {
            return const Center(child: Text("No jobs posted yet"));
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: jobs.length,
            itemBuilder: (context, index) {
              final data = jobs[index].data() as Map<String, dynamic>?;
              if (data == null) return const SizedBox();
              return _buildJobCard(data);
            },
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart'; // <- Needed for PdfPageFormat & PdfColors
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:open_file/open_file.dart';

class ApplicationFormPage extends StatefulWidget {
  final String scholarshipId;
  const ApplicationFormPage({required this.scholarshipId, super.key});

  @override
  State<ApplicationFormPage> createState() => _ApplicationFormPageState();
}

class _ApplicationFormPageState extends State<ApplicationFormPage> {
  final _formKey = GlobalKey<FormState>();
  String name = '',
      studentId = '',
      department = '',
      batch = '',
      email = '',
      phone = '';
  double cgpa = 0.0;
  List<String> documentUrls = [];

  Future<void> pickAndUploadFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null) {
      File file = File(result.files.single.path!);
      String fileName = result.files.single.name;
      Reference ref = FirebaseStorage.instance.ref().child(
        'documents/$fileName',
      );
      await ref.putFile(file);
      String url = await ref.getDownloadURL();
      setState(() {
        documentUrls.add(url);
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("File uploaded: $fileName")));
    }
  }

  void submitApplication() async {
    if (_formKey.currentState!.validate()) {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      try {
        await FirebaseFirestore.instance
            .collection('scholarship_applications')
            .add({
              'userId': uid,
              'scholarshipId': widget.scholarshipId,
              'studentId': studentId,
              'name': name,
              'department': department,
              'cgpa': cgpa,
              'batch': batch,
              'email': email,
              'phone': phone,
              'documents': documentUrls,
              'applyDate': Timestamp.now(),
            });

        final pdf = pw.Document();
        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.all(32),
            build: (context) {
              return pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    "Scholarship Application",
                    style: pw.TextStyle(
                      fontSize: 26,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue800,
                    ),
                  ),
                  pw.SizedBox(height: 16),
                  pw.Text(
                    "Name: $name",
                    style: const pw.TextStyle(fontSize: 16),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    "Student ID: $studentId",
                    style: const pw.TextStyle(fontSize: 16),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    "Department: $department",
                    style: const pw.TextStyle(fontSize: 16),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    "CGPA: $cgpa",
                    style: const pw.TextStyle(fontSize: 16),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    "Batch: $batch",
                    style: const pw.TextStyle(fontSize: 16),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    "Email: $email",
                    style: const pw.TextStyle(fontSize: 16),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    "Phone: $phone",
                    style: const pw.TextStyle(fontSize: 16),
                  ),
                  if (documentUrls.isNotEmpty) pw.SizedBox(height: 16),
                  if (documentUrls.isNotEmpty)
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          "Uploaded Documents:",
                          style: pw.TextStyle(
                            fontSize: 16,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        for (var url in documentUrls)
                          pw.Text(
                            url,
                            style: const pw.TextStyle(
                              fontSize: 14,
                              color: PdfColors.blue,
                            ),
                          ),
                      ],
                    ),
                  pw.SizedBox(height: 24),
                  pw.Divider(),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    "Thank you for applying.",
                    style: const pw.TextStyle(
                      fontSize: 14,
                      color: PdfColors.grey600,
                    ),
                  ),
                ],
              );
            },
          ),
        );

        final dir = await getApplicationDocumentsDirectory();
        final file = File('${dir.path}/Application_$name.pdf');
        await file.writeAsBytes(await pdf.save());
        OpenFile.open(file.path);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Application Submitted & PDF Generated"),
          ),
        );

        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Apply Scholarship",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildTextField("Name", (val) => name = val),
              _buildTextField("Student ID", (val) => studentId = val),
              _buildTextField("Department", (val) => department = val),
              _buildTextField(
                "CGPA",
                (val) => cgpa = double.tryParse(val) ?? 0,
                keyboard: TextInputType.number,
              ),
              _buildTextField("Batch", (val) => batch = val),
              _buildTextField("Email", (val) => email = val),
              _buildTextField("Phone", (val) => phone = val),
              const SizedBox(height: 20),

              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: submitApplication,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2575FC),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  "Submit Application",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    Function(String) onChange, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        onChanged: (val) => onChange(val),
        validator: (val) => val!.isEmpty ? "Required" : null,
      ),
    );
  }
}

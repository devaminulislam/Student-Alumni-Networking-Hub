import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddScholarshipPage extends StatefulWidget {
  const AddScholarshipPage({super.key});

  @override
  State<AddScholarshipPage> createState() => _AddScholarshipPageState();
}

class _AddScholarshipPageState extends State<AddScholarshipPage> {
  final _formKey = GlobalKey<FormState>();
  String title = '';
  String description = '';
  String eligibility = '';
  double amount = 0.0;
  String email = '';
  DateTime? deadline;

  void submitScholarship() async {
    if (_formKey.currentState!.validate() && deadline != null) {
      try {
        final uid = FirebaseAuth.instance.currentUser!.uid;
        await FirebaseFirestore.instance.collection('scholarships').add({
          'title': title,
          'description': description,
          'eligibility': eligibility,
          'amount': amount,
          'email': email,
          'deadline': Timestamp.fromDate(deadline!),
          'status': 'active',
          'createdBy': uid,
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Scholarship Posted Successfully")),
        );
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all fields and pick a deadline"),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Post New Scholarship",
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
      body: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF3F4FF), Color(0xFFFFFFFF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Title
              TextFormField(
                decoration: InputDecoration(
                  labelText: "Title",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (val) => title = val,
                validator: (val) => val!.isEmpty ? "Title required" : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                decoration: InputDecoration(
                  labelText: "Description",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (val) => description = val,
                maxLines: 3,
                validator: (val) =>
                    val!.isEmpty ? "Description required" : null,
              ),
              const SizedBox(height: 12),

              // Eligibility
              TextFormField(
                decoration: InputDecoration(
                  labelText: "Eligibility",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (val) => eligibility = val,
                validator: (val) =>
                    val!.isEmpty ? "Eligibility required" : null,
              ),
              const SizedBox(height: 12),

              // Amount
              TextFormField(
                decoration: InputDecoration(
                  labelText: "Amount",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                keyboardType: TextInputType.number,
                onChanged: (val) => amount = double.tryParse(val) ?? 0,
                validator: (val) => val!.isEmpty ? "Amount required" : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                decoration: InputDecoration(
                  labelText: " Email",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  // suffixIcon: const Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
                onChanged: (val) => email = val,
                validator: (val) => val!.isEmpty ? "Email required" : null,
              ),
              const SizedBox(height: 20),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: const Color(0xFF6A11CB),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) setState(() => deadline = picked);
                },
                child: Text(
                  deadline == null
                      ? "Pick Deadline"
                      : "Deadline: ${deadline!.toLocal()}".split(' ')[0],
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(height: 20),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: const Color(0xFF2575FC),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: submitScholarship,
                child: const Text(
                  "Post Scholarship",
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
}

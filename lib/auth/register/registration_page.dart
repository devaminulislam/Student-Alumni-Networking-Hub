import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _instituteController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _expertiseController = TextEditingController();
  final _companyController = TextEditingController();
  final _experienceController = TextEditingController();

  String? selectedDepartment;
  String? selectedUserType;
  String? selectedGender;

  final departments = [
    'BCSE',
    'BBA',
    'BSAg',
    'BSME',
    'BSN',
    'BSEEE',
    'BATHM',
    'BAEcon',
    'BA in English',
  ];

  final userTypes = ['Student', 'Alumni', 'Admin'];
  final genders = ['Male', 'Female', 'Others'];

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  void registerUser() async {
    if (!_formKey.currentState!.validate()) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      if (selectedUserType == "Admin") {
        QuerySnapshot adminSnap = await FirebaseFirestore.instance
            .collection("admin")
            .limit(1)
            .get();

        if (adminSnap.docs.isNotEmpty) {
          if (mounted) Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Admin already exists!")),
          );
          return;
        }
      }

      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );

      String uid = userCredential.user!.uid;

      String collectionName = "students";
      if (selectedUserType == "Alumni") collectionName = "alumni";
      if (selectedUserType == "Admin") collectionName = "admin";

      Map<String, dynamic> fullData = {
        "uid": uid,
        "name": _nameController.text.trim(),
        "email": _emailController.text.trim(),
        "mobile": _mobileController.text.trim(),
        "institute": _instituteController.text.trim(),
        "department": selectedDepartment,
        "gender": selectedGender,
        "userType": selectedUserType,
        "photoUrl": 'default_value_or_cloudinary_url',
        "createdAt": Timestamp.now(),
        "approved": selectedUserType == "Admin" ? true : false,

        if (selectedUserType == "Alumni") ...{
          "expertise": _expertiseController.text.trim(),
          "company": _companyController.text.trim(),
          "experience": _experienceController.text.trim(),
        },
      };

      await FirebaseFirestore.instance
          .collection(collectionName)
          .doc(uid)
          .set(fullData);

      await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .set(fullData);

      if (mounted) Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Registration Successful! Waiting for admin approval."),
        ),
      );

      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) Navigator.pop(context);
      });
    } catch (e) {
      if (mounted) Navigator.pop(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueAccent,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 90),
            const Icon(
              Icons.person_add_alt_1_rounded,
              size: 70,
              color: Colors.white,
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(25),
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const Text(
                      "Create Account",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 25),

                    TextFormField(
                      controller: _nameController,
                      decoration: inputStyle("Full Name"),
                      validator: (value) =>
                          value!.isEmpty ? "Enter your full name" : null,
                    ),
                    const SizedBox(height: 15),

                    TextFormField(
                      controller: _emailController,
                      decoration: inputStyle("Email"),
                      validator: (value) {
                        if (value!.isEmpty) return "Enter your email";
                        if (!value.contains("@")) return "Invalid email";
                        return null;
                      },
                    ),
                    const SizedBox(height: 15),

                    TextFormField(
                      controller: _mobileController,
                      keyboardType: TextInputType.phone,
                      decoration: inputStyle("Mobile Number"),
                      validator: (value) =>
                          value!.length < 11 ? "Enter valid number" : null,
                    ),
                    const SizedBox(height: 15),

                    TextFormField(
                      controller: _instituteController,
                      decoration: inputStyle("Institute Name"),
                      validator: (value) =>
                          value!.isEmpty ? "Enter institute name" : null,
                    ),
                    const SizedBox(height: 15),

                    dropdownField(
                      label: "Department",
                      value: selectedDepartment,
                      items: departments,
                      onChanged: (v) => setState(() => selectedDepartment = v),
                    ),
                    const SizedBox(height: 15),

                    dropdownField(
                      label: "Gender",
                      value: selectedGender,
                      items: genders,
                      onChanged: (v) => setState(() => selectedGender = v),
                    ),
                    const SizedBox(height: 15),

                    dropdownField(
                      label: "User Type",
                      value: selectedUserType,
                      items: userTypes,
                      onChanged: (v) => setState(() => selectedUserType = v),
                    ),
                    const SizedBox(height: 15),

                    // 🔹 Alumni-specific fields
                    if (selectedUserType == "Alumni") ...[
                      TextFormField(
                        controller: _expertiseController,
                        decoration: inputStyle("Expertise"),
                        validator: (value) =>
                            value!.isEmpty ? "Enter your expertise" : null,
                      ),
                      const SizedBox(height: 15),
                      TextFormField(
                        controller: _companyController,
                        decoration: inputStyle("Company"),
                        validator: (value) =>
                            value!.isEmpty ? "Enter your company" : null,
                      ),
                      const SizedBox(height: 15),
                      TextFormField(
                        controller: _experienceController,
                        decoration: inputStyle("Experience"),
                        validator: (value) =>
                            value!.isEmpty ? "Enter your experience" : null,
                      ),
                      const SizedBox(height: 15),
                    ],

                    TextFormField(
                      controller: _passwordController,
                      obscureText: !_isPasswordVisible,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () => setState(
                            () => _isPasswordVisible = !_isPasswordVisible,
                          ),
                        ),
                      ),
                      validator: (value) =>
                          value!.length < 6 ? "Min 6 characters" : null,
                    ),
                    const SizedBox(height: 15),

                    TextFormField(
                      controller: _confirmPasswordController,
                      obscureText: !_isConfirmPasswordVisible,
                      decoration: InputDecoration(
                        labelText: 'Confirm Password',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isConfirmPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () => setState(
                            () => _isConfirmPasswordVisible =
                                !_isConfirmPasswordVisible,
                          ),
                        ),
                      ),
                      validator: (value) => value != _passwordController.text
                          ? "Passwords do not match"
                          : null,
                    ),
                    const SizedBox(height: 30),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: registerUser,
                        child: const Text(
                          "Register",
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

InputDecoration inputStyle(String label) => InputDecoration(
  labelText: label,
  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
);

Widget dropdownField({
  required String label,
  required String? value,
  required List<String> items,
  required Function(String?) onChanged,
}) => DropdownButtonFormField<String>(
  value: value,
  items: items
      .map((item) => DropdownMenuItem(value: item, child: Text(item)))
      .toList(),
  onChanged: onChanged,
  decoration: inputStyle(label),
  validator: (value) =>
      value == null || value.isEmpty ? "Please select $label" : null,
);

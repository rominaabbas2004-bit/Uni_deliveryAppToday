import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  String selectedRole = "Student";

  void registerUser() async {
    try {
      // 1. إنشاء الحساب في Firebase Authentication
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      // الحصول على الـ UID الفريد للمستخدم الجديد
      String uid = userCredential.user!.uid;

      // 2. 🔥 حفظ بيانات المستخدم في Firestore باستخدام الـ UID كعنوان للوثيقة
      // ملاحظة: تأكدي أن selectedRole قيمتها إما "Student" أو "Runner" (نفس الأحرف بالضبط)
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'uid': uid,
        'fullName': nameController.text.trim(),
        'email': emailController.text.trim(),
        'role': selectedRole, // القيمة المختارة من الـ Dropdown
        'createdAt': FieldValue.serverTimestamp(), // توقيت السيرفر أدق
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Account Created Successfully! ✅")),
        );

        // 3. التوجيه التلقائي بعد التسجيل (بدل pop يفضل نقله للشاشة المخصصة)
        if (selectedRole == "Student") {
          Navigator.pushReplacementNamed(context, '/studentHome');
        } else {
          Navigator.pushReplacementNamed(context, '/runnerHome');
        }
      }

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Registration Failed: ${e.toString()}")),
        );
      }
    }
  }

  Widget buildRole(String role, IconData icon) {
    bool isSelected = selectedRole == role;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedRole = role;
        });
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.blue),
            const SizedBox(width: 10),
            Text(role),
          ],
        ),
      ),
    );
  }

  InputDecoration inputStyle(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.grey[200],
      contentPadding: const EdgeInsets.symmetric(horizontal: 15),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.blue),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.blue, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 10),

              // 🔵 Logo
              const CircleAvatar(
                radius: 35,
                backgroundImage: AssetImage('lib/Images/Assets/Logo.jpg'),
              ),

              const SizedBox(height: 15),

              const Text(
                "Create Account",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),

              const Text("Join UniDelivery today"),

              const SizedBox(height: 25),

              // 🔵 Name
              const Align(
                alignment: Alignment.centerLeft,
                child: Text("Full Name"),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: nameController,
                decoration: inputStyle("John Doe"),
              ),

              const SizedBox(height: 15),

              // 🔵 Email
              const Align(
                alignment: Alignment.centerLeft,
                child: Text("Email"),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: emailController,
                decoration: inputStyle("your.email@university.edu"),
              ),

              const SizedBox(height: 15),

              // 🔵 Password
              const Align(
                alignment: Alignment.centerLeft,
                child: Text("Password"),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: inputStyle("Create a password").copyWith(
                  suffixIcon: const Icon(Icons.visibility),
                ),
              ),

              const SizedBox(height: 20),

              // 🔵 Role
              const Align(
                alignment: Alignment.centerLeft,
                child: Text("I am a..."),
              ),

              buildRole("Student", Icons.person),
              buildRole("Runner", Icons.delivery_dining),
              buildRole("Cafeteria Admin", Icons.store),

              const SizedBox(height: 25),

              // 🔵 Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => registerUser(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text("Create Account"),
                ),
              ),

              const SizedBox(height: 10),

              // 🔵 Login link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Already have an account? "),
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: const Text(
                      "Sign In",
                      style: TextStyle(color: Colors.blue),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
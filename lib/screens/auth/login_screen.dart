import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'register_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../home/student_home.dart';
import '../runner/runner_home.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  void loginUser() async {
    try {
      // 1. تسجيل الدخول باستخدام البريد وكلمة المرور
      UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      String uid = userCredential.user!.uid;

      // 2. جلب وثيقة المستخدم من Firestore لمعرفة الـ role
      DocumentSnapshot userDoc = await FirebaseFirestore.instance.collection('users').doc(uid).get();

      if (userDoc.exists) {
        String role = userDoc.get('role');

        // 3. التوجيه بناءً على الدور (Student أو Runner)
        if (role == "Student") {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const StudentHomeScreen()),
          );
        } else if (role == "Runner") {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const RunnerHomeScreen()),
          );
        }

        // إظهار رسالة ترحيب
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Welcome back as $role! ✅")),
        );
      } else {
        // في حال لم يجد بيانات للمستخدم في Firestore
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("User data not found in database.")),
        );
      }
    } catch (e) {
      // إظهار الخطأ في حال فشل تسجيل الدخول (مثلاً كلمة مرور خاطئة)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Login Failed: ${e.toString()}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 🔵 Logo
                CircleAvatar(
                  radius: 40,
                  backgroundImage: AssetImage('lib/Images/Assets/Logo.jpg'),
                ),

                const SizedBox(height: 20),

                // 🔵 Title
                const Text(
                  "Welcome Back",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  "Sign in to continue",
                  style: TextStyle(color: Colors.grey),
                ),

                const SizedBox(height: 30),

                // 🔵 Email Label
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text("Email"),
                ),

                const SizedBox(height: 8),

                // 🔵 Email Field
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(
                    hintText: "your.email@university.edu",
                    filled: true,
                    fillColor: Colors.grey[200],
                    contentPadding:
                    const EdgeInsets.symmetric(horizontal: 15),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: Colors.blue),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(
                          color: Colors.blue, width: 2), // 👈 أزرق أقوى
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // 🔵 Password Label
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text("Password"),
                ),

                const SizedBox(height: 8),

                // 🔵 Password Field
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    hintText: "Enter your password",
                    filled: true,
                    fillColor: Colors.grey[200],
                    contentPadding:
                    const EdgeInsets.symmetric(horizontal: 15),
                    suffixIcon: const Icon(Icons.visibility_outlined),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: Colors.blue),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide:
                      const BorderSide(color: Colors.blue, width: 2),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // 🔵 Forgot Password
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {},
                    child: const Text(
                      "Forgot Password?",
                      style: TextStyle(color: Colors.blue),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // 🔵 Login Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: loginUser,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: const Text(
                      "Sign In",
                      style: TextStyle(fontSize: 16),
                    ),
                  ),

                ),
                const SizedBox(height: 15),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Don't have an account? "),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const RegisterScreen()),
                        );
                      },
                      child: const Text(
                        "Sign Up",
                        style: TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
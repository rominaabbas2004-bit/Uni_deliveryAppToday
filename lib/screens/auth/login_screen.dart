import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'role_selection_screen.dart';
import '../../utils/app_themes.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool _isLoading = false; // لمؤشر التحميل

  void loginUser() async {
    // 1. تنظيف البيانات المدخلة من المسافات الزائدة
    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showSnackBar("Please fill in all fields ⚠️");
      return;
    }

    setState(() => _isLoading = true);

    try {
      // محاولة تسجيل الدخول
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // إذا نجح الدخول، الـ AuthGate سيوجهك تلقائياً للهوم

    } on FirebaseAuthException catch (e) {
      String message = "Login Failed";

      // معالجة أكواد الأخطاء بدقة (تحديثات 2026)
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        message = "Incorrect email or password. Please try again.";
      } else if (e.code == 'wrong-password') {
        message = "Wrong password. Please check your entries.";
      } else if (e.code == 'invalid-email') {
        message = "The email format is incorrect 📧";
      } else if (e.code == 'network-request-failed') {
        message = "Network error! Check your internet connection 🌐";
      } else if (e.code == 'user-disabled') {
        message = "This account has been disabled by the admin.";
      } else if (e.code == 'too-many-requests') {
        message = "Too many attempts. Please try again later.";
      } else {
        message = e.message ?? "An error occurred during login.";
      }

      _showSnackBar(message);
    } catch (e) {
      _showSnackBar("Unexpected error: ${e.toString()}");
    } finally {
      // إغلاق مؤشر التحميل دائماً
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating, // يجعل السناك بار عائماً وأجمل
          backgroundColor: Colors.redAccent.withOpacity(0.9), // لون أحمر للتنبيه
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 🔵 Logo
                const CircleAvatar(
                  radius: 100,
                  backgroundImage: AssetImage('lib/Images/Assets/Logo.jpg'),
                ),

                const SizedBox(height: 20),

                // 🔵 Title
                const Text(
                  "Hey there!",
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 5),

                 Text("Log in or sign up to continue", style: TextStyle(fontSize: 16, color: Theme.of(context).brightness == Brightness.dark ? Colors.grey[400] : Colors.grey[600] )),

                const SizedBox(height: 30),

                // 🔵 Email Field
                _label("Email"),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: emailController,
                  hint: "your.email@university.edu",
                  icon: Icons.email_outlined,
                ),

                const SizedBox(height: 20),

                // 🔵 Password Field
                _label("Password"),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: passwordController,
                  hint: "Enter your password",
                  isPassword: true,
                  icon: Icons.lock_outline,
                ),

                const SizedBox(height: 10),

                // 🔵 Forgot Password
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      // أضيفي منطق استعادة كلمة المرور لاحقاً هنا
                    },
                    child: Text("Forgot Password?", style: TextStyle(color: Theme.of(context).primaryColor,)),
                  ),
                ),

                const SizedBox(height: 20),

                // 🔵 Login Button
                SizedBox(
                  width: double.infinity,
                  height: 55, // زيادة الطول قليلاً ليكون مريحاً أكثر
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : loginUser,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor, // ✅ سيأخذ الأزرق الفاتح الجديد
                      foregroundColor: Colors.white, // ✅ لون النص
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      elevation: 2,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                        : const Text(
                        "Sign In",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // 🔵 Sign Up Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Don't have an account? ",
                      style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
                    ),
                    GestureDetector(
                      onTap: () {
                        // التوجه لشاشة اختيار الأدوار أولاً
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
                        );
                      },
                      child:  Text(
                        "Sign Up",
                        style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold),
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

  Widget _label(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w500)),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
  }) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return TextField(
      controller: controller,
      obscureText: isPassword,
      style: TextStyle(color: isDark ? Colors.white : Colors.black), // لون النص داخل الحقل
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: isDark ? Colors.grey[500] : Colors.grey[600]),
        prefixIcon: Icon(icon, color: Theme.of(context).primaryColor),
        filled: true,
        fillColor: isDark ? Colors.grey[900] : Colors.grey[200], // تغيير لون الحقل داخلياً
        contentPadding: const EdgeInsets.symmetric(horizontal: 15),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: isDark ? Colors.grey[800]! : Colors.blue),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
        ),
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../widgets/custom_app_bar.dart';
import '../../utils/app_themes.dart';

class RunnerRegisterScreen extends StatefulWidget {
  const RunnerRegisterScreen({super.key});

  @override
  State<RunnerRegisterScreen> createState() => _RunnerRegisterScreenState();
}

class _RunnerRegisterScreenState extends State<RunnerRegisterScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final phoneController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  bool _isObscure = true;

  // الدالة المعدلة بالكامل
  void registerRunner() async {
    String name = nameController.text.trim();
    String email = emailController.text.trim();
    String password = passwordController.text.trim();
    String confirmPassword = confirmPasswordController.text.trim();
    String phone = phoneController.text.trim();

    RegExp jordanPhoneRegex = RegExp(r'^7[789]\d{7}$');

    // 1. التحقق من الحقول الفارغة
    if (name.isEmpty || email.isEmpty || phone.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      _showSnackBar("Please fill in all fields ⚠️");
      return;
    }

    // 2. التحقق من مطابقة كلمة المرور (هذا ما كان ينقصك)
    if (password != confirmPassword) {
      _showSnackBar("Passwords do not match! ❌");
      return;
    }

    if (password.length < 6) {
      _showSnackBar("Password must be at least 6 characters 🔒");
      return;
    }

    // 3. التحقق من صيغة الهاتف
    if (!jordanPhoneRegex.hasMatch(phone)) {
      _showSnackBar("Invalid number. Enter 9 digits starting with 7");
      return;
    }

    try {
      // إظهار علامة التحميل
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator(color: Colors.blue)),
      );

      // إنشاء الحساب في Firebase Auth
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      String uid = userCredential.user!.uid;

      // حفظ بيانات الرنر في Firestore
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'uid': uid,
        'fullName': name,
        'email': email,
        'phone': "+962$phone",
        'role': "Runner",
        'createdAt': FieldValue.serverTimestamp(),
        'isApproved': false, // الرنر يحتاج موافقة أدمن
      });

      if (mounted) Navigator.pop(context); // إغلاق التحميل

      _showSuccessDialog();

    } on FirebaseAuthException catch (e) {
      if (mounted) Navigator.pop(context);
      // معالجة الأخطاء الشائعة
      if (e.code == 'email-already-in-use') {
        _showSnackBar("This email is already registered 📧");
      } else {
        _showSnackBar(e.message ?? "Authentication failed");
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      _showSnackBar("An error occurred: ${e.toString()}");
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Success! 🏃‍♂️", textAlign: TextAlign.center),
        content: const Text("Your account is created! Please wait for admin approval to start delivering."),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text("OK", style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: CustomAppBar(
        showBackButton: true,
        centerTitle: true,
        title: Text(
          "Create Account",
          style: TextStyle(
            color: Theme.of(context).primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: isDark ? Colors.grey[900] : const Color(0xFFE3F2FD),
              child: Icon(Icons.delivery_dining, size: 50, color: Theme.of(context).primaryColor),
            ),
            const SizedBox(height: 10),
            Text("Become a Runner", style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
            )),
            Text("Deliver orders and earn money", style: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey)),
            const SizedBox(height: 30),

            _buildField("Full Name", nameController, "Enter your full name"),
            _buildField("Email", emailController, "email@university.edu"),
            _buildPhoneField(),
            _buildPasswordField(),
            const SizedBox(height: 15),
            _buildConfirmPasswordField(),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: registerRunner,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text(
                  "Create Account",
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Already have an account? ",
                  style: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[700]),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Text(
                    "Sign In",
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          decoration: _inputStyle(hint),
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  Widget _buildPhoneField() {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Phone Number", style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          style: TextStyle(color: isDark ? Colors.white : Colors.black),
          decoration: _inputStyle("7X XXX XXXX").copyWith(
            prefixIcon: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              child: Text(
                "🇯🇴 +962",
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Password", style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          controller: passwordController,
          obscureText: _isObscure,
          decoration: _inputStyle("Create Password").copyWith(
            suffixIcon: IconButton(
              icon: Icon(_isObscure ? Icons.visibility : Icons.visibility_off, color: Theme.of(context).primaryColor),
              onPressed: () => setState(() => _isObscure = !_isObscure),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConfirmPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Confirm Password", style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          controller: confirmPasswordController,
          obscureText: _isObscure,
          decoration: _inputStyle("Repeat your password"),
        ),
      ],
    );
  }

  InputDecoration _inputStyle(String hint) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: isDark ? Colors.grey[500] : Colors.grey[600]),
      filled: true,
      fillColor: isDark ? const Color(0xFF1E1E1E) : Colors.grey[100],
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: isDark ? Colors.grey[800]! : Colors.transparent),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    phoneController.dispose();
    super.dispose();
  }
}
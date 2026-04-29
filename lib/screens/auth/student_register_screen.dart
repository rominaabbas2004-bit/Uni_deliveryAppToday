import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../widgets/custom_app_bar.dart';
import '../../utils/app_themes.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final phoneController = TextEditingController();
  final dietaryController = TextEditingController();

  final List<String> buildings = [
    "Engineering Building A", "Engineering Building C", "Engineering Building E",
    "Engineering Building M", "Engineering Building CH", "Engineering Building N",
    "Engineering Building G", "University Lake - البحيرة", "Main Library",
    "Admission & Registration", "Medical Building PH", "Medical Building P",
    "Medical Building D", "Medical Building N", "Medical Building M",
    "The Mall – Lecture Halls"
  ];

  String? selectedBuilding;
  String selectedRole = "Student";

  // دالة إظهار النافذة المنبثقة للتنبيهات
  void _showNotificationPrompt(String uid) {
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text("Stay Updated! 🔔",
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor)),
          content: const Text(
            "Would you like to receive updates about your orders and exclusive university offers?",
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () async {
                await _updateInitialNotifs(uid, false);
                if (mounted) Navigator.pop(context);
                _navigateToHome();
              },
              child: const Text("Not Now", style: TextStyle(color: Colors.grey)),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                await _updateInitialNotifs(uid, true);
                if (mounted) Navigator.pop(context);
                _navigateToHome();
              },
              child: const Text("Yes, Enable", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    });
  }

  Future<void> _updateInitialNotifs(String uid, bool status) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'order_notifications': status,
        'offers_notifications': status,
      });
    } catch (e) {
      debugPrint("Error updating initial notifications: $e");
    }
  }

  void _navigateToHome() {
    Navigator.pushReplacementNamed(context, '/studentHome');
  }

  // الدالة المعدلة بالكامل لحل مشكلة التسجيل والدخول
  void registerUser() async {
    // 1. التحقق من اختيار المبنى
    if (selectedBuilding == null) {
      _showSnackBar("Please select your favorite building ⚠️");
      return;
    }

    // 2. التحقق من مطابقة كلمة المرور (التعديل الجديد)
    if (passwordController.text != confirmPasswordController.text) {
      _showSnackBar("Passwords do not match! ❌");
      return;
    }

    if (passwordController.text.length < 6) {
      _showSnackBar("Password is too short (min 6 characters) 🔒");
      return;
    }

    // 3. التحقق من الهاتف
    String phone = phoneController.text.trim();
    RegExp jordanPhoneRegex = RegExp(r'^7[789]\d{7}$');

    if (phone.isEmpty) {
      _showSnackBar("Please enter your phone number 📞");
      return;
    } else if (!jordanPhoneRegex.hasMatch(phone)) {
      _showSnackBar("Invalid number. Enter 9 digits starting with 7 🇯🇴");
      return;
    }

    try {
      // إظهار علامة التحميل
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Center(child: CircularProgressIndicator(color: Theme.of(context).primaryColor)),
      );

      // إنشاء الحساب في Firebase Auth
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      String uid = userCredential.user!.uid;

      // حفظ البيانات في Firestore
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'uid': uid,
        'fullName': nameController.text.trim(),
        'email': emailController.text.trim(),
        'phone': "+962$phone",
        'role': "Student",
        'favoriteBuilding': selectedBuilding,
        'dietaryNotes': dietaryController.text.trim().isEmpty ? "None" : dietaryController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
        'order_notifications': true,
        'offers_notifications': false,
      });

      if (mounted) Navigator.pop(context); // إغلاق التحميل

      if (mounted) {
        _showNotificationPrompt(uid); // إظهار نافذة التنبيهات ثم الانتقال للهوم
      }

    } on FirebaseAuthException catch (e) {
      if (mounted) Navigator.pop(context); // إغلاق التحميل عند الخطأ

      // معالجة أخطاء الفايربيز بشكل مفصل
      String errorMsg = "Registration Failed";
      if (e.code == 'email-already-in-use') {
        errorMsg = "This email is already in use 📧";
      } else if (e.code == 'invalid-email') {
        errorMsg = "The email address is invalid ❌";
      } else if (e.code == 'weak-password') {
        errorMsg = "The password is too weak 🔒";
      }

      _showSnackBar(errorMsg);
    } catch (e) {
      if (mounted) Navigator.pop(context);
      _showSnackBar("An unexpected error occurred: ${e.toString()}");
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.redAccent.withOpacity(0.8),
    ));
  }

  InputDecoration inputStyle(String hint) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: isDark ? Colors.grey[500] : Colors.grey[600]),
      filled: true,
      fillColor: isDark ? const Color(0xFF1E1E1E) : Colors.grey[200],
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: isDark ? Colors.grey[800]! : Colors.blue.shade100),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
      ),
    );
  }

  Widget _buildJordanianPhoneField() {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.grey[200],
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: isDark ? Colors.grey[800]! : Colors.blue.shade100),
      ),
      child: TextField(
        controller: phoneController,
        style: TextStyle(color: isDark ? Colors.white : Colors.black),
        keyboardType: TextInputType.phone,
        maxLength: 9,
        decoration: InputDecoration(
          hintText: "7X XXX XXXX",
          hintStyle: TextStyle(color: isDark ? Colors.grey[500] : Colors.grey[600]),
          counterText: "",
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
          prefixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text("🇯🇴", style: TextStyle(fontSize: 20)),
              ),
              Text("+962 ", style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87
              )),
              Container(width: 1, height: 20, color: Colors.grey[400]),
              const SizedBox(width: 10),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: CustomAppBar(
        title: Text(
          "Create Account",
          style: TextStyle(
            color: Theme.of(context).primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        showBackButton: true,
        centerTitle: true,
      ),
      body: Scrollbar(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 10),
              const Text(
                "Join Us as Student",
                style: TextStyle(color: Colors.grey, fontSize: 18),
              ),
              const SizedBox(height: 20),
              _label("Full Name"),
              TextField(controller: nameController, decoration: inputStyle("John Doe")),
              const SizedBox(height: 15),
              _label("Email"),
              TextField(controller: emailController, decoration: inputStyle("your.email@university.edu")),
              const SizedBox(height: 15),
              _label("Phone Number"),
              _buildJordanianPhoneField(),
              const SizedBox(height: 15),
              _label("Password"),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: inputStyle("Create a password").copyWith(
                  suffixIcon: Icon(Icons.lock_outline, color: Theme.of(context).primaryColor),
                ),
              ),
              const SizedBox(height: 15),
              _label("Confirm Password"),
              TextField(
                controller: confirmPasswordController,
                obscureText: true,
                decoration: inputStyle("Confirm your password").copyWith(
                  suffixIcon: Icon(Icons.check_circle_outline, color: Theme.of(context).primaryColor),
                ),
              ),
              const SizedBox(height: 15),
              _label("Favorite Building"),
              DropdownButtonFormField<String>(
                value: selectedBuilding,
                dropdownColor: Theme.of(context).cardColor,
                decoration: inputStyle("Select Building"),
                icon: Icon(Icons.keyboard_arrow_down, color: Theme.of(context).primaryColor),
                items: buildings.map((b) => DropdownMenuItem(
                  value: b,
                  child: Text(b, style: TextStyle(fontSize: 13, color: Theme.of(context).textTheme.bodyLarge?.color)),
                )).toList(),
                onChanged: (val) => setState(() => selectedBuilding = val),
              ),
              const SizedBox(height: 15),
              _label("Food Allergies / Notes (Optional)"),
              TextField(controller: dietaryController, decoration: inputStyle("e.g. No nuts, Spicy")),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: registerUser,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 2,
                  ),
                  child: const Text(
                    "Create Account",
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _signInOption(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: TextStyle(
            fontWeight: FontWeight.w500,
            color: Theme.of(context).textTheme.bodyLarge?.color
        )),
      ),
    );
  }

  Widget _signInOption() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("Already have an account? "),
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Text("Sign In", style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    phoneController.dispose();
    dietaryController.dispose();
    super.dispose();
  }
}
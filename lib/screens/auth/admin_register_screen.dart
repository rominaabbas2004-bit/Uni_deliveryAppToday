import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../widgets/custom_app_bar.dart';
import '../../utils/app_themes.dart';

class AdminRegisterScreen extends StatefulWidget {
  const AdminRegisterScreen({super.key});

  @override
  State<AdminRegisterScreen> createState() => _AdminRegisterScreenState();
}

class _AdminRegisterScreenState extends State<AdminRegisterScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final businessNameController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool _isObscure = true;
  // الأنواع الجديدة: UniServices (للمطاعم والكافتيريات المدمجة) و SmallBusiness (للتسجيل الجديد)
  String _selectedCategory = "UniServices";
  String? _selectedBusinessName;
  String _smallBizType = "Food"; // نوع السمول بزنس الافتراضي

  // القوائم لخدمات الجامعة (مقسمة داخلياً)
  final List<String> universityCafeterias = ["Medical Cafeteria", "Engineering Cafeteria"];
  final List<String> privateRestaurants = ["The Camel", "Cloud", "BLK", "Shalamoneh", "Grasty", "Ta3meah"];

  void registerAdmin() async {
    // إذا كان UniServices نأخذ الاسم من الدروب داون، وإذا سمول بزنس نأخذ المكتوب يدوياً
    String finalBusinessName = _selectedCategory == "UniServices"
        ? (_selectedBusinessName ?? "")
        : businessNameController.text.trim();

    if (nameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        finalBusinessName.isEmpty ||
        phoneController.text.trim().isEmpty) {
      _showSnackBar("Please fill in all required fields ⚠️");
      return;
    }

    if (passwordController.text != confirmPasswordController.text) {
      _showSnackBar("Passwords do not match! ❌");
      return;
    }

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      String uid = userCredential.user!.uid;

      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'uid': uid,
        'fullName': nameController.text.trim(),
        'email': emailController.text.trim(),
        'phone': "+962${phoneController.text.trim()}",
        'businessName': finalBusinessName,
        'category': _selectedCategory,
        'businessSubType': _selectedCategory == "SmallBusiness" ? _smallBizType : "Official",
        'role': "Partner Admin",
        'isApproved': false, // يحتاج موافقة ليظهر عند الطلاب
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) Navigator.pop(context);
      _showSuccessDialog(finalBusinessName);

    } catch (e) {
      if (mounted) Navigator.pop(context);
      _showSnackBar(e.toString());
    }
  }

  void _showSuccessDialog(String businessName) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Registration Pending! ⏳", textAlign: TextAlign.center),
        content: Text("Your request for '$businessName' has been sent. Once approved, it will appear in the Student Home list."),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
              style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).primaryColor),
              child: const Text("Understood", style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("I want to register as:", style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Row(
          children: [
            _typeButton("UniServices", Icons.restaurant, "Cafeterias/Restaurants"),
            const SizedBox(width: 10),
            _typeButton("SmallBusiness", Icons.storefront, "Small Business"),
          ],
        ),
        const SizedBox(height: 25),
      ],
    );
  }

  Widget _typeButton(String type, IconData icon, String label) {
    bool isSelected = _selectedCategory == type;
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          _selectedCategory = type;
          _selectedBusinessName = null;
          businessNameController.clear();
        }),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Theme.of(context).primaryColor : (isDark ? Colors.grey[800] : Colors.grey[100]),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: isSelected ? Colors.white : Colors.grey, size: 18),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                    color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.grey[700]),
                    fontWeight: FontWeight.bold, fontSize: 13
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: CustomAppBar(
        title: Text("Partner Registration", style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold)),
        showBackButton: true, centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            const CircleAvatar(radius: 35, child: Icon(Icons.add_business, size: 40)),
            const SizedBox(height: 15),
            _buildTypeSelector(),

            _buildField("Owner Full Name", nameController, "Your Name"),
            _buildField("Email Address", emailController, "example@mail.com"),

            // --- منطق عرض الخيارات بناءً على الاختيار العلوي ---
            if (_selectedCategory == "UniServices") ...[
              const Align(alignment: Alignment.centerLeft, child: Text("Select Business Name", style: TextStyle(fontWeight: FontWeight.bold))),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedBusinessName,
                dropdownColor: isDark ? Colors.grey[900] : Colors.white,
                decoration: _inputStyle("Choose from list"),
                iconEnabledColor: Theme.of(context).primaryColor,
                items: [
                  // تقسيم داخلي (Header) للكافتيريات
                  const DropdownMenuItem(enabled: false, child: Text("--- University Cafeterias ---", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold))),
                  ...universityCafeterias.map((e) => DropdownMenuItem(value: e, child: Text(e))),
                  // تقسيم داخلي (Header) للمطاعم الخاصة
                  const DropdownMenuItem(enabled: false, child: Text("--- Private Restaurants ---", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold))),
                  ...privateRestaurants.map((e) => DropdownMenuItem(value: e, child: Text(e))),
                ],
                onChanged: (v) => setState(() => _selectedBusinessName = v),
              ),
            ] else ...[
              // قسم السمول بزنس
              _buildField("Business Name", businessNameController, "Enter your brand name"),
              const Align(alignment: Alignment.centerLeft, child: Text("Business Type", style: TextStyle(fontWeight: FontWeight.bold))),
              const SizedBox(height: 8),
              Row(
                children: [
                  Radio(value: "Food", groupValue: _smallBizType, onChanged: (v) => setState(() => _smallBizType = v.toString())),
                  const Text("Food/Drinks"),
                  Radio(value: "Other", groupValue: _smallBizType, onChanged: (v) => setState(() => _smallBizType = v.toString())),
                  const Text("Others"),
                ],
              ),
            ],

            const SizedBox(height: 15),
            _buildPhoneField(),
            _buildPasswordField("Password", passwordController),
            _buildPasswordField("Confirm Password", confirmPasswordController, showEye: false),

            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity, height: 55,
              child: ElevatedButton(
                onPressed: registerAdmin,
                style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).primaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                child: const Text("Register Business", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 25),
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
            const SizedBox(height: 20),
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
        TextField(controller: controller, decoration: _inputStyle(hint)),
        const SizedBox(height: 15),
      ],
    );
  }

  Widget _buildPhoneField() {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Contact Number", style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          style: TextStyle(color: isDark ? Colors.white : Colors.black),
          decoration: _inputStyle("7XXXXXXXX").copyWith(
            prefixIcon: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              child: Text("🇯🇴 +962", style: TextStyle(color: isDark ? Colors.white : Colors.black, fontWeight: FontWeight.bold)),
            ),
          ),
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  Widget _buildPasswordField(String label, TextEditingController controller, {bool showEye = true}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: _isObscure,
          decoration: _inputStyle("Enter $label").copyWith(
            suffixIcon: showEye ? IconButton(
              icon: Icon(_isObscure ? Icons.visibility : Icons.visibility_off, color: Theme.of(context).primaryColor),
              onPressed: () => setState(() => _isObscure = !_isObscure),
            ) : null,
          ),
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  InputDecoration _inputStyle(String hint) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return InputDecoration(
      hintText: hint, filled: true,
      fillColor: isDark ? Colors.grey[900] : Colors.grey[100],
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2)),
    );
  }

  @override
  void dispose() {
    nameController.dispose(); emailController.dispose(); phoneController.dispose();
    businessNameController.dispose(); passwordController.dispose(); confirmPasswordController.dispose();
    super.dispose();
  }
}
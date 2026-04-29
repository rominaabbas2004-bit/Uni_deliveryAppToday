import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../widgets/custom_app_bar.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

final List<String> uniBuildings = [
  "Engineering Building A", "Engineering Building C", "Engineering Building E",
  "Engineering Building M", "Engineering Building CH", "Engineering Building N",
  "Engineering Building G", "University Lake - البحيرة", "Main Library",
  "Admission & Registration", "Medical Building PH", "Medical Building P",
  "Medical Building D", "Medical Building N", "Medical Building M",
  "The Mall – Lecture Halls"
];

class _EditProfileScreenState extends State<EditProfileScreen> {
  final user = FirebaseAuth.instance.currentUser;
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  String? _selectedBuilding; // تغيير من Controller إلى String للـ Dropdown
  final _dietaryController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  _loadUserData() async {
    setState(() => _isLoading = true);
    var ds = await FirebaseFirestore.instance.collection('users').doc(user!.uid).get();
    if (ds.exists) {
      var data = ds.data()!;
      setState(() {
        _nameController.text = data['fullName'] ?? data['name'] ?? "";

        // معالجة رقم الهاتف لعرضه بدون المفتاح الدولي
        String phone = data['phone'] ?? "";
        if (phone.startsWith('+962')) {
          _phoneController.text = phone.replaceFirst('+962', '');
        } else {
          _phoneController.text = phone;
        }

        // معالجة المبنى المختار
        String? building = data['favoriteBuilding'];
        if (uniBuildings.contains(building)) {
          _selectedBuilding = building;
        }

        _dietaryController.text = data['dietaryNotes'] ?? "";
      });
    }
    setState(() => _isLoading = false);
  }

  _updateProfile() async {
    // التحقق من صحة الرقم الأردني (9 أرقام تبدأ بـ 7)
    String phone = _phoneController.text.trim();
    RegExp jordanPhoneRegex = RegExp(r'^7[789]\d{7}$');

    if (!jordanPhoneRegex.hasMatch(phone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid Jordanian number (9 digits starting with 7)"), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await FirebaseFirestore.instance.collection('users').doc(user!.uid).update({
        'fullName': _nameController.text.trim(),
        'phone': "+962$phone", // حفظ الرقم بالصيغة الدولية
        'favoriteBuilding': _selectedBuilding, // حفظ المبنى المختار من القائمة
        'dietaryNotes': _dietaryController.text.trim(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profile updated successfully! ✅"), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        showBackButton: true, // للسماح للمستخدم بالعودة لملفه الشخصي
        centerTitle: true,    // العنوان في المنتصف تماماً
        title: const Text(
          "Update Profile",
          style: TextStyle(
            color: Color(0xFF343485), // الكحلي الموحد لبراند التطبيق
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF343485)))
          : SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Center(
              child: CircleAvatar(
                radius: 50,
                backgroundColor: const Color(0xFF343485).withOpacity(0.1),
                child: const Icon(Icons.person, size: 60, color: Color(0xFF343485)),
              ),
            ),
            const SizedBox(height: 40),
            const Text("Contact Information", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),

            _buildField(_nameController, "Full Name", Icons.person_outline),
            const SizedBox(height: 15),

            // حقل الهاتف الاحترافي الجديد
            _buildJordanianPhoneField(),

            const SizedBox(height: 30),
            const Text("Delivery Preferences", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),

            // تحويل المبنى إلى Dropdown
            _buildBuildingDropdown(),

            const SizedBox(height: 15),
            _buildField(
              _dietaryController,
              "Dietary Notes / Allergies",
              Icons.warning_amber_rounded,
              hint: "e.g., No spicy food, nut allergy",
            ),

            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _updateProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF343485),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text("Save Changes", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // ويدجت حقل الهاتف مع المفتاح الدولي
  Widget _buildJordanianPhoneField() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(15),
      ),
      child: TextField(
        controller: _phoneController,
        keyboardType: TextInputType.phone,
        maxLength: 9,
        decoration: InputDecoration(
          counterText: "",
          prefixIcon: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("🇯🇴 +962 ", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                Container(width: 1, height: 20, color: Colors.grey[300]),
              ],
            ),
          ),
          labelText: "Phone Number",
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }

  // ويدجت الـ Dropdown لاختيار المبنى
  Widget _buildBuildingDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(15),
      ),
      child: DropdownButtonFormField<String>(
        value: _selectedBuilding,
        icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF343485)),
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.location_on_outlined, color: Color(0xFF343485), size: 22),
          labelText: "Favorite Building",
          border: InputBorder.none,
        ),
        items: uniBuildings.map((b) => DropdownMenuItem(value: b, child: Text(b, style: const TextStyle(fontSize: 13)))).toList(),
        onChanged: (val) => setState(() => _selectedBuilding = val),
      ),
    );
  }

  Widget _buildField(TextEditingController controller, String label, IconData icon, {String? hint, TextInputType keyboardType = TextInputType.text}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(15),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: const Color(0xFF343485), size: 22),
          labelText: label,
          hintText: hint,
          labelStyle: const TextStyle(fontSize: 14, color: Colors.grey),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        ),
      ),
    );
  }
}
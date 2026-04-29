import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'edit_profile_screen.dart';
import '../order/order_history_screen.dart';
import 'notifications_screen.dart';
import 'help_support_screen.dart';
import 'settings_screen.dart';
import '../auth/login_screen.dart';
import '../../widgets/custom_app_bar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final user = FirebaseAuth.instance.currentUser;

  // دالة جلب عدد الطلبات
  Future<int> getUserOrdersCount(String uid) async {
    try {
      var querySnapshot = await FirebaseFirestore.instance
          .collection('orders')
          .where('userId', isEqualTo: uid)
          .get();
      return querySnapshot.docs.length;
    } catch (e) {
      return 0;
    }
  }

  // دالة لتحديث الصفحة
  Future<void> _refreshData() async {
    setState(() {});
  }

  // دالة تسجيل الخروج النهائية
  Future<void> _signOut() async {
    try {
      await FirebaseAuth.instance.signOut();
      if (mounted) {
        // استخدام pushAndRemoveUntil لضمان مسح كل الشاشات السابقة وتوجيهه للـ Login
        Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
              (route) => false,
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error logging out: $e")),
      );
    }
  }

  // نافذة تأكيد تسجيل الخروج
  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Log Out"),
        content: const Text("Are you sure you want to log out?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // إغلاق الدايلوج
              _signOut(); // تنفيذ الخروج
            },
            child: const Text("Log Out", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: CustomAppBar(
        showBackButton: false, // شاشة رئيسية في التنقل لا تحتاج لزر رجوع
        centerTitle: true,     // لجعل العنوان في المنتصف تماماً
        title: const Text(
          "My Profile",
          style: TextStyle(
            color: Color(0xFF343485), // الكحلي الموحد
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: const Color(0xFF343485),
        child: FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance.collection('users').doc(user?.uid).get(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            String name = "User";
            if (snapshot.hasData && snapshot.data!.exists) {
              var data = snapshot.data!.data() as Map<String, dynamic>;
              name = data['fullName'] ?? data['name'] ?? "User";
            }

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  _buildProfileHeader(name, user?.email ?? "No Email"),
                  const SizedBox(height: 25),
                  FutureBuilder<int>(
                    future: getUserOrdersCount(user?.uid ?? ""),
                    builder: (context, orderSnapshot) {
                      String count = orderSnapshot.connectionState == ConnectionState.waiting
                          ? ".."
                          : (orderSnapshot.data?.toString() ?? "0");

                      return _buildStatItem(count, "Total Orders");
                    },
                  ),
                  const SizedBox(height: 30),
                  _buildProfileOption(Icons.person_outline, "Edit Profile", () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const EditProfileScreen()),
                    ).then((_) => setState(() {}));
                  }),
                  _buildProfileOption(Icons.history, "Orders History", () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const OrderHistoryScreen()),
                    );
                  }),
                  _buildProfileOption(Icons.notifications_none, "Notifications", () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const NotificationsScreen()),
                    );
                  }),
                  _buildProfileOption(Icons.help_outline, "Help & Support", () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const HelpSupportScreen()),
                    );
                  }),
                  _buildProfileOption(Icons.settings_outlined, "Settings", () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const SettingsScreen()),
                    );
                  }),
                  const SizedBox(height: 20),
                  // تم تعديل زر تسجيل الخروج هنا لاستدعاء الدايلوج
                  _buildProfileOption(Icons.logout, "Log Out", () {
                    _showLogoutDialog();
                  }, isLogout: true),
                  const SizedBox(height: 30),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // بقية الـ Widgets (Headers, Items, Options) كما هي بدون أي تغيير
  Widget _buildProfileHeader(String name, String email) {
    String getInitials(String name) {
      List<String> names = name.trim().split(" ");
      String initials = "";
      if (names.isNotEmpty && names[0].isNotEmpty) initials += names[0][0];
      if (names.length > 1 && names[1].isNotEmpty) initials += names[1][0];
      return initials.toUpperCase();
    }

    return Column(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundColor: const Color(0xFF343485).withOpacity(0.1),
          child: Text(
            getInitials(name).isEmpty ? "U" : getInitials(name),
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF343485)),
          ),
        ),
        const SizedBox(height: 15),
        Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        Text(email, style: const TextStyle(color: Colors.grey, fontSize: 14)),
      ],
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF343485))),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildProfileOption(IconData icon, String title, VoidCallback onTap, {bool isLogout = false}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isLogout ? Colors.red.withOpacity(0.1) : Colors.grey[100],
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: isLogout ? Colors.red : const Color(0xFF343485), size: 22),
        ),
        title: Text(title, style: TextStyle(
          color: isLogout ? Colors.red : Colors.black87,
          fontWeight: FontWeight.w500,
          fontSize: 15,
        )),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}
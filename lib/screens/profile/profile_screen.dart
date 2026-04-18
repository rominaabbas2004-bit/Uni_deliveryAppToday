import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // 1. دالة لجلب عدد الطلبات الخاصة بالمستخدم الحالي من Firestore
  Future<int> getUserOrdersCount(String uid) async {
    try {
      var querySnapshot = await FirebaseFirestore.instance
          .collection('orders')
          .where('userId', isEqualTo: uid)
          .get();
      return querySnapshot.docs.length;
    } catch (e) {
      debugPrint("Error fetching orders count: $e");
      return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("My Profile", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance.collection('users').doc(user?.uid).get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          String name = "User";
          if (snapshot.hasData && snapshot.data!.exists) {
            var data = snapshot.data!.data() as Map<String, dynamic>;
            name = data['fullName'] ?? "User";
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 20),
                // الهيدر (الصورة، الاسم، الإيميل)
                _buildProfileHeader(name, user?.email ?? "No Email"),

                const SizedBox(height: 25),

                // 2. استخدام FutureBuilder لعرض عدد الطلبات الحقيقي
                FutureBuilder<int>(
                  future: getUserOrdersCount(user!.uid),
                  builder: (context, orderSnapshot) {
                    String count = orderSnapshot.connectionState == ConnectionState.waiting
                        ? ".."
                        : (orderSnapshot.data?.toString() ?? "0");

                    return Center(
                      child: _buildStatItem(count, "Total Orders"),
                    );
                  },
                ),

                const SizedBox(height: 30),

                // قائمة الخيارات
              // ابحثي عن هذا السطر في كودك وغيريه ليصبح هكذا:
              _buildProfileOption(Icons.person_outline, "Edit Profile", () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const EditProfileScreen()),
                );
              }),
                _buildProfileOption(Icons.location_on_outlined, "Delivery Address", () {}),
                _buildProfileOption(Icons.payment_outlined, "Payment Methods", () {}),
                _buildProfileOption(Icons.history, "Orders History", () {}),
                _buildProfileOption(Icons.notifications_none, "Notifications", () {}),
                _buildProfileOption(Icons.help_outline, "Help & Support", () {}),
                _buildProfileOption(Icons.settings_outlined, "Settings", () {}),

                const SizedBox(height: 20),

                // تسجيل الخروج
                _buildProfileOption(Icons.logout, "Log Out", () async {
                  await FirebaseAuth.instance.signOut();
                  if (context.mounted) {
                    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                  }
                }, isLogout: true),
                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }

  // دالة بناء الهيدر مع الحروف الأولى من الاسم
  Widget _buildProfileHeader(String name, String email) {
    String getInitials(String name) {
      List<String> names = name.split(" ");
      String initials = "";
      if (names.isNotEmpty && names[0].isNotEmpty) initials += names[0][0];
      if (names.length > 1 && names[1].isNotEmpty) initials += names[1][0];
      return initials.toUpperCase();
    }

    return Column(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundColor: Colors.blue.withOpacity(0.1),
          child: Text(
            getInitials(name).isEmpty ? "U" : getInitials(name),
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blue),
          ),
        ),
        const SizedBox(height: 15),
        Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        Text(email, style: const TextStyle(color: Colors.grey, fontSize: 14)),
      ],
    );
  }

  // دالة بناء عنصر الإحصائيات (عدد الطلبات)
  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14, letterSpacing: 0.5)),
      ],
    );
  }

  // دالة بناء خيارات القائمة
  Widget _buildProfileOption(IconData icon, String title, VoidCallback onTap, {bool isLogout = false}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isLogout ? Colors.red.withOpacity(0.1) : Colors.grey[100],
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: isLogout ? Colors.red : Colors.black87, size: 22),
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
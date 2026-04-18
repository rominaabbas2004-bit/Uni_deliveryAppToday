import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'available_orders_screen.dart';
import 'active_deliveries_screen.dart';
import '../auth/login_screen.dart';
import '../home/student_home.dart';

class RunnerHomeScreen extends StatelessWidget {
  const RunnerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Runner Dashboard",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              // هذا السطر يمسح كل سجل الصفحات ويفتح شاشة البداية (Login/Register)
              // استبدلي 'LoginScreen' باسم كلاس شاشة تسجيل الدخول عندك
              Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                      (route) => false
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView( // أضفت هذا لضمان عدم حدوث Overflow عند إضافة بطاقات أكثر
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Welcome, Runner!",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                "Ready to deliver some joy?",
                style: TextStyle(color: Colors.grey[600], fontSize: 16),
              ),
              const SizedBox(height: 30),

              // بطاقة الطلبات المتاحة
              _buildDashboardCard(
                context,
                title: "Available Orders",
                subtitle: "Check and accept new orders",
                icon: Icons.shopping_bag_outlined,
                color: Colors.blue,
                onTap: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AvailableOrdersScreen())
                  );
                },
              ),

              const SizedBox(height: 20),

              // بطاقة طلباتي النشطة
              _buildDashboardCard(
                context,
                title: "My Active Deliveries",
                subtitle: "Orders you are currently delivering",
                icon: Icons.delivery_dining,
                color: Colors.orange,
                onTap: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ActiveDeliveriesScreen())
                  );
                },
              ),

              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 20),

              // --- البطاقة الجديدة: التحويل لوضع الطالب ---
              _buildDashboardCard(
                context,
                title: "Switch to Student Mode",
                subtitle: "Order food for yourself",
                icon: Icons.person_outline,
                color: Colors.purple, // لون مميز للتمييز بين الأوضاع
                onTap: () {
                  //Navigator.push(
                  //    context,
                  //    MaterialPageRoute(builder: (context) => const StudentHomeScreen())
                  //);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardCard(BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 5)
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 5),
                  Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
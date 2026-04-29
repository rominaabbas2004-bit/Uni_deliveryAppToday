import 'package:flutter/material.dart';

// 1. استيراد الملفات الثلاثة التي أنشأناها
import 'student_register_screen.dart'; // تأكدي من كتابة اسم الملف الصحيح هنا
import 'runner_register_screen.dart';
import 'admin_register_screen.dart';
import '../../widgets/custom_app_bar.dart';
import '../../utils/app_themes.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryBlue = Color(0xFF2196F3);
    const Color runnerOrange = Colors.orange;
    const Color adminGreen = Colors.green;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      // 🔵 استدعاء القالب الجديد (سيظهر باللون الأزرق الفاتح والزوايا المنحنية تلقائياً)
      appBar: const CustomAppBar(
        // مررنا نص العنوان كـ Text Widget لأننا غيرنا نوع الـ title في القالب
        title: Text(
          "Get Started",
          style: TextStyle(
            color: Color(0xFF343485), // الكحلي الموحد
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        showBackButton: true, // تفعيل سهم الرجوع الموحد
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Text(
              "I am a...",
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.bodyLarge?.color // لون النص حسب الثيم
              ),
            ),
            Text(
              "Select your role to continue registration",
              style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark ? Colors.grey[400] : Colors.grey[600]
              ),
            ),
            const SizedBox(height: 30),

            // خيار الطالب - يفتح StudentRegisterScreen
            _buildRoleCard(
              context,
              title: "Student",
              subtitle: "Order food and get it delivered",
              icon: Icons.person,
              color: primaryBlue,
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const RegisterScreen())
              ),
            ),

            // خيار الرنر - يفتح RunnerRegisterScreen
            _buildRoleCard(
              context,
              title: "Runner (Order Deliverer) ",
              subtitle: "Earn money by delivering orders",
              icon: Icons.delivery_dining,
              color: runnerOrange,
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const RunnerRegisterScreen())
              ),
            ),

            // خيار أدمن الكافيتريا - يفتح AdminRegisterScreen
            _buildRoleCard(
              context,
              title: "Admin",
              subtitle: "Manage your cafeteria or small business ",
              icon: Icons.storefront,
              color: adminGreen,
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AdminRegisterScreen())
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleCard(
      BuildContext context, {
        required String title,
        required String subtitle,
        required IconData icon,
        required Color color,
        required VoidCallback onTap,
      }) {
    // فحص إذا كان الجهاز في وضع الدارك مود
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            // إذا دارك مود نستخدم رمادي غامق جداً، وإذا لايت مود نستخدم الأبيض
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.3 : 0.05), // تقوية الظل في الدارك مود
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(0.1),
                radius: 25,
                child: Icon(icon, color: color, size: 30),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black, // لون العنوان
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                          color: isDark ? Colors.grey[400] : Colors.grey[600], // لون النص الفرعي
                          fontSize: 13
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 16, color: isDark ? Colors.white54 : Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
  }

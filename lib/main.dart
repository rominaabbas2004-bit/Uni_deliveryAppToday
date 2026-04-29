import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/role_selection_screen.dart';
import 'screens/auth/student_register_screen.dart';
import 'screens/auth/runner_register_screen.dart';
import 'screens/auth/admin_register_screen.dart';
import 'widgets/main_wrapper.dart';
import 'screens/auth/auth_gate.dart';
import 'screens/home/student_home.dart';
import 'screens/runner/runner_home.dart';
import 'utils/app_themes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Uni Delivery',
      theme: AppThemes.lightTheme, // الثيم الفاتح
      darkTheme: AppThemes.darkTheme, // الثيم الداكن
      themeMode: ThemeMode.system, // يتبع إعدادات جهاز المستخدم تلقائياً (رهيبة في العرض!)
      home: const AuthGate(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/roleSelection': (context) => const RoleSelectionScreen(),
        '/studentRegister': (context) => const RegisterScreen(),
        '/runnerRegister': (context) => const RunnerRegisterScreen(),
        '/adminRegister': (context) => const AdminRegisterScreen(),

        '/studentHome': (context) => const StudentHomeScreen(),

        '/mainWrapper': (context) => const MainWrapper(),

        // 🔴 تعطيل المسارات التي لم تُنشأ ملفاتها بعد لتجنب الخطأ
         '/runnerHome': (context) => const RunnerHomeScreen(),
        // '/adminHome': (context) => const AdminHomeScreen(),
        // '/sboHome': (context) => const SBOHomeScreen(),
      },
    );
  }
}


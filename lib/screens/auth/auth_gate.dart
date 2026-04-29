import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../widgets/main_wrapper.dart';
import 'login_screen.dart';
import '../runner/runner_home.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance.collection('users').doc(snapshot.data!.uid).get(),
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return Scaffold(
                  backgroundColor: Theme.of(context).scaffoldBackgroundColor, // يضمن خلفية سوداء في الدارك مود
                  body: Center(
                    child: CircularProgressIndicator(
                      color: Theme.of(context).primaryColor, // يستخدم اللون الأخضر الخاص بكِ
                    ),
                  ),
                );
              }

              if (userSnapshot.hasData && userSnapshot.data!.exists) {
                String role = userSnapshot.data!.get('role');

                if (role == "Student") return const MainWrapper();

                // حل مؤقت للشاشات التي لم يتم إنشاؤها بعد لكي لا يظهر خطأ أحمر
                if (role == "Runner") return const RunnerHomeScreen();
                if (role == "Cafeteria Admin")
                  return const Scaffold(body: Center(child: Text("Admin Home Screen")));
              }

              return const LoginScreen();
            },
          );
        }
        return const LoginScreen();
      },
    );
  }
}
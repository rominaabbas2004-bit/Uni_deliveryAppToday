import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../widgets/custom_app_bar.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: CustomAppBar(
        showBackButton: true, // للسماح بالرجوع لشاشة البروفايل الرئيسية
        centerTitle: true,    // العنوان في المنتصف
        title: const Text(
          "Notifications",
          style: TextStyle(
            color: Color(0xFF343485), // الكحلي الموحد
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      // استخدام StreamBuilder لجعل الصفحة حية وتستجيب للتغييرات فوراً في Firestore
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('notifications')
            .where('userId', isEqualTo: user?.uid)
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF343485)));
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_off_outlined, size: 60, color: Colors.grey),
                  SizedBox(height: 10),
                  Text("No notifications yet", style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var notificationData = snapshot.data!.docs[index].data() as Map<String, dynamic>;

              // معالجة الوقت والتاريخ
              Timestamp? t = notificationData['timestamp'] as Timestamp?;
              String timeAgo = t != null
                  ? _formatTimestamp(t.toDate())
                  : "Just now";

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 4)
                    )
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildNotificationIcon(notificationData['type'] ?? 'info'),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              notificationData['title'] ?? 'Notification',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)
                          ),
                          const SizedBox(height: 5),
                          Text(
                              notificationData['body'] ?? '',
                              style: TextStyle(color: Colors.grey[600], fontSize: 12)
                          ),
                          const SizedBox(height: 10),
                          Text(
                              timeAgo,
                              style: TextStyle(color: Colors.grey[400], fontSize: 10)
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  // دالة لتنسيق الوقت بشكل ذكي (منذ متى)
  String _formatTimestamp(DateTime dateTime) {
    final Duration diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) return "Just now";
    if (diff.inMinutes < 60) return "${diff.inMinutes} mins ago";
    if (diff.inHours < 24) return "${diff.inHours} hours ago";
    return DateFormat('MMM d, h:mm a').format(dateTime);
  }

  Widget _buildNotificationIcon(String type) {
    IconData icon;
    Color color;

    switch (type) {
      case 'success':
        icon = Icons.check_circle_outline;
        color = Colors.green;
        break;
      case 'promo':
        icon = Icons.local_offer_outlined;
        color = Colors.orange;
        break;
      case 'warning':
        icon = Icons.warning_amber_rounded;
        color = Colors.red;
        break;
      default:
        icon = Icons.info_outline;
        color = Colors.blue;
    }

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}
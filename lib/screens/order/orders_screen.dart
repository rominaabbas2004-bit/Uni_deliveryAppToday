import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'order_tracking_screen.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("My Orders", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('userId', isEqualTo: user?.uid)
            .orderBy('orderDate', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No orders found"));
          }

          return ListView.builder(
            physics: const BouncingScrollPhysics(),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var orderDoc = snapshot.data!.docs[index];
              var orderData = orderDoc.data() as Map<String, dynamic>;

              Timestamp? t = orderData['orderDate'] as Timestamp?;
              String formattedDate = "N/A";
              if (t != null) {
                DateTime date = t.toDate();
                formattedDate = DateFormat('MMM d, h:mm a').format(date);
              }

              List<dynamic> items = orderData['items'] ?? [];
              String status = orderData['status'] ?? "Pending";

              // تحديد اللون بناءً على حالة الطلب (نفس ألوان Figma)
              Color statusColor = status == "Delivered" || status == "Completed"
                  ? Colors.green
                  : const Color(0xFF343485);

              return GestureDetector(
                onTap: () {
                  // الانتقال لصفحة التتبع عند الضغط على الكارت
                  Navigator.push(
                    context,
                     MaterialPageRoute(
                      builder: (context) => OrderTrackingScreen(orderId: orderDoc.id),
                     ),
                   );
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Order #${orderDoc.id.substring(0, 5).toUpperCase()}",
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(radius: 4, backgroundColor: statusColor),
                                const SizedBox(width: 6),
                                Text(
                                  status,
                                  style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(formattedDate, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                      const Divider(height: 30),

                      // قائمة الوجبات
                      ...items.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
                                child: Text("${item['quantity']}x", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                              ),
                              const SizedBox(width: 12),
                              Text("${item['name']}", style: TextStyle(color: Colors.grey[800], fontSize: 14, fontWeight: FontWeight.w500)),
                              const Spacer(),
                              if (item['size'] != null) // عرض الحجم إذا وجد (S, M, L)
                                Text("${item['size']}", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            ],
                          ),
                        );
                      }).toList(),

                      const Divider(height: 30),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Total Price", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
                          Text(
                            "${orderData['totalPrice']} JD",
                            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFF343485)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Align(
                        alignment: Alignment.centerRight,
                        child: Text("Tap to track order →", style: TextStyle(color: Colors.blue, fontSize: 12, fontWeight: FontWeight.w600)),
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
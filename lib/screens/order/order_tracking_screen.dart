import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OrderTrackingScreen extends StatelessWidget {
  final String orderId;

  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Column(
          children: [
            const Text("Order Tracking", style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
            Text("Order #$orderId", style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('orders').doc(orderId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Order not found"));
          }

          var orderData = snapshot.data!.data() as Map<String, dynamic>;
          String status = orderData['status'] ?? "Pending";
          String runnerName = orderData['runnerName'] ?? "Searching for Runner...";

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // --- 🗺️ الجزء الخاص بالخريطة (صورة مؤقتة كما في التصميم) ---
                Container(
                  height: 250,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(20),
                    image: const DecorationImage(
                      image: NetworkImage('https://via.placeholder.com/400x250?text=Map+View'),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                      child: const Text("Estimated arrival: 15-20 min", style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // --- 🏃 كارت المندوب (Runner Card) ---
                _buildRunnerCard(runnerName),

                const SizedBox(height: 20),

                // --- 📍 تتبع حالة الطلب (Order Status Timeline) ---
                _buildStatusTimeline(status),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRunnerCard(String name) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.blue[100],
            child: Text(name[0].toUpperCase(), style: const TextStyle(color: Color(0xFF343485))),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const Text("Your Runner", style: TextStyle(color: Colors.grey, fontSize: 13)),
              ],
            ),
          ),
          IconButton(
            onPressed: () {}, // كود الاتصال
            icon: const Icon(Icons.phone, color: Colors.blue),
            style: IconButton.styleFrom(backgroundColor: Colors.blue[50]),
          )
        ],
      ),
    );
  }

  Widget _buildStatusTimeline(String currentStatus) {
    List<Map<String, dynamic>> stages = [
      {"status": "Order Placed", "icon": Icons.receipt_long, "key": "Pending"},
      {"status": "Preparing", "icon": Icons.soup_kitchen, "key": "Preparing"},
      {"status": "On the Way", "icon": Icons.delivery_dining, "key": "On the Way"},
      {"status": "Delivered", "icon": Icons.check_circle, "key": "Delivered"},
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: stages.map((stage) {
          int index = stages.indexOf(stage);
          bool isCompleted = _isStageCompleted(currentStatus, stage['key']);
          return _buildStatusStep(
            stage['status'],
            stage['icon'],
            isCompleted,
            index != stages.length - 1,
          );
        }).toList(),
      ),
    );
  }

  bool _isStageCompleted(String current, String stageKey) {
    // منطق بسيط لتحديد المراحل المكتملة بناءً على الحالة الحالية
    List<String> order = ["Pending", "Preparing", "On the Way", "Delivered"];
    return order.indexOf(current) >= order.indexOf(stageKey);
  }

  Widget _buildStatusStep(String title, IconData icon, bool isDone, bool showLine) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(icon, color: isDone ? Colors.green : Colors.grey[300], size: 28),
            if (showLine)
              Container(width: 2, height: 40, color: isDone ? Colors.green : Colors.grey[200]),
          ],
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: isDone ? Colors.black : Colors.grey)),
              Text(isDone ? "Completed" : "Waiting...", style: TextStyle(color: isDone ? Colors.green : Colors.grey, fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }
}
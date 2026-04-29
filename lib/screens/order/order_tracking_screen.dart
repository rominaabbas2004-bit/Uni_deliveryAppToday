import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../widgets/custom_app_bar.dart';
import '../../utils/app_themes.dart';

class OrderTrackingScreen extends StatelessWidget {
  final String orderId;

  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      // AppBar شفاف وأنيق
      appBar: CustomAppBar(
        showBackButton: true, // للسماح للمستخدم بالعودة لتفاصيل الطلب
        centerTitle: true,    // لجعل العنوان في المنتصف
        title: Text(
          "Track Your Order",
          style: TextStyle(
            color: Theme.of(context).primaryColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      extendBodyBehindAppBar: false,
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('orders').doc(orderId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: Theme.of(context).primaryColor));
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Order not found"));
          }

          var orderData = snapshot.data!.data() as Map<String, dynamic>;
          String status = orderData['status'] ?? "Pending";
          String runnerName = orderData['runnerName'] ?? "Finding a Runner...";

          return Column(
            children: [
              // 1. الجزء العلوي: حالة الطلب الحالية بشكل بصري - تم تمرير context
              _buildTopStatusHeader(context, status),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      // 2. كارت المندوب المحسن - تم تمرير context
                      _buildEnhancedRunnerCard(context, runnerName, status),

                      const SizedBox(height: 25),
                      // 3. التايملاين بتصميم عصري (Vertical Stepper) - تم تمرير context
                      _buildModernTimeline(context, status),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTopStatusHeader(BuildContext context, String status) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
      ),
      child: Column(
        children: [
          Icon(Icons.delivery_dining, size: 60, color: Theme.of(context).primaryColor),
          const SizedBox(height: 10),
          Text(
            status == "Pending" ? "We've received your order" :
            status == "Preparing" ? "Chef is cooking..." :
            status == "On the Way" ? "Runner is nearby!" : "Order Delivered!",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Theme.of(context).textTheme.bodyLarge?.color),
          ),
          const SizedBox(height: 5),
          Text("Estimated arrival: 10-15 mins", style: TextStyle(color: Theme.of(context).hintColor, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildEnhancedRunnerCard(BuildContext context, String name, String status) {
    bool hasRunner = name != "Searching for Runner..." && name != "Finding a Runner...";

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                child: hasRunner
                    ? Text(
                  name[0].toUpperCase(),
                  style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 20
                  ),
                )
                    : Icon(
                    Icons.person_search_rounded,
                    color: Theme.of(context).primaryColor,
                    size: 30
                ),
              ),
              if (hasRunner)
                const CircleAvatar(
                    radius: 8,
                    backgroundColor: Colors.green,
                    child: Icon(Icons.check, size: 10, color: Colors.white)
                ),
            ],
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).textTheme.bodyLarge?.color)),
                Text(hasRunner ? "Professional Runner" : "Please wait...", style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12)),
              ],
            ),
          ),
          if (hasRunner)
            IconButton(
              onPressed: () {},
              icon: Icon(Icons.chat_bubble_outline, color: Theme.of(context).primaryColor),
              style: IconButton.styleFrom(backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1), padding: const EdgeInsets.all(12)),
            ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.phone_in_talk_outlined, color: Colors.green),
            style: IconButton.styleFrom(backgroundColor: Colors.green.withOpacity(0.1), padding: const EdgeInsets.all(12)),
          ),
        ],
      ),
    );
  }

  Widget _buildModernTimeline(BuildContext context, String currentStatus) {
    List<Map<String, dynamic>> stages = [
      {"title": "Order Confirmed", "desc": "We are processing your order", "key": "Pending"},
      {"title": "Preparing", "desc": "Your meal is being prepared", "key": "Preparing"},
      {"title": "On the Way", "desc": "Runner is heading to your location", "key": "On the Way"},
      {"title": "Delivered", "desc": "Enjoy your meal!", "key": "Delivered"},
    ];

    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: stages.map((stage) {
          int index = stages.indexOf(stage);
          bool isDone = _isStageCompleted(currentStatus, stage['key']);

          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDone ? Colors.green : Theme.of(context).dividerColor.withOpacity(0.1),
                      ),
                      child: Icon(isDone ? Icons.check : Icons.circle, size: 14, color: isDone ? Colors.white : Theme.of(context).disabledColor),
                    ),
                    if (index != stages.length - 1)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: isDone ? Colors.green : Theme.of(context).dividerColor.withOpacity(0.1),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(stage['title'],
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: isDone ? Theme.of(context).textTheme.bodyLarge?.color : Theme.of(context).disabledColor
                            )),
                        const SizedBox(height: 4),
                        Text(stage['desc'],
                            style: TextStyle(
                                fontSize: 12,
                                color: isDone ? Theme.of(context).textTheme.bodySmall?.color : Theme.of(context).hintColor
                            )),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  bool _isStageCompleted(String current, String stageKey) {
    List<String> order = ["Pending", "Preparing", "On the Way", "Delivered"];
    return order.indexOf(current) >= order.indexOf(stageKey);
  }
}
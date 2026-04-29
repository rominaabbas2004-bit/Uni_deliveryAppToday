import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'order_tracking_screen.dart';
import '../../widgets/custom_app_bar.dart';
import '../../utils/app_themes.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: CustomAppBar(
        title: const Text(
          "My Orders",
          style: TextStyle(
            color: Color(0xFF343485),
            fontWeight: FontWeight.bold,
          ),
        ),
        showBackButton: false,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('userId', isEqualTo: user?.uid)
            .where('status', whereIn: ['Pending', 'Preparing', 'On the Way'])
            .orderBy('orderDate', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Text("Error: ${snapshot.error}", textAlign: TextAlign.center),
            ));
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
              String building = orderData['deliveryBuilding'] ?? "N/A";
              String phone = orderData['phone'] ?? "N/A";
              String dietaryNotes = orderData['dietaryNotes'] ?? "None";

              Color statusColor = (status == "Delivered" || status == "Completed")
                  ? Colors.green
                  : Theme.of(context).primaryColor;

              return GestureDetector(
                onTap: () {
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
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(Theme.of(context).brightness == Brightness.dark ? 0.2 : 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Order ID & Status
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Order #${orderDoc.id.substring(0, 5).toUpperCase()}",
                            style:  TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).textTheme.bodyLarge?.color),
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
                      Text(formattedDate, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 13)),
                       Divider(height: 30, color: Theme.of(context).dividerColor),

                      // Item List with Cafeteria Name
                      ...items.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("${item['quantity']}x", style:  TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "${item['name']}",
                                      style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color, fontSize: 14, fontWeight: FontWeight.w600),
                                    ),
                                    Text(
                                      item['cafeteriaName'] ?? "Cafeteria",
                                      style: TextStyle(color : Theme.of(context).primaryColor.withOpacity(0.7), fontSize: 11),
                                    ),
                                  ],
                                ),
                              ),
                              if (item['size'] != null && item['size'] != "")
                                Text("${item['size']}", style:  TextStyle(color: Theme.of(context).hintColor, fontSize: 12)),
                            ],
                          ),
                        );
                      }).toList(),

                       Divider(height: 20, color: Theme.of(context).dividerColor),

                      // Delivery Info (Building & Phone in one row)
                      Row(
                        children: [
                           Icon(Icons.location_on_outlined, size: 14, color: Theme.of(context).hintColor),
                          const SizedBox(width: 5),
                          Text(building, style:  TextStyle(fontSize: 12, color: Theme.of(context).hintColor)),
                          const SizedBox(width: 15),
                           Icon(Icons.phone_outlined, size: 14, color: Theme.of(context).hintColor),
                          const SizedBox(width: 5),
                          Text(phone, style:  TextStyle(fontSize: 12, color: Theme.of(context).hintColor)),
                        ],
                      ),

                      // Minimalist Special Instructions
                      if (dietaryNotes.toLowerCase() != "none" && dietaryNotes.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            "Note: $dietaryNotes",
                            style:  TextStyle(fontSize: 11, color: Theme.of(context).hintColor, fontStyle: FontStyle.italic),
                          ),
                        ),

                       Divider(height: 30, color: Theme.of(context).dividerColor),

                      // Bottom Price & Action
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                           Text("Total Price", style: TextStyle(color: Theme.of(context).hintColor, fontWeight: FontWeight.w500)),
                          Text(
                            "${orderData['totalPrice']} JD",
                            style:  TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Theme.of(context).primaryColor),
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
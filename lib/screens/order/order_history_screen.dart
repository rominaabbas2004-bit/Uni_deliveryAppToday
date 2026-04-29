import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../widgets/custom_app_bar.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: CustomAppBar(
        showBackButton: true, // لأنها شاشة فرعية تحتاج للرجوع
        centerTitle: true,    // لجعل العنوان في المنتصف تماماً
        title: const Text(
          "Orders History",
          style: TextStyle(
            color: Color(0xFF343485), // الكحلي الموحد
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // استعلام داينمك يجلب فقط الطلبات المنتهية (تم التوصيل أو ملغاة) للمستخدم الحالي
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('userId', isEqualTo: user?.uid)
            .where('status', whereIn: ['Delivered', 'Cancelled'])
            .orderBy('orderDate', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF343485)));
          }
          if (snapshot.hasError) {
            return Center(child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Text("Error: ${snapshot.error}", textAlign: TextAlign.center),
            ));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return  Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history_rounded, size: 60, color: Theme.of(context).disabledColor),
                  SizedBox(height: 10),
                  Text("No order history found", style: TextStyle(color: Theme.of(context).disabledColor)),
                ],
              ),
            );
          }

          return ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var orderDoc = snapshot.data!.docs[index];
              var orderData = orderDoc.data() as Map<String, dynamic>;
              String status = orderData['status'] ?? "Delivered";

              // تنسيق تاريخ الطلب
              Timestamp? t = orderData['orderDate'] as Timestamp?;
              String formattedDate = t != null
                  ? DateFormat('MMM d, yyyy • h:mm a').format(t.toDate())
                  : "N/A";

              bool isCancelled = status == "Cancelled";
              Color statusColor = isCancelled ? Colors.red : Colors.green;

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // الجزء العلوي: رقم الطلب والحالة
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Order #${orderDoc.id.substring(0, 5).toUpperCase()}",
                              style:  TextStyle(fontWeight: FontWeight.bold, fontSize: 15,color: Theme.of(context).textTheme.bodyLarge?.color),
                            ),
                            const SizedBox(height: 2),
                            Text(formattedDate, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 11)),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            status,
                            style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 30, thickness: 0.5),

                    // قائمة العناصر مع اسم الكافتيريا والكمية
                    ... (orderData['items'] as List).map((item) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Theme.of(context).primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                "${item['quantity']}x",
                                style:  TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: Theme.of(context).primaryColor
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "${item['name']}",
                                    style:  TextStyle(fontWeight: FontWeight.w500, fontSize: 14,color: Theme.of(context).textTheme.bodyMedium?.color),
                                  ),
                                  Text(
                                    item['cafeteriaName'] ?? "Cafeteria",
                                    style: TextStyle(color: Theme.of(context).primaryColor.withOpacity(0.7), fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              "${item['price']} JD",
                              style: const TextStyle(fontSize: 13, color: Colors.grey),
                            ),
                          ],
                        ),
                      );
                    }).toList(),

                    const Divider(height: 20, thickness: 0.5),

                    // المجموع النهائي
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                         Text(
                          "Total Paid",
                          style: TextStyle(fontWeight: FontWeight.w500, color: Theme.of(context).hintColor),
                        ),
                        Text(
                          "${orderData['totalPrice']} JD",
                          style:  TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 17,
                              color: Theme.of(context).primaryColor
                          ),
                        ),
                      ],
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
}
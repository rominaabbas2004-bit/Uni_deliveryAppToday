import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// الاستدعاءات
import '../cafeterias/meals_screen.dart';
import '../order/cart_screen.dart';
import '../order/orders_screen.dart';
import '../profile/profile_screen.dart';
import 'search_home_screen.dart';
import '../order/cart_data.dart'; // تأكد أن المسار صحيح لكلاس CartManager

class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  String selectedType = "Cafeterias";
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Deliver to", style: TextStyle(color: Colors.grey[500], fontSize: 12)),
            Row(
              children: [
                const Text("Engineering Building A",
                    style: TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.bold)),
                Icon(Icons.keyboard_arrow_down, color: Colors.blue[700], size: 18),
              ],
            ),
          ],
        ),
        actions: [
          _buildAppBarAction(Icons.shopping_cart_outlined, isCart: true),
          const SizedBox(width: 10),
        ],
      ),
      bottomNavigationBar: _buildModernBottomNav(),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            _buildModernSearchBar(),
            _buildCategoryToggles(),
            _buildPromotionCard(),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text("Nearby $selectedType",
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
            _buildRestaurantListSection(),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // 1. منطق جلب آخر طلب
  Widget _buildPromotionCard() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('orders')
          .where('userId', isEqualTo: FirebaseAuth.instance.currentUser?.uid ?? "")
          .where('status', isEqualTo: 'Delivered')
          .orderBy('orderDate', descending: true)
          .limit(1)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildDefaultPromotionCard();
        }

        var lastOrderData = snapshot.data!.docs.first.data() as Map<String, dynamic>;
        var itemsList = lastOrderData['items'] as List<dynamic>? ?? [];

        if (itemsList.isEmpty) return _buildDefaultPromotionCard();

        var lastMeal = itemsList[0] as Map<String, dynamic>;
        return _buildReorderCard(lastMeal);
      },
    );
  }

  // 2. واجهة إعادة الطلب (تم تصحيح الأقواس هنا)
  Widget _buildReorderCard(Map<String, dynamic> meal) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF000047), Color(0xFF4A90E2)]),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: (meal['image'] != null && meal['image'] != "")
                ? Image.network(meal['image'], width: 50, height: 50, fit: BoxFit.cover)
                : const Icon(Icons.fastfood, color: Colors.white, size: 40),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Order Again?", style: TextStyle(color: Colors.white70, fontSize: 12)),
                Text(
                  meal['name'] ?? "Meal",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Map<String, dynamic> itemToAdd = {
                'itemName': meal['name'] ?? "Meal",
                'price': meal['price'] ?? 0.0,
                'image': meal['image'] ?? "",
                'quantity': 1,
              };

              CartManager.addToCart(itemToAdd);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Added ${meal['name']} to cart! 🍔"),
                  backgroundColor: const Color(0xFF000047),
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 2),
                  action: SnackBarAction(
                    label: "View Cart",
                    textColor: Colors.white,
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const CartScreen()));
                    },
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF000047),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text("Re-order"),
          ),
        ],
      ),
    );
  }

  // 3. البانر الافتراضي
  Widget _buildDefaultPromotionCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      height: 100,
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF000047), Color(0xFF4A90E2)]),
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Center(
        child: ListTile(
          leading: CircleAvatar(backgroundColor: Colors.white24, child: Icon(Icons.local_offer, color: Colors.white)),
          title: Text("First Order Discount!", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          subtitle: Text("Get 20% OFF on your first order", style: TextStyle(color: Colors.white70)),
        ),
      ),
    );
  }

  Widget _buildModernBottomNav() {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: (index) {
        setState(() => _selectedIndex = index);
        if (index == 1) {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const OrdersScreen()));
        } else if (index == 2) {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
        }
      },
      backgroundColor: Colors.white,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Colors.blue,
      unselectedItemColor: Colors.grey,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: "Home"),
        BottomNavigationBarItem(icon: Icon(Icons.receipt_long_rounded), label: "Orders"),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
      ],
    );
  }

  Widget _buildModernSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 15),
      child: GestureDetector(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SearchScreen())),
        child: Container(
          height: 50,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15)],
          ),
          child: const Row(
            children: [
              SizedBox(width: 15),
              Icon(Icons.search, color: Colors.blue),
              SizedBox(width: 10),
              Text("Search for meals or cafeteria", style: TextStyle(color: Colors.grey, fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryToggles() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Row(
        children: [
          _buildChip("Cafeterias"),
          const SizedBox(width: 10),
          _buildChip("Restaurants"),
        ],
      ),
    );
  }

  Widget _buildChip(String title) {
    bool isSelected = selectedType == title;
    return GestureDetector(
      onTap: () => setState(() => selectedType = title),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: isSelected ? Colors.blue : Colors.grey[200]!),
        ),
        child: Text(title, style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey[700],
            fontWeight: FontWeight.bold
        )),
      ),
    );
  }

  Widget _buildRestaurantListSection() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('cafeterias').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        var filteredDocs = snapshot.data!.docs.where((d) {
          var data = d.data() as Map<String, dynamic>;
          return selectedType == "Cafeterias" ? data['type'] == 'university' : data['type'] == 'private';
        }).toList();

        if (filteredDocs.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(20.0),
            child: Text("No items found for this category."),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: filteredDocs.length,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemBuilder: (context, index) => _buildRestaurantItem(context, filteredDocs[index]),
        );
      },
    );
  }

  Widget _buildRestaurantItem(BuildContext context, DocumentSnapshot doc) {
    var data = doc.data() as Map<String, dynamic>;
    return GestureDetector(
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => MealsScreen(cafeteriaId: doc.id, cafeteriaName: data['name'] ?? ""))
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: (data['image'] != null && data['image'] != "")
                  ? Image.network(data['image'].toString(), width: 70, height: 70, fit: BoxFit.cover)
                  : Container(width: 70, height: 70, color: Colors.blue[50], child: const Icon(Icons.restaurant, color: Colors.blue)),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data['name'] ?? "Unnamed", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(data['location'] ?? "Campus", style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                  const SizedBox(height: 5),
                  const Row(
                    children: [
                      Icon(Icons.star, color: Colors.orange, size: 14),
                      Text(" 4.5", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      SizedBox(width: 10),
                      Icon(Icons.access_time, color: Colors.grey, size: 14),
                      Text(" 10-15 min", style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  )
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey[300]),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBarAction(IconData icon, {bool isCart = false}) {
    return Stack(
      alignment: Alignment.center,
      children: [
        IconButton(
          onPressed: () {
            if (isCart) Navigator.push(context, MaterialPageRoute(builder: (context) => const CartScreen()));
          },
          icon: Icon(icon, color: Colors.black),
        ),
        if (isCart)
          const Positioned(
            right: 8,
            top: 12,
            child: CircleAvatar(
              radius: 7,
              backgroundColor: Colors.red,
              child: Text("2", style: TextStyle(fontSize: 8, color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          )
      ],
    );
  }
}
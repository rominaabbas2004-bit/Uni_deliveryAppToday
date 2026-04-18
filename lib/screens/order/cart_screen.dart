import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_data.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _phoneController = TextEditingController();
  String? _selectedBuilding;

  final List<String> _uniBuildings = [
    "Engineering Building A",
    "Engineering Building C",
    "Engineering Building E",
    "Engineering Building M",
    "Engineering Building CH",
    "Engineering Building N",
    "Engineering Building G",
    "البحيرة",
    "Main Library",
    "Admission & Registration",
    "Medical Building PH",
    "Medical Building P",
    "Medical Building D",
    "Medical Building N",
    "Medical Building M",
    "مجمع القاعات التدريسية ( المول )"
  ];

  List<Map<String, dynamic>> get cartItems => CartManager.selectedItems;

  // --- 🛠️ تعديل: حساب المجموع بناءً على السعر النهائي (بالإضافات) ---
  double get subtotal => cartItems.fold(0.0, (sum, item) {
    // نستخدم totalPrice إذا وجد (الذي يحتوي على الإضافات)، وإلا نستخدم السعر العادي
    double itemPrice = double.tryParse((item['totalPrice'] ?? item['price']).toString()) ?? 0.0;
    int quantity = int.tryParse(item['quantity'].toString()) ?? 1;
    return sum + (itemPrice * quantity);
  });

  double deliveryFee = 0.50;

  Future<void> placeOrder() async {
    final user = FirebaseAuth.instance.currentUser;

    if (_selectedBuilding == null || _phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a building and enter your phone number")),
      );
      return;
    }

    if (user == null || cartItems.isEmpty) return;

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      await FirebaseFirestore.instance.collection('orders').add({
        'userId': user.uid,
        'totalPrice': (subtotal + deliveryFee),
        'items': cartItems.map((item) => {
          'name': item['itemName'] ?? item['name'],
          'price': item['totalPrice'] ?? item['price'], // حفظ السعر النهائي في الطلب
          'image': item['image'] ?? "",
          'quantity': item['quantity'],
          'extras': item['customExtras'] ?? [], // حفظ الإضافات المختارة
          'removals': item['customRemovals'] ?? [], // حفظ المحذوفات
        }).toList(),
        'status': 'Pending',
        'location': _selectedBuilding,
        'userPhone': _phoneController.text,
        'orderDate': FieldValue.serverTimestamp(),
        'runnerId': '',
      });

      if (mounted) Navigator.pop(context);

      setState(() {
        CartManager.selectedItems.clear();
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Order Placed Successfully! 🎉"), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      debugPrint("Error placing order: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("My Cart", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: cartItems.isEmpty
                ? _buildEmptyCart()
                : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ...cartItems.asMap().entries.map((entry) => _buildCartItem(entry.key)).toList(),
                const SizedBox(height: 25),
                const Text("Delivery Information", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                _buildDropdownField(),
                const SizedBox(height: 15),
                _buildPhoneField(),
                const SizedBox(height: 20),
              ],
            ),
          ),
          if (cartItems.isNotEmpty) _buildOrderSummary(),
        ],
      ),
    );
  }

  // --- 🛠️ تعديل: عرض تفاصيل الإضافات والسعر النهائي داخل الكرت ---
  Widget _buildCartItem(int index) {
    var item = cartItems[index];
    double displayPrice = double.tryParse((item['totalPrice'] ?? item['price']).toString()) ?? 0.0;
    List extras = item['customExtras'] ?? [];
    List removals = item['customRemovals'] ?? [];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.restaurant_menu, color: Color(0xFF343485), size: 30),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['itemName'] ?? item['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),

                // عرض الإضافات إن وجدت
                if (extras.isNotEmpty)
                  Text("Extras: ${extras.map((e) => e['name']).join(', ')}",
                      style: const TextStyle(fontSize: 12, color: Colors.grey)),

                // عرض المحذوفات إن وجدت
                if (removals.isNotEmpty)
                  Text("Without: ${removals.join(', ')}",
                      style: const TextStyle(fontSize: 12, color: Colors.redAccent)),

                const SizedBox(height: 5),
                Text("${displayPrice.toStringAsFixed(2)} JD",
                    style: const TextStyle(color: Color(0xFF4A90E2), fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Text("x${item['quantity']}", style: const TextStyle(fontWeight: FontWeight.bold)),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
            onPressed: () => setState(() => cartItems.removeAt(index)),
          )
        ],
      ),
    );
  }

  // باقي الودجت (Dropdown, Phone field, Summary) تبقى كما هي مع استخدام الـ subtotal الجديد
  Widget _buildDropdownField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: DropdownButtonFormField<String>(
        value: _selectedBuilding,
        decoration: const InputDecoration(
          border: InputBorder.none,
          icon: Icon(Icons.location_city, color: Color(0xFF343485)),
        ),
        hint: const Text("Select Delivery Building"),
        items: _uniBuildings.map((building) => DropdownMenuItem(value: building, child: Text(building))).toList(),
        onChanged: (val) => setState(() => _selectedBuilding = val),
      ),
    );
  }

  Widget _buildPhoneField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: TextField(
        controller: _phoneController,
        keyboardType: TextInputType.phone,
        decoration: const InputDecoration(
          hintText: "Enter your phone number",
          border: InputBorder.none,
          icon: Icon(Icons.phone, color: Color(0xFF343485)),
        ),
      ),
    );
  }

  Widget _buildOrderSummary() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildRow("Subtotal", "${subtotal.toStringAsFixed(2)} JD"),
          _buildRow("Delivery Fee", "${deliveryFee.toStringAsFixed(2)} JD"),
          const Divider(),
          _buildRow("Total Amount", "${(subtotal + deliveryFee).toStringAsFixed(2)} JD", isTotal: true),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: placeOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF343485),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: const Text("Confirm Order", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isTotal ? FontWeight.bold : FontWeight.normal, fontSize: isTotal ? 16 : 14)),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: isTotal ? const Color(0xFF343485) : Colors.black, fontSize: isTotal ? 18 : 14)),
        ],
      ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 10),
          const Text("Your cart is empty", style: TextStyle(color: Colors.grey, fontSize: 18)),
        ],
      ),
    );
  }
}
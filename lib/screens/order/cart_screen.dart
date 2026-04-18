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
  final TextEditingController _noteController = TextEditingController(); // متحكم الملاحظات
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

  double get subtotal => cartItems.fold(0.0, (sum, item) {
    double itemPrice = double.tryParse((item['totalPrice'] ?? item['price']).toString()) ?? 0.0;
    int quantity = int.tryParse(item['quantity'].toString()) ?? 1;
    return sum + (itemPrice * quantity);
  });

  double deliveryFee = 0.50;

  Future<void> placeOrder() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login first"), backgroundColor: Colors.red),
      );
      return;
    }

    if (cartItems.isEmpty) return;
    if (_selectedBuilding == null || _phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please complete delivery info"), backgroundColor: Colors.orange),
      );
      return;
    }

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
          'price': item['totalPrice'] ?? item['price'],
          'image': item['image'] ?? "",
          'quantity': item['quantity'],
          'cafeteriaName': item['cafeteriaName'] ?? "",
          'extras': item['customExtras'] ?? [],
          'removals': item['customRemovals'] ?? [],
        }).toList(),
        'status': 'Pending',
        'location': _selectedBuilding,
        'userPhone': _phoneController.text,
        'orderNote': _noteController.text.trim(), // إضافة الملاحظة هنا
        'orderDate': FieldValue.serverTimestamp(),
        'runnerId': '',
      });

      if (mounted) Navigator.pop(context);

      CartManager.selectedItemsNotifier.value = [];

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
        title: const Text("My Cart", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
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
                const SizedBox(height: 25),
                const Text("Order Notes", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                _buildNoteField(), // حقل الملاحظات
                const SizedBox(height: 30),
              ],
            ),
          ),
          if (cartItems.isNotEmpty) _buildOrderSummary(),
        ],
      ),
    );
  }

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
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: (item['image'] != null && item['image'] != "")
                ? Image.network(
              item['image'],
              width: 70,
              height: 70,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
            )
                : _buildPlaceholder(),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['itemName'] ?? item['name'],
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  item['cafeteriaName'] ?? "Cafeteria",
                  style: TextStyle(color: Colors.blue[700], fontSize: 12, fontWeight: FontWeight.w600),
                ),
                if (extras.isNotEmpty)
                  Text("Extras: ${extras.map((e) => e['name']).join(', ')}",
                      style: const TextStyle(fontSize: 11, color: Colors.grey)),
                if (removals.isNotEmpty)
                  Text("Without: ${removals.join(', ')}",
                      style: const TextStyle(fontSize: 11, color: Colors.redAccent)),
                const SizedBox(height: 5),
                Text("${displayPrice.toStringAsFixed(2)} JD",
                    style: const TextStyle(color: Color(0xFF4A90E2), fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.remove_circle_outline, color: Colors.red, size: 24),
                onPressed: () => setState(() => CartManager.removeFromCart(index)),
              ),
              Text("${item['quantity']}",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              IconButton(
                icon: const Icon(Icons.add_circle_outline, color: Colors.green, size: 24),
                onPressed: () => setState(() => CartManager.incrementQuantity(index)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: 70,
      height: 70,
      color: Colors.blue[50],
      child: const Icon(Icons.restaurant, color: Color(0xFF343485)),
    );
  }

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

  // ويدجت حقل الملاحظات الجديد
  Widget _buildNoteField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: TextField(
        controller: _noteController,
        maxLines: 3, // يسمح بكتابة ملاحظات طويلة
        decoration: const InputDecoration(
          hintText: "Any special instructions or notes?",
          hintStyle: TextStyle(fontSize: 14, color: Colors.grey),
          border: InputBorder.none,
          icon: Icon(Icons.note_alt_outlined, color: Color(0xFF343485)),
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
          _buildSummaryRow("Subtotal", "${subtotal.toStringAsFixed(2)} JD"),
          _buildSummaryRow("Delivery Fee", "${deliveryFee.toStringAsFixed(2)} JD"),
          const Divider(),
          _buildSummaryRow("Total Amount", "${(subtotal + deliveryFee).toStringAsFixed(2)} JD", isTotal: true),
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
              child: const Text("Confirm Order",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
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
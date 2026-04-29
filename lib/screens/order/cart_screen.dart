import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_data.dart';
import '../../widgets/custom_app_bar.dart';
import '../../utils/app_themes.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  String? _selectedBuilding;

  final List<String> _uniBuildings = [
    "Engineering Building A",
    "Engineering Building C",
    "Engineering Building E",
    "Engineering Building M",
    "Engineering Building CH",
    "Engineering Building N",
    "Engineering Building G",
    "University Lake - البحيرة",
    "Main Library",
    "Admission & Registration",
    "Medical Building PH",
    "Medical Building P",
    "Medical Building D",
    "Medical Building N",
    "Medical Building M",
    "The Mall – Lecture Halls"
  ];

  // دالة إرسال الإشعار التلقائية
  Future<void> sendNotification({
    required String userId,
    required String title,
    required String body,
    String type = 'info',
  }) async {
    await FirebaseFirestore.instance.collection('notifications').add({
      'userId': userId,
      'title': title,
      'body': body,
      'type': type,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  @override
  void initState() {
    super.initState();
    _loadUserPreferences();
  }

  Future<void> _loadUserPreferences() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (userDoc.exists) {
        if (mounted) {
          setState(() {
            String? favBuilding = userDoc.data()?['favoriteBuilding'];
            if (_uniBuildings.contains(favBuilding)) {
              _selectedBuilding = favBuilding;
            }

            String? userPhone = userDoc.data()?['phone'];
            if (userPhone != null && userPhone.isNotEmpty) {
              if (userPhone.startsWith('+962')) {
                _phoneController.text = userPhone.replaceFirst('+962', '');
              } else {
                _phoneController.text = userPhone;
              }
            }
          });
        }
      }
    }
  }

  List<Map<String, dynamic>> get cartItems => CartManager.selectedItems;

  double get subtotal => cartItems.fold(0.0, (sum, item) {
    double itemPrice = double.tryParse((item['totalPrice'] ?? item['price']).toString()) ?? 0.0;
    int quantity = int.tryParse(item['quantity'].toString()) ?? 1;
    return sum + (itemPrice * quantity);
  });

  double deliveryFee = 0.50;

  Future<void> placeOrder() async {
    final user = FirebaseAuth.instance.currentUser;

    // 1. التحقق من تسجيل الدخول
    if (user == null) {
      _showMsg("Please login first", Colors.red);
      return;
    }

    // 2. التحقق من وجود عناصر في السلة
    if (cartItems.isEmpty) {
      _showMsg("Your cart is empty", Colors.orange);
      return;
    }

    // 3. التحقق من اكتمال معلومات التوصيل
    if (_selectedBuilding == null || _phoneController.text.trim().isEmpty) {
      _showMsg("Please complete delivery info", Colors.orange);
      return;
    }

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // 4. إضافة الطلب إلى قاعدة البيانات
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
          'size': item['size'],
        }).toList(),
        'status': 'Pending',
        'deliveryBuilding': _selectedBuilding,
        'phone': "+962${_phoneController.text.trim()}",
        'dietaryNotes': _noteController.text.trim().isEmpty ? "None" : _noteController.text.trim(),
        'orderDate': FieldValue.serverTimestamp(),
        'runnerId': '',
      });

      // 5. إرسال الإشعار التلقائي بعد نجاح إضافة الطلب
      await sendNotification(
        userId: user.uid,
        title: "Order Placed! 🍔",
        body: "We received your order and it's being processed.",
      );

      if (mounted) Navigator.pop(context); // إغلاق الـ Loading

      CartManager.selectedItemsNotifier.value = []; // تصفير السلة

      if (mounted) {
        _showMsg("Order Placed Successfully! 🎉", Colors.green);
        Navigator.pop(context); // العودة للشاشة السابقة
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      _showMsg("Error: $e", Colors.red);
    }
  }

  void _showMsg(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      // 🔵 استدعاء القالب الموحد - بساطة واختصار
      appBar: CustomAppBar(
        title:  Text(
          "My Cart",
          style: TextStyle(
            color: Theme.of(context).primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        showBackButton: true, // يظهر سهم الرجوع الأزرق تلقائياً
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
                Text("Delivery Information", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.titleLarge?.color)),
                const SizedBox(height: 15),
                _buildDropdownField(),
                const SizedBox(height: 15),
                _buildPhoneField(),
                const SizedBox(height: 25),
                 Text("Order Notes", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.titleLarge?.color)),
                const SizedBox(height: 15),
                _buildNoteField(),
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
      padding:  EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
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
                Text(item['itemName'] ?? item['name'], style:  TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).textTheme.bodyLarge?.color)),
                Text(item['cafeteriaName'] ?? "Cafeteria", style: TextStyle(color: Colors.blue[700], fontSize: 12, fontWeight: FontWeight.w600)),
                if (extras.isNotEmpty) Text("Extras: ${extras.map((e) => e['name']).join(', ')}", style: const TextStyle(fontSize: 11, color: Colors.grey)),
                if (removals.isNotEmpty) Text("Without: ${removals.join(', ')}", style: const TextStyle(fontSize: 11, color: Colors.redAccent)),
                const SizedBox(height: 5),
                Text("${displayPrice.toStringAsFixed(2)} JD", style:  TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(icon: const Icon(Icons.remove_circle_outline, color: Colors.red, size: 24), onPressed: () => setState(() => CartManager.removeFromCart(index))),
              Text("${item['quantity']}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              IconButton(icon: const Icon(Icons.add_circle_outline, color: Colors.green, size: 24), onPressed: () => setState(() => CartManager.incrementQuantity(index))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(width: 70, height: 70, color: Colors.blue[50], child:  Icon(Icons.restaurant, color: Theme.of(context).primaryColor));
  }

  Widget _buildDropdownField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)]),
      child: DropdownButtonFormField<String>(
        value: _selectedBuilding,
        decoration: const InputDecoration(border: InputBorder.none, icon: Icon(Icons.location_city, color: Color(0xFF343485))),
        hint: const Text("Select Delivery Building"),
        items: _uniBuildings.map((building) => DropdownMenuItem(value: building, child: Text(building, style: const TextStyle(fontSize: 14)))).toList(),
        onChanged: (val) => setState(() => _selectedBuilding = val),
      ),
    );
  }

  Widget _buildPhoneField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)]),
      child: TextField(
        controller: _phoneController,
        keyboardType: TextInputType.phone,
        maxLength: 9,
        decoration: InputDecoration(
          hintText: "7X XXX XXXX",
          counterText: "",
          border: InputBorder.none,
          prefixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(" 🇯🇴 +962 ", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              Container(width: 1, height: 20, color: Colors.grey[300]),
              const SizedBox(width: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoteField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)]),
      child: TextField(
        controller: _noteController,
        maxLines: 3,
        decoration:  InputDecoration(hintText: "Any special instructions or notes?", hintStyle: TextStyle(fontSize: 14, color: Colors.grey), border: InputBorder.none, icon: Icon(Icons.note_alt_outlined, color: Theme.of(context).primaryColor)),
      ),
    );
  }

  Widget _buildOrderSummary() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor, // بدلاً من Colors.white
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20)],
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
              style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).primaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
              child: const Text("Confirm Order", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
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
          Text(label, style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
              color: Theme.of(context).textTheme.bodyMedium?.color // لضمان ظهور النص
          )),
          Text(value, style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isTotal ? Theme.of(context).primaryColor : Theme.of(context).textTheme.bodyLarge?.color,
              fontSize: isTotal ? 18 : 14
          )),
        ],
      ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 80, color: Theme.of(context).hintColor),
          const SizedBox(height: 10),
           Text("Your cart is empty", style: TextStyle(color: Theme.of(context).hintColor, fontSize: 18)),
        ],
      ),
    );
  }
}
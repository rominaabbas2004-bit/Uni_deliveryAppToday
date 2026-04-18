import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../order/cart_data.dart';

class MealsScreen extends StatefulWidget {
  final String cafeteriaId;
  final String cafeteriaName;

  const MealsScreen({super.key, required this.cafeteriaId, required this.cafeteriaName});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  Map<String, String> selectedSizes = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(widget.cafeteriaName, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.5,
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('cafeterias')
            .doc(widget.cafeteriaId)
            .collection('menu')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No meals available right now"));
          }

          var allDocs = snapshot.data!.docs;

          Map<String, List<DocumentSnapshot>> groupedMeals = {};
          for (var doc in allDocs) {
            var data = doc.data() as Map<String, dynamic>;
            String name = data['itemName'] ?? data['name'] ?? "Unknown";
            if (!groupedMeals.containsKey(name)) {
              groupedMeals[name] = [];
            }
            groupedMeals[name]!.add(doc);
          }

          List<String> categories = allDocs
              .map((doc) => (doc.data() as Map<String, dynamic>)['category']?.toString() ?? 'Other')
              .toSet()
              .toList();

          return ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 20),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              String currentCategory = categories[index];

              var categoryMealNames = groupedMeals.keys.where((name) {
                return (groupedMeals[name]!.first.data() as Map<String, dynamic>)['category'] == currentCategory;
              }).toList();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                    child: Text(
                      currentCategory.toUpperCase(),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF343485), letterSpacing: 1),
                    ),
                  ),
                  ...categoryMealNames.map((name) {
                    return _buildMealCard(groupedMeals[name]!);
                  }).toList(),
                ],
              );
            },
          );
        },
      ),
    );
  }

  void _processCartAddition(Map<String, dynamic> item) {
    if (CartManager.isCompatible(item)) {
      CartManager.addToCart(item);
      _showSuccessSnackBar(item['itemName']);
    } else {
      _showNewCartDialog(item);
    }
  }

  // تعديل الـ Dialog ليكون متوافقاً مع اللغة الإنجليزية (يسار)
  void _showNewCartDialog(Map<String, dynamic> newItem) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
            "New Cart?",
            textAlign: TextAlign.left, // محاذاة لليسار
            style: TextStyle(fontWeight: FontWeight.bold)
        ),
        content: const Text(
          "You have items from another restaurant in your cart. Would you like to clear the cart and start a new order for this restaurant?",
          textAlign: TextAlign.left, // محاذاة لليسار
        ),
        actions: [
          // زر الإلغاء على اليسار في التصميم الأجنبي
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF343485),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              CartManager.clearCart();
              CartManager.addToCart(newItem);
              Navigator.pop(context);
              _showSuccessSnackBar(newItem['itemName']);
            },
            child: const Text("Yes, New Cart", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showSuccessSnackBar(String name) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Added $name to cart!"),
        backgroundColor: const Color(0xFF343485),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Widget _buildMealCard(List<DocumentSnapshot> variations) {
    var firstData = variations.first.data() as Map<String, dynamic>;
    String name = firstData['itemName'] ?? firstData['name'] ?? "Unknown";
    String image = firstData['image'] ?? "";

    bool hasValidSizes = variations.any((doc) {
      var d = doc.data() as Map<String, dynamic>;
      return d['size'] != null && d['size'].toString().trim().isNotEmpty;
    });

    String currentSelectedSize = selectedSizes[name] ?? (firstData['size'] ?? "");

    var selectedVariation = variations.firstWhere(
          (doc) => (doc.data() as Map<String, dynamic>)['size'] == currentSelectedSize,
      orElse: () => variations.first,
    );
    var selectedData = selectedVariation.data() as Map<String, dynamic>;

    void handleAddAction() {
      List extras = selectedData['extras'] != null ? List.from(selectedData['extras']) : [];
      List removables = selectedData['removables'] != null ? List.from(selectedData['removables']) : [];

      double basePrice = 0.0;
      if (selectedData['price'] != null) {
        basePrice = double.tryParse(selectedData['price'].toString()) ?? 0.0;
      }

      Map<String, dynamic> itemToAdd = {
        ...Map<String, dynamic>.from(selectedData),
        'cafeteriaName': widget.cafeteriaName,
        'itemName': name,
        'quantity': 1,
        'totalPrice': basePrice,
        'customExtras': [],
        'customRemovals': [],
      };

      if (extras.isEmpty && removables.isEmpty) {
        _processCartAddition(itemToAdd);
      } else {
        _showCustomizationSheet(itemToAdd);
      }
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.all(12),
            onTap: handleAddAction,
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: (image != "" && !image.contains('blob:'))
                  ? Image.network(image, width: 70, height: 70, fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => _buildPlaceholder())
                  : _buildPlaceholder(),
            ),
            title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            subtitle: Text("${selectedData['price'] ?? 0} JD",
                style: const TextStyle(color: Color(0xFF4A90E2), fontWeight: FontWeight.w800, fontSize: 16)),
            trailing: IconButton(
              icon: const Icon(Icons.add_circle_rounded, color: Color(0xFF343485), size: 38),
              onPressed: handleAddAction,
            ),
          ),
          if (hasValidSizes)
            Padding(
              padding: const EdgeInsets.only(bottom: 12, left: 12, right: 12),
              child: Row(
                children: [
                  const Text("Size: ", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 5),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: variations.map((doc) {
                          String s = (doc.data() as Map<String, dynamic>)['size'] ?? "";
                          if (s.isEmpty) return const SizedBox.shrink();
                          bool isSelected = currentSelectedSize == s;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(s),
                              selected: isSelected,
                              onSelected: (val) {
                                if (val) setState(() => selectedSizes[name] = s);
                              },
                              selectedColor: const Color(0xFF343485),
                              labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black, fontSize: 11),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _showCustomizationSheet(Map<String, dynamic> mealData) {
    List extrasFromDB = mealData['extras'] ?? [];
    List removablesFromDB = mealData['removables'] ?? [];

    double basePrice = 0.0;
    if (mealData['price'] != null) {
      basePrice = double.tryParse(mealData['price'].toString()) ?? 0.0;
    }

    List<Map<String, dynamic>> selectedExtras = [];
    List<String> selectedRemovals = [];
    double totalPrice = basePrice;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          height: MediaQuery.of(context).size.height * 0.75,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, // ضمان محاذاة العناصر لليسار
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
              const SizedBox(height: 15),
              Text(mealData['itemName'] ?? "Customize", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const Divider(),
              Expanded(
                child: ListView(
                  children: [
                    if (extrasFromDB.isNotEmpty) ...[
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Text("Add Extras", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF343485))),
                      ),
                      ...extrasFromDB.map((extra) {
                        bool isSelected = selectedExtras.any((e) => e['name'] == extra['name']);
                        return CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading, // وضع المربع على اليسار
                          title: Text(extra['name'] ?? "Extra"),
                          secondary: Text("+${extra['price'] ?? 0} JD"),
                          value: isSelected,
                          activeColor: const Color(0xFF343485),
                          onChanged: (val) => setModalState(() {
                            double extraPrice = 0.0;
                            if (extra['price'] != null) {
                              extraPrice = double.tryParse(extra['price'].toString()) ?? 0.0;
                            }

                            if (val!) {
                              selectedExtras.add(extra);
                              totalPrice += extraPrice;
                            } else {
                              selectedExtras.removeWhere((e) => e['name'] == extra['name']);
                              totalPrice -= extraPrice;
                            }
                          }),
                        );
                      }),
                    ],
                    if (removablesFromDB.isNotEmpty) ...[
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Text("Remove", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF343485))),
                      ),
                      ...removablesFromDB.map((item) => CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading, // وضع المربع على اليسار
                        title: Text("Without $item"),
                        value: selectedRemovals.contains(item),
                        activeColor: Colors.redAccent,
                        onChanged: (val) => setModalState(() {
                          val! ? selectedRemovals.add(item) : selectedRemovals.remove(item);
                        }),
                      )),
                    ],
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  mealData['totalPrice'] = totalPrice;
                  mealData['customExtras'] = selectedExtras;
                  mealData['customRemovals'] = selectedRemovals;

                  Navigator.pop(context);
                  _processCartAddition(mealData);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF343485),
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: Text("Add to Cart (${totalPrice.toStringAsFixed(2)} JD)",
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(width: 70, height: 70, color: Colors.blue[50], child: const Icon(Icons.fastfood, color: Colors.blue));
  }
}
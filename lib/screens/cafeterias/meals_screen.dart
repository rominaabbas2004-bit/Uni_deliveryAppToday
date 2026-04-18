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
              .toSet().toList();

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

      if (extras.isEmpty && removables.isEmpty) {
        CartManager.addToCart(selectedData);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Added $name ${hasValidSizes ? '($currentSelectedSize)' : ''} to cart!"),
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFF343485),
          ),
        );
      } else {
        _showCustomizationSheet(selectedData);
      }
    }

    return InkWell(
      onTap: handleAddAction,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: (image != "" && !image.contains('blob:'))
                  ? Image.network(image, width: 90, height: 90, fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => _buildPlaceholder())
                  : _buildPlaceholder(),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1A1A1A))),

                  if (hasValidSizes) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: variations.map((doc) {
                        String s = (doc.data() as Map<String, dynamic>)['size'] ?? "";
                        if (s.isEmpty) return const SizedBox.shrink();
                        bool isSelected = currentSelectedSize == s;

                        return InkWell(
                          onTap: () => setState(() => selectedSizes[name] = s),
                          borderRadius: BorderRadius.circular(10),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                            decoration: BoxDecoration(
                              color: isSelected ? const Color(0xFF343485) : const Color(0xFFF0F0F0),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              s,
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.black87,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],

                  const SizedBox(height: 10),
                  Text(
                    "${selectedData['price']} JD",
                    style: const TextStyle(color: Color(0xFF4A90E2), fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                ],
              ),
            ),

            IconButton(
              onPressed: handleAddAction,
              icon: const Icon(Icons.add_circle_rounded, color: Color(0xFF343485), size: 35),
            ),
          ],
        ),
      ),
    );
  }

  void _showCustomizationSheet(Map<String, dynamic> mealData) {
    List extrasFromDB = mealData['extras'] ?? [];
    List removablesFromDB = mealData['removables'] ?? [];

    // جلب الوصف من البيانات
    String description = mealData['description'] ?? "";

    List<Map<String, dynamic>> selectedExtras = [];
    List<String> selectedRemovals = [];
    double totalPrice = double.tryParse(mealData['price'].toString()) ?? 0.0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
              ),
              height: MediaQuery.of(context).size.height * 0.75,
              child: Column(
                children: [
                  Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
                  const SizedBox(height: 15),
                  Text(mealData['itemName'] ?? "Customize", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),

                  // عرض الوصف هنا
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        description,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 10),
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
                            bool isChecked = selectedExtras.any((e) => e['name'] == extra['name']);
                            return CheckboxListTile(
                              title: Text(extra['name']),
                              secondary: (extra['price'] != null && extra['price'] != 0)
                                  ? Text("+${extra['price']} JD",
                                  style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold))
                                  : null,
                              value: isChecked,
                              activeColor: const Color(0xFF343485),
                              onChanged: (val) {
                                setModalState(() {
                                  if (val!) {
                                    selectedExtras.add(extra);
                                    totalPrice += (extra['price'] is num ? extra['price'] : double.parse(extra['price'].toString()));
                                  } else {
                                    selectedExtras.removeWhere((e) => e['name'] == extra['name']);
                                    totalPrice -= (extra['price'] is num ? extra['price'] : double.parse(extra['price'].toString()));
                                  }
                                });
                              },
                            );
                          }).toList(),
                          const SizedBox(height: 20),
                        ],

                        if (removablesFromDB.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: Text("Remove Ingredients", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF343485))),
                          ),
                          ...removablesFromDB.map((item) {
                            bool isChecked = selectedRemovals.contains(item);
                            return CheckboxListTile(
                              title: Text("Without $item"),
                              value: isChecked,
                              activeColor: Colors.redAccent,
                              onChanged: (val) {
                                setModalState(() {
                                  val! ? selectedRemovals.add(item) : selectedRemovals.remove(item);
                                });
                              },
                            );
                          }).toList(),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      Map<String, dynamic> finalOrder = Map.from(mealData);
                      finalOrder['totalPrice'] = totalPrice;
                      finalOrder['customExtras'] = selectedExtras;
                      finalOrder['customRemovals'] = selectedRemovals;

                      CartManager.addToCart(finalOrder);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Added to cart with preferences!"), behavior: SnackBarBehavior.floating));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF343485),
                      minimumSize: const Size(double.infinity, 55),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    child: Text("Confirm & Add (${totalPrice.toStringAsFixed(2)} JD)", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: 90, height: 90,
      decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(15)),
      child: const Icon(Icons.fastfood_rounded, color: Colors.blue, size: 35),
    );
  }
}
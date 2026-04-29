import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../order/cart_data.dart';
import '../../widgets/custom_app_bar.dart';
import '../../utils/app_themes.dart';

class MealsScreen extends StatefulWidget {
  final String cafeteriaId;
  final String cafeteriaName;
  final String? scrollToMealId;

  const MealsScreen({
    super.key,
    required this.cafeteriaId,
    required this.cafeteriaName,
    this.scrollToMealId,
  });

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  Map<String, String> selectedSizes = {};
  final Map<String, GlobalKey> _itemKeys = {};
  void _scrollToSelectedMeal() {
    if (widget.scrollToMealId == null || widget.scrollToMealId!.isEmpty) return;

    // تنظيف الكلمة اللي بدنا نبحث عنها
    String rawSearch = widget.scrollToMealId!.trim().toLowerCase();
    String searchKey = rawSearch.startsWith("exact_")
        ? rawSearch.replaceFirst("exact_", "")
        : rawSearch;

    // تأخير عشان نضمن إن الـ StreamBuilder خلص شغله
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;

      // بنجمع كل الـ Keys اللي اتعرفت حالياً
      String? matchedName;

      _itemKeys.forEach((key, value) {
        if (key.trim().toLowerCase() == searchKey) {
          matchedName = key;
        }
      });

      // إذا ما لقينا تطابق تام، بنجرب "يحتوي على"
      if (matchedName == null) {
        matchedName = _itemKeys.keys.firstWhere(
              (key) => key.toLowerCase().contains(searchKey),
          orElse: () => "",
        );
      }

      if (matchedName != null && matchedName!.isNotEmpty) {
        final keyContext = _itemKeys[matchedName]?.currentContext;
        if (keyContext != null) {
          Scrollable.ensureVisible(
            keyContext,
            duration: const Duration(seconds: 1),
            curve: Curves.easeInOut,
            alignment: 0.1,
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: CustomAppBar(
        showBackButton: true, // لأن المستخدم يحتاج للعودة لقائمة الكافيتيريات
        centerTitle: true,    // لجعل اسم الكافيتيريا في المنتصف تماماً
        title: Text(
          widget.cafeteriaName,
          style: const TextStyle(
            color: Color(0xFF343485), // الكحلي الموحد
            fontWeight: FontWeight.bold,
          ),
        ),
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

          // 1. تجميع الوجبات وتنظيف الأسماء من المسافات المخفية
          Map<String, List<DocumentSnapshot>> groupedMeals = {};
          for (var doc in allDocs) {
            var data = doc.data() as Map<String, dynamic>;
            String name = (data['itemName'] ?? data['name'] ?? "Unknown").toString().trim();
            if (!groupedMeals.containsKey(name)) {
              groupedMeals[name] = [];
            }
            groupedMeals[name]!.add(doc);
          }

          // 2. استخراج الكاتيغوريز وتنظيفها لضمان عدم التكرار بسبب مسافة أو حرف كبير
          List<String> categories = allDocs
              .map((doc) => (doc.data() as Map<String, dynamic>)['category']?.toString().trim() ?? 'Other')
              .toSet()
              .toList();

          // ترتيب الكاتيغوريز أبجدياً لضمان ثبات الواجهة
          categories.sort();

          // نضع هذا الكود مباشرة قبل الـ return ListView.builder
          if (widget.scrollToMealId != null && widget.scrollToMealId!.isNotEmpty) {
            // نستخدم postFrameCallback لضمان انتهاء رسم الـ Widgets الحالية
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (_itemKeys.isNotEmpty) {
                _scrollToSelectedMeal();
              }
            });
          }

          return ListView.builder(
            cacheExtent: 9999,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 30),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              String currentCategory = categories[index];

              // فلترة الوجبات التي تنتمي لهذا الكاتيغوري بدقة
              var categoryMealNames = groupedMeals.keys.where((name) {
                var firstMealData = groupedMeals[name]!.first.data() as Map<String, dynamic>;
                String mealCat = (firstMealData['category']?.toString().trim() ?? 'Other');
                return mealCat == currentCategory;
              }).toList();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                    child: Text(
                      currentCategory.toUpperCase(),
                      style:  TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Theme.of(context).primaryColor,
                          letterSpacing: 1.2
                      ),
                    ),
                  ),

                  ...categoryMealNames.map((name) {
                    String cleanNameKey = name.trim().toLowerCase();
                    _itemKeys[cleanNameKey] = _itemKeys[cleanNameKey] ?? GlobalKey();

                    // جلب بيانات أول وجبة في المجموعة لقراءة الوصف والحقول الأخرى
                    var mealDocs = groupedMeals[name]!;
                    var firstMealData = mealDocs.first.data() as Map<String, dynamic>;

                    return Container(
                      key: _itemKeys[cleanNameKey],
                      child: _buildMealCard(mealDocs), // نرسل البيانات للميثود أدناه
                    );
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
    String name = (firstData['itemName'] ?? firstData['name'] ?? "Unknown").toString().trim();
    String image = firstData['image'] ?? "";

    // 1. جلب الوصف من قاعدة البيانات بشكل ديناميكي
    String? description = firstData['description'];

    bool hasValidSizes = variations.any((doc) {
      var d = doc.data() as Map<String, dynamic>;
      return d['size'] != null && d['size'].toString().trim().isNotEmpty;
    });

    String currentSelectedSize = selectedSizes[name] ?? (firstData['size']?.toString().trim() ?? "");

    var selectedVariation = variations.firstWhere(
          (doc) => (doc.data() as Map<String, dynamic>)['size']?.toString().trim() == currentSelectedSize,
      orElse: () => variations.first,
    );
    var selectedData = selectedVariation.data() as Map<String, dynamic>;

    bool isHighlighted = false;
    if (widget.scrollToMealId != null) {
      String rawSearch = widget.scrollToMealId!.trim().toLowerCase();
      String searchKey = rawSearch.startsWith("exact_") ? rawSearch.replaceFirst("exact_", "") : rawSearch;
      if (rawSearch.startsWith("exact_")) {
        isHighlighted = name.toLowerCase() == searchKey;
      } else {
        isHighlighted = name.toLowerCase().contains(searchKey) || searchKey.contains(name.toLowerCase());
      }
    }

    void handleAddAction() {
      List extras = selectedData['extras'] != null ? List.from(selectedData['extras']) : [];
      List removables = selectedData['removables'] != null ? List.from(selectedData['removables']) : [];
      double basePrice = double.tryParse(selectedData['price'].toString()) ?? 0.0;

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
        color: isHighlighted
            ? Theme.of(context).primaryColor.withOpacity(0.1) // لون خفيف من الثيم
            : Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: isHighlighted
            ? Border.all(color: Theme.of(context).primaryColor, width: 1.5)
            : null,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 15,
              offset: const Offset(0, 4)
          )
        ],
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.all(12),
            onTap: handleAddAction,
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: (image != "" && !image.contains('blob:'))
                  ? Image.network(image, width: 70, height: 70, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => _buildPlaceholder())
                  : _buildPlaceholder(),
            ),
            title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            // 2. تعديل قسم الـ Subtitle لعرض الوصف والسعر معاً بشكل مرتب
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (description != null && description.trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 4),
                    child: Text(
                      description.trim(),
                      style: TextStyle(color: Colors.grey[600], fontSize: 12, height: 1.2),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                Text(
                    "${selectedData['price'] ?? 0} JD",
                    style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.w800, fontSize: 16)
                ),
              ],
            ),
            trailing: IconButton(
              icon: Icon(Icons.add_circle_rounded, color: Theme.of(context).primaryColor, size: 38),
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
                          String s = (doc.data() as Map<String, dynamic>)['size']?.toString().trim() ?? "";
                          if (s.isEmpty) return const SizedBox.shrink();
                          bool isSelected = currentSelectedSize == s;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child:ChoiceChip(
                              label: Text(s),
                              selected: isSelected,
                              onSelected: (val) {
                                if (val) setState(() => selectedSizes[name] = s);
                              },

                              // 1. إخفاء علامة الصح (Checkmark)
                              showCheckmark: false,

                              // 2. إلغاء الحواف الجانبية الزائدة لجعل النص في المنتصف تماماً
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),

                              // باقي الخصائص التي تكلمنا عنها سابقاً للثيم
                              selectedColor: Theme.of(context).primaryColor,
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : Colors.black,
                                fontSize: 12, // تكبير الخط قليلاً ليكون أوضح
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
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

  void _processCartAddition(Map<String, dynamic> item) {
    if (CartManager.isCompatible(item)) {
      CartManager.addToCart(item);
      _showSuccessSnackBar(item['itemName']);
    } else {
      _showNewCartDialog(item);
    }
  }

  void _showNewCartDialog(Map<String, dynamic> newItem) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("New Cart?", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("You have items from another restaurant. Clear cart and start new?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).primaryColor),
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
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Added $name to cart!"), backgroundColor: Theme.of(context).primaryColor, duration: const Duration(seconds: 1)),
    );
  }

  void _showCustomizationSheet(Map<String, dynamic> mealData) {
    List extrasFromDB = mealData['extras'] ?? [];
    List removablesFromDB = mealData['removables'] ?? [];
    double basePrice = double.tryParse(mealData['price'].toString()) ?? 0.0;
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
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
          height: MediaQuery.of(context).size.height * 0.75,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
              const SizedBox(height: 15),
              Text(mealData['itemName'] ?? "Customize", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const Divider(),
              Expanded(
                child: ListView(
                  children: [
                    if (extrasFromDB.isNotEmpty) ...[
                      const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Text("Add Extras", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF343485)))),
                      ...extrasFromDB.map((extra) {
                        bool isSelected = selectedExtras.any((e) => e['name'] == extra['name']);
                        return CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(extra['name'] ?? "Extra"),
                          secondary: Text("+${extra['price'] ?? 0} JD"),
                          value: isSelected,
                          onChanged: (val) => setModalState(() {
                            double extraPrice = double.tryParse(extra['price'].toString()) ?? 0.0;
                            if (val!) { selectedExtras.add(extra); totalPrice += extraPrice; } else { selectedExtras.removeWhere((e) => e['name'] == extra['name']); totalPrice -= extraPrice; }
                          }),
                        );
                      }),
                    ],
                    if (removablesFromDB.isNotEmpty) ...[
                      const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Text("Remove", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF343485)))),
                      ...removablesFromDB.map((item) => CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text("Without $item"),
                        value: selectedRemovals.contains(item),
                        activeColor: Colors.redAccent,
                        onChanged: (val) => setModalState(() { val! ? selectedRemovals.add(item) : selectedRemovals.remove(item); }),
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
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF343485), minimumSize: const Size(double.infinity, 55), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                child: Text("Add to Cart (${totalPrice.toStringAsFixed(2)} JD)", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() => Container(width: 70, height: 70, color: Colors.blue[50], child: const Icon(Icons.fastfood, color: Colors.blue));
}
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../cafeterias/meals_screen.dart';
import '../order/cart_screen.dart';
import '../order/orders_screen.dart';
import '../profile/profile_screen.dart';
import 'search_home_screen.dart';
import '../order/cart_data.dart';
import '../../widgets/dynamic_banner.dart';
import 'CategoryMealsScreen.dart';
import '../../widgets/custom_app_bar.dart';
import '../../utils/app_themes.dart';

class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  String selectedType = "Cafeterias";

  final Map<String, String> categoryImages = {
    'Sandwiches': 'lib/Images/Assets/sandwiches5.jpg',
    'Hot Drinks': 'lib/Images/Assets/hotdrink.jpg',
    'Cold Drink': 'lib/Images/Assets/colddrink.jpg',
    'Juices': 'lib/Images/Assets/juice.jpg',
    'Snack': 'lib/Images/Assets/snack1.jpg',
  };

  @override
  Widget build(BuildContext context) {
    final Color scaffoldBg = Theme.of(context).scaffoldBackgroundColor;
    return Scaffold(
      backgroundColor: scaffoldBg,

      // 🔵 استبدال الـ AppBar القديم بالقالب الموحد مع تمرير الترحيب والسلة
      appBar: CustomAppBar(
        showBackButton: false, // لأنها شاشة رئيسية
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Hello, Student! 👋",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF343485), // غيرنا اللون للكحلي الموحد
              ),
            ),
            Text(
              "What would you like to eat today?",
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700], // لون أغمق قليلاً ليناسب الخلفية الزرقاء
              ),
            ),
          ],
        ),
        actions: [
          _buildAppBarAction(Icons.shopping_cart_outlined, isCart: true),
          const SizedBox(width: 10),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            _buildModernSearchBar(),
            _buildCategoryToggles(),
            _buildPromotionCard(),
            const SizedBox(height: 10),
            _buildTopCategories(), // الجزئية المضافة بناءً على طلبك
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text("$selectedType",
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

  // ميثود التوب كاتيغوريز الموحدة والمحدثة
  Widget _buildTopCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Text("Quick Access",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        SizedBox(
          height: 120,
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collectionGroup('menu').snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              // تجميع الكاتيجوريز الموجودة في الداتابيز والتي نطابقها يدوياً
              Set<String> uniqueCategories = {};
              for (var doc in snapshot.data!.docs) {
                var data = doc.data() as Map<String, dynamic>;
                String? cat = data['category']?.toString().trim();

                if (cat != null) {
                  // التحقق من وجود الاسم في الخريطة (مع مراعاة حالة الأحرف)
                  if (categoryImages.keys.any((key) => key.toLowerCase() == cat.toLowerCase())) {
                    // نضيف الاسم كما هو موجود في المفاتيح (Keys) لضمان جلب الصورة صح
                    uniqueCategories.add(categoryImages.keys.firstWhere((k) => k.toLowerCase() == cat.toLowerCase()));
                  }
                }
              }

              List<String> categoriesList = uniqueCategories.toList();
              if (categoriesList.isEmpty) return const SizedBox.shrink();

              return ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(left: 16),
                itemCount: categoriesList.length,
                itemBuilder: (context, index) {
                  String catName = categoriesList[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CategoryMealsScreen(categoryName: catName),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(right: 20),
                      child: Column(
                        children: [
                          Container(
                            width: 75,
                            height: 75,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.black.withOpacity(0.08),
                                    blurRadius: 12,
                                    offset: const Offset(0, 5) // دفع الظل للأسفل قليلاً
                                )
                              ],
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                categoryImages[catName]!,
                                // BoxFit.cover هو السر لجعل الصورة تملأ الدائرة بالكامل
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.fastfood, color: Colors.grey),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(catName,
                              style:  TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).textTheme.bodyMedium?.color,)),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // أضيفي هذا المتغير في أعلى الكلاس (State) ليكون متحكماً في الحالة
  bool _showIntro = true;
  double _dragOffset = 0.0;

  @override
  void initState() {
    super.initState();
    // مؤقت يغير الحالة بعد 3 ثوانٍ من فتح الشاشة
    Future.delayed(const Duration(seconds: 10), () {
      if (mounted) {
        setState(() {
          _showIntro = false;
        });
      }
    });
  }

  Widget _buildPromotionCard() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragEnd: (details) {
        // إذا سحب لفوق (سرعة سالبة) أو لتحت (سرعة موجبة) رح يبدل
        if (details.primaryVelocity!.abs() > 50) {
          setState(() {
            _showIntro = !_showIntro;
          });
        }
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        transitionBuilder: (Widget child, Animation<double> animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                  begin: const Offset(0, 0.05),
                  end: Offset.zero
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: _showIntro ? _buildAppIntroCard() : _buildMainPromotionLogic(),
      ),
    );
  }

  Widget _buildAppIntroCard() {
    return const DynamicBanner(
      key: ValueKey(1),
      isPromotion: true,
      customTitle: "Uni-Delivery ",
      customSubtitle: "Your campus hub! Order from the cafeteria, suggest meals, or join our delivery team...",
      customImagePath: "lib/Images/Assets/Logo.jpg",
    );
  }

  Widget _buildMainPromotionLogic() {
    return const DynamicBanner(
      key: ValueKey(2),
      isPromotion: true, // هذه صحيحة عندك
    );
  }
// ميثود داخلية لتوزيع المحتوى داخل الحاوية الموحدة
  Widget _buildPromotionContent(AsyncSnapshot<QuerySnapshot> snapshot) {
    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
      return _buildDefaultPromotionCard(); // تأكدي أن هذه الميثود ترجع Column أو Row فقط بدون Container خارجي
    }

    var lastOrderData = snapshot.data!.docs.first.data() as Map<String, dynamic>;
    var itemsList = lastOrderData['items'] as List<dynamic>? ?? [];

    if (itemsList.isEmpty) return _buildDefaultPromotionCard();

    var lastMeal = itemsList[0] as Map<String, dynamic>;
    lastMeal['cafeteriaName'] = lastOrderData['cafeteriaName'] ?? "";
    return _buildReorderCard(lastMeal); // تأكدي أن هذه الميثود ترجع محتوى فقط بدون Container خارجي
  }

  Widget _buildReorderCard(Map<String, dynamic> meal) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        // هذا التعديل ممتاز
        gradient: LinearGradient(colors: [Theme.of(context).primaryColor, Theme.of(context).primaryColor.withOpacity(0.7)]),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: (meal['image'] != null && meal['image'] != "")
                ? Image.network(meal['image'], width: 50, height: 50, fit: BoxFit.cover)
                :  Icon(Icons.fastfood, color: Theme.of(context).cardColor, size: 40),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Order Again?", style: TextStyle(color: Colors.white70, fontSize: 12)),
                Text(
                  meal['itemName'] ?? meal['name'] ?? "Meal",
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
                'itemName': meal['itemName'] ?? meal['name'] ?? "Meal",
                'price': meal['price'] ?? 0.0,
                'image': meal['image'] ?? "",
                'cafeteriaName': meal['cafeteriaName'] ?? "",
                'quantity': 1,
                'size': meal['size'] ?? "",
                'customExtras': meal['extras'] ?? [],
                'customRemovals': meal['removals'] ?? [],
              };

              if (CartManager.isCompatible(itemToAdd)) {
                CartManager.addToCart(itemToAdd);
                _showSuccessSnackBar(itemToAdd['itemName']);
              } else {
                _showNewCartDialog(itemToAdd);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).cardColor,
              foregroundColor: Theme.of(context).primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text("Re-order"),
          ),
        ],
      ),
    );
  }

  void _showNewCartDialog(Map<String, dynamic> newItem) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("New Cart?", textAlign: TextAlign.left),
        content: const Text(
          "You have items from another restaurant in your cart. Would you like to clear the cart and start a new order for this restaurant?",
          textAlign: TextAlign.left,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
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
      SnackBar(
        content: Text("Added $name to cart!"),
        backgroundColor: Theme.of(context).primaryColor,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Widget _buildDefaultPromotionCard() {
    return const DynamicBanner(
      isPromotion: true, // تأكدي أنها true هنا أيضاً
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
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [BoxShadow(color: Theme.of(context).primaryColor.withOpacity(0.05), blurRadius: 15)],
          ),
          child:  Row(
            children: [
              SizedBox(width: 15),
              Icon(Icons.search, color: Theme.of(context).primaryColor),
              SizedBox(width: 10),
              Flexible(
                child: Text(
                  "Search for meals or cafeteria",
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryToggles() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildChip("Cafeterias"),
            const SizedBox(width: 10),
            _buildChip("Restaurants"),
          ],
        ),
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
          color: isSelected ? Theme.of(context).primaryColor : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: isSelected ? Theme.of(context).primaryColor : Theme.of(context).dividerColor.withOpacity(0.1)),
        ),
        child: Text(title, style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey[600],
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
            color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [BoxShadow(color: Theme.of(context).primaryColor.withOpacity(0.05), blurRadius: 10)],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: (data['image'] != null && data['image'] != "")
                  ? Image.network(data['image'].toString(), width: 70, height: 70, fit: BoxFit.cover)
                  : Container(width: 70, height: 70, color: Theme.of(context).primaryColor.withOpacity(0.1), child: Icon(Icons.restaurant, color:Theme.of(context).primaryColor)),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data['name'] ?? "Unnamed", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).textTheme.bodyLarge?.color)),
                  Text(data['location'] ?? "Campus", style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 12)),
                  const SizedBox(height: 5),
                   Row(
                    children: [
                      Icon(Icons.arrow_forward_ios, size: 14, color: Theme.of(context).primaryColor.withOpacity(0.3)),
                      Text(" 4.5", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      SizedBox(width: 10),
                      Icon(Icons.access_time, color: Colors.grey, size: 14),
                      Text(" 10-15 min", style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  )
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 14, color: Theme.of(context).primaryColor.withOpacity(0.3)),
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
            if (isCart) {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const CartScreen()));
            }
          },
          icon: Icon(icon, color: Theme.of(context).iconTheme.color),
        ),
        if (isCart)
          ValueListenableBuilder<List<Map<String, dynamic>>>(
            valueListenable: CartManager.selectedItemsNotifier,
            builder: (context, items, child) {
              if (items.isEmpty) return const SizedBox.shrink();
              return Positioned(
                right: 8,
                top: 12,
                child: CircleAvatar(
                  radius: 8,
                  backgroundColor: Colors.red,
                  child: Text(
                    items.length.toString(),
                    style: const TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
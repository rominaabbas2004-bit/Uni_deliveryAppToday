import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../cafeterias/meals_screen.dart';
import '../../widgets/custom_app_bar.dart';
import '../../utils/app_themes.dart';

class CategoryMealsScreen extends StatelessWidget {
  final String categoryName;

  const CategoryMealsScreen({super.key, required this.categoryName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: CustomAppBar(
        showBackButton: true, // للسماح للمستخدم بالرجوع لشاشة الهوم
        centerTitle: true,    // لجعل اسم التصنيف (مثل: وجبات سريعة) في المنتصف
        title: Text(
          categoryName,
          style: const TextStyle(
            color: Color(0xFF343485), // الكحلي الموحد
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collectionGroup('menu').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No meals found."));
          }

          var filteredMeals = snapshot.data!.docs.where((doc) {
            var data = doc.data() as Map<String, dynamic>;
            String dbCat = (data['category'] ?? "").toString().trim().toLowerCase();
            String targetCat = categoryName.trim().toLowerCase();

            if (targetCat == "sandwiches") {
              return dbCat == "sandwiches" || dbCat == "sandwich";
            } else if (targetCat == "hot drinks") {
              return dbCat == "hot drinks" || dbCat == "hot drink";
            } else if (targetCat == "cold drink") {
              return dbCat == "cold drink" || dbCat == "cold drinks";
            } else if (targetCat == "juices") {
              return dbCat == "juices" || dbCat == "juice";
            } else if (targetCat == "snack") {
              return dbCat == "snack" || dbCat == "snacks";
            }
            return dbCat == targetCat;
          }).toList();

          if (filteredMeals.isEmpty) {
            return Center(child: Text("No items found in $categoryName"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filteredMeals.length,
            itemBuilder: (context, index) {
              QueryDocumentSnapshot mealDoc = filteredMeals[index];
              var mealData = mealDoc.data() as Map<String, dynamic>;
              String mealName = (mealData['name'] ?? mealData['itemName'] ?? 'Unnamed Meal').toString().trim();

              // استخراج ID الكافتيريا من مسار الوجبة
              String? cafId = mealDoc.reference.parent.parent?.id;

              return FutureBuilder<DocumentSnapshot>(
                // جلب بيانات الكافتيريا الأب
                future: FirebaseFirestore.instance.collection('cafeterias').doc(cafId).get(),
                builder: (context, cafSnapshot) {
                  String displayedCafName = "Campus Cafeteria";

                  if (cafSnapshot.hasData && cafSnapshot.data!.exists) {
                    var cafData = cafSnapshot.data!.data() as Map<String, dynamic>;
                    displayedCafName = cafData['name'] ?? cafData['Name'] ?? "Cafeteria";
                  }

                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    elevation: 0,
                    color: Theme.of(context).cardColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                      side: BorderSide(color: Theme.of(context).dividerColor.withOpacity(0.1)),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      onTap: () => _navigateToCafeteria(context, mealDoc, mealName),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          mealData['image'] ?? '',
                          width: 70, height: 70, fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(width: 70, height: 70, color: Colors.grey[100], child: const Icon(Icons.fastfood, color: Colors.grey)),
                        ),
                      ),
                      title: Text(mealName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("${mealData['price']} JOD",
                              style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.w800, fontSize: 14),                            ),
                            const SizedBox(height: 6),
                            // السطر الأول: اسم الكافتيريا باللون الأزرق ليعطي انطباع الرابط
                            Row(
                              children: [
                                Icon(Icons.location_on_outlined, size: 14, color: Theme.of(context).primaryColor),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    "Available at: $displayedCafName",
                                    style:  TextStyle(
                                      color: Theme.of(context).primaryColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      decoration: TextDecoration.underline, // إضافة خط ليوضح أنه قابل للضغط
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            // السطر الثاني: نص التلميح الذي طلبتِه
                            const Text(
                              "Click to view item in their restaurant ➔",
                              style: TextStyle(
                                color: Colors.black45,
                                fontSize: 10,
                                fontWeight: FontWeight.w400,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // تغيير الأيقونة لتكون أكثر تعبيراً عن "المطعم"
                      trailing: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          color: Theme.of(context).primaryColor,
                          size: 20,
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  void _navigateToCafeteria(BuildContext context, QueryDocumentSnapshot mealDoc, String exactMealName) async {
    String? extractedCafId = mealDoc.reference.parent.parent?.id;

    if (extractedCafId == null || extractedCafId.isEmpty) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      DocumentSnapshot cafDoc = await FirebaseFirestore.instance
          .collection('cafeterias')
          .doc(extractedCafId)
          .get();

      if (context.mounted) Navigator.pop(context);

      String finalCafName = "Cafeteria";
      if (cafDoc.exists) {
        var cafData = cafDoc.data() as Map<String, dynamic>;
        finalCafName = cafData['name'] ?? cafData['Name'] ?? extractedCafId;
      }

      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MealsScreen(
              cafeteriaId: extractedCafId,
              cafeteriaName: finalCafName,
              // نرسل الاسم الصريح مع العلامة لضمان التطابق التام في الشاشة التالية
              scrollToMealId: "EXACT_${exactMealName.trim().toLowerCase()}",
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) Navigator.pop(context);
    }
  }
}
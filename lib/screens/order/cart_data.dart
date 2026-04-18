import 'package:flutter/material.dart';

class CartManager {
  static ValueNotifier<List<Map<String, dynamic>>> selectedItemsNotifier = ValueNotifier([]);
  static List<Map<String, dynamic>> get selectedItems => selectedItemsNotifier.value;

  // القائمة الذهبية: المطاعم المسموح خلطها مع بعضها
  // ملاحظة: يجب أن تكون الأحرف هنا صغيرة (lowercase) لأننا نحول اسم المطعم لصغير عند الفحص
  static const List<String> groupA = [
    'blk',
    'the camel',
    'ta3meah',
    'shalomoneh',
    'grasty'
  ];

  // دالة لفحص التوافق
  static bool isCompatible(Map<String, dynamic> newItem) {
    if (selectedItems.isEmpty) return true;

    // جلب اسم المطعم الموجود حالياً في السلة
    String currentCafInCart = (selectedItems.first['cafeteriaName'] ?? "").toString().toLowerCase().trim();
    // جلب اسم المطعم الجديد المراد إضافته
    String newItemCaf = (newItem['cafeteriaName'] ?? "").toString().toLowerCase().trim();

    bool isCurrentInGroupA = groupA.contains(currentCafInCart);
    bool isNewInGroupA = groupA.contains(newItemCaf);

    // المنطق البرمجي:
    // 1. مسموح إذا كان المطعم الجديد هو نفس المطعم الموجود أصلاً في السلة
    // 2. مسموح إذا كان المطعم الحالي من القائمة A والمطعم الجديد أيضاً من القائمة A
    if (currentCafInCart == newItemCaf || (isCurrentInGroupA && isNewInGroupA)) {
      return true;
    }

    // غير ذلك (مثلاً مطعم من A مع مطعم خارجي، أو مطعمين خارجيين مختلفين) -> ارفض الإضافة المباشرة
    return false;
  }

  static void clearCart() {
    selectedItemsNotifier.value = [];
  }

  static void addToCart(Map<String, dynamic> item) {
    List<Map<String, dynamic>> tempItems = List.from(selectedItemsNotifier.value);

    int index = tempItems.indexWhere((i) =>
    i['itemName'] == item['itemName'] &&
        i['size'] == item['size'] &&
        i['customExtras'].toString() == item['customExtras'].toString());

    if (index != -1) {
      tempItems[index]['quantity'] += 1;
    } else {
      item['quantity'] = 1;
      tempItems.add(item);
    }
    selectedItemsNotifier.value = tempItems;
  }

  static void removeFromCart(int index) {
    List<Map<String, dynamic>> tempItems = List.from(selectedItemsNotifier.value);
    if (index >= 0 && index < tempItems.length) {
      if (tempItems[index]['quantity'] > 1) {
        tempItems[index]['quantity'] -= 1;
      } else {
        tempItems.removeAt(index);
      }
      selectedItemsNotifier.value = tempItems;
    }
  }

  static void incrementQuantity(int index) {
    List<Map<String, dynamic>> tempItems = List.from(selectedItemsNotifier.value);
    if (index >= 0 && index < tempItems.length) {
      tempItems[index]['quantity'] += 1;
      selectedItemsNotifier.value = tempItems;
    }
  }
}
class CartManager {
  static List<Map<String, dynamic>> selectedItems = [];

  static void addToCart(Map<String, dynamic> item) {
    // ابحثي إذا كانت الوجبة بنفس المواصفات (الاسم، الحجم، والإضافات) موجودة مسبقاً
    int index = selectedItems.indexWhere((i) =>
    i['itemName'] == item['itemName'] &&
        i['size'] == item['size'] &&
        i['customExtras'].toString() == item['customExtras'].toString()
    );

    if (index != -1) {
      selectedItems[index]['quantity'] += 1;
    } else {
      // التأكد من وجود الحقول الأساسية حتى لا يعطي خطأ في سكرين السلة
      item['quantity'] = 1;
      item['customExtras'] ??= [];
      item['customRemovals'] ??= [];
      selectedItems.add(item);
    }
  }
}
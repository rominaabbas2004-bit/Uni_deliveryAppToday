import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget title; // 👈 غيرناها لـ Widget عشان تقبل أي شيء (Text أو Column)
  final bool showBackButton;
  final List<Widget>? actions;
  final double height; // أضفت لكِ التحكم في الطول إذا لزم الأمر
  final bool centerTitle;

  const CustomAppBar({
    super.key,
    required this.title,
    this.showBackButton = false,
    this.actions,
    this.height = kToolbarHeight, // القيمة الافتراضية للطول
    this.centerTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFFE3F2FD), // الأزرق الفاتح الموحد
      elevation: 0,
      centerTitle: centerTitle, // خليناها false عشان لو في Column تطلع مرتبة
      toolbarHeight: height,

      // سهم الرجوع الموحد
      leading: showBackButton
          ? IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF343485), size: 20),
        onPressed: () => Navigator.pop(context),
      )
          : null,

      // الحواف المنحنية الموحدة
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),
      ),

      // العنوان (صار يقبل Column الترحيب الآن)
      title: title,

      // الأيقونات المتغيرة
      actions: actions,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(height);
}
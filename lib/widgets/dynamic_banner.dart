import 'package:flutter/material.dart';

class DynamicBanner extends StatelessWidget {
  final String? customTitle;
  final String? customSubtitle;
  final String? customImagePath;
  final bool isPromotion;

  const DynamicBanner({
    super.key,
    this.customTitle,
    this.customSubtitle,
    this.customImagePath,
    this.isPromotion = false,
  });

  Map<String, dynamic> getGreetingDetails() {
    int hour = DateTime.now().hour;
    if (hour >= 7 && hour < 17) {
      return {
        "title": "Earn While You Learn! 💸",
        "subtitle": "Join our student delivery team now and start earning.",
        "imagePath": "lib/Images/Assets/just.jpg",
        "action": "runner",
      };
    } else {
      return {
        "title": "What's Cooking Tomorrow? 🥗",
        "subtitle": "Suggest tomorrow's meal and vote on suggestions.",
        "imagePath": "lib/Images/Assets/Dinner_Highlight.png",
        "action": "vote",
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    final details = getGreetingDetails();
    const Color lightBlueBg = Color(0xFFE1F5FE);
    const Color darkText = Color(0xFF01579B);
    final String finalImagePath = customImagePath ?? details['imagePath'];

    return InkWell(
      onTap: () => _handleBannerClick(context, details['action']),
      borderRadius: BorderRadius.circular(25),
      child: Container(
        width: double.infinity,
        height: 180,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: lightBlueBg,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: Stack(
            children: [
              // هذا هو الكود الصحيح لتعويض الـ Positioned القديم
              Positioned(
                top: 0,
                right: 0,
                bottom: 0,
                width: MediaQuery.of(context).size.width * 0.75,
                child: isPromotion
                    ? ClipPath(
                  clipper: OvalClipper(), // تأكدي أن كلاس OvalClipper موجود أسفل الملف
                  child: ShaderMask(
                    shaderCallback: (Rect bounds) {
                      return LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.black, // الجزء الواضح
                          Colors.black.withOpacity(0.1), // الجزء المتلاشي (الهايلايت)
                        ],
                        stops: const [0.1, 0.9],
                      ).createShader(bounds);
                    },
                    blendMode: BlendMode.dstIn,
                    child: Image.asset(
                      finalImagePath, // تأكدي من استخدام المتغير الصحيح للمسار
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const SizedBox(),
                    ),
                  ),
                )
                    : const SizedBox(),
              ),

              // 2. المحتوى النصي
              Padding(
                padding: const EdgeInsets.all(22.0),
                child: Row(
                  children: [
                    Expanded(
                      flex: 5, // النص بياخد المساحة اليسار
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            customTitle ?? details['title'],
                            style: const TextStyle(
                              color: darkText,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            customSubtitle ?? details['subtitle'],
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: darkText.withOpacity(0.9),
                              fontSize: 14,
                              height: 1.4,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(flex: 4), // مساحة فارغة لظهور الصورة خلفها
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleBannerClick(BuildContext context, String action) {
    debugPrint("Clicked action: $action");
  }
}

class OvalClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();

    // نبدأ من الزاوية العلوية اليمنى
    path.moveTo(size.width, 0);

    // نرسم منحنى ناعم يبدأ من حوالي 40% من عرض المساحة المخصصة
    // هذا سيجعل الصورة تبدو كأنها "تنبثق" من الخلفية
    path.quadraticBezierTo(
      size.width * 0.4,
      size.height * 0.4,
      size.width,
      size.height,
    );

    // نغلق المسار لليمين وللأعلى
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../Settings/change_password_screen.dart';
import '../auth/login_screen.dart';
import '../../widgets/custom_app_bar.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _orderNotifications = true;
  bool _offersNotifications = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      String uid = FirebaseAuth.instance.currentUser!.uid;
      DocumentSnapshot userDoc = await FirebaseFirestore.instance.collection('users').doc(uid).get();

      if (userDoc.exists && userDoc.data() != null) {
        Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;
        setState(() {
          _orderNotifications = data.containsKey('order_notifications')
              ? data['order_notifications'] : true;
          _offersNotifications = data.containsKey('offers_notifications')
              ? data['offers_notifications'] : false;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading settings: $e");
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateNotification(String field, bool value) async {
    try {
      String uid = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        field: value,
      });
    } catch (e) {
      debugPrint("Error updating $field: $e");
    }
  }
  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }
  Future<void> _deleteUserAccount() async {
    setState(() => _isLoading = true);
    try {
      User? user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        String uid = user.uid;

        // 1. حذف البيانات من Firestore
        await FirebaseFirestore.instance.collection('users').doc(uid).delete();

        // 2. حذف الحساب من Auth
        await user.delete();

        // 3. الخروج النهائي
        await FirebaseAuth.instance.signOut();

        // 4. التوجيه (مع التأكد من إغلاق أي شاشة فرعية أولاً)
        if (mounted) {
          // نستخدم التوجيه الجذري للتخلص من كل سجل الصفحات
          Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Account deleted successfully.")),
          );
        }
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        _showSnackBar("Security: Please re-login before deleting your account.");
      } else {
        _showSnackBar(e.message ?? "An error occurred");
      }
    } catch (e) {
      _showSnackBar("Error: $e");
    } finally {
      // التأكد من عدم تحديث الحالة إذا غادرنا الشاشة فعلياً
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: CustomAppBar(
        showBackButton: true, // للسماح للمستخدم بالعودة لشاشة البروفايل
        centerTitle: true,    // لجعل كلمة Settings في المنتصف
        title: const Text(
          "Settings",
          style: TextStyle(
            color: Color(0xFF343485), // الكحلي الموحد
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF343485)))
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader("Notifications"),
          _buildContainer([
            _buildSwitchTile("Order Status Updates", _orderNotifications, (val) {
              setState(() => _orderNotifications = val);
              _updateNotification('order_notifications', val);
            }),
            const Divider(height: 1),
            _buildSwitchTile("Offers & Promotions", _offersNotifications, (val) {
              setState(() => _offersNotifications = val);
              _updateNotification('offers_notifications', val);
            }),
          ]),
          const SizedBox(height: 25),
          _buildSectionHeader("Account & Privacy"),
          _buildContainer([
            _buildListTile(Icons.lock_outline, "Change Password", () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ChangePasswordScreen()));
            }),
          ]),
          const SizedBox(height: 40),
          _buildContainer([
            _buildListTile(Icons.delete_forever, "Delete Account", () => _showDeleteDialog(), color: Colors.red),
          ]),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
        padding: const EdgeInsets.only(left: 8, bottom: 8),
        child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF343485))));
  }

  Widget _buildContainer(List<Widget> children) {
    return Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))]),
        child: Column(children: children));
  }

  Widget _buildSwitchTile(String title, bool value, Function(bool) onChanged) {
    return SwitchListTile(title: Text(title, style: const TextStyle(fontSize: 15)), value: value, onChanged: onChanged, activeColor: const Color(0xFF343485));
  }

  Widget _buildListTile(IconData icon, String title, VoidCallback onTap, {Color color = Colors.black}) {
    return ListTile(
        leading: Icon(icon, color: color, size: 22),
        title: Text(title, style: TextStyle(color: color, fontSize: 15)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
        onTap: onTap);
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Delete Account"),
        content: const Text("Are you sure you want to delete your account? All your data will be permanently removed."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
              onPressed: () {
                Navigator.pop(context);
                _deleteUserAccount();
              },
              child: const Text("Delete", style: TextStyle(color: Colors.red))),
        ],
      ),
    );
  }
}
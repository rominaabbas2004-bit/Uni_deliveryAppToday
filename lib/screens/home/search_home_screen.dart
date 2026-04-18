import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../cafeterias/meals_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String searchQuery = ""; // النص الذي يبحث عنه المستخدم

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Container(
          height: 45,
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(15),
          ),
          child: TextField(
            autofocus: true,
            decoration: const InputDecoration(
              hintText: "Search for cafeteria...",
              prefixIcon: Icon(Icons.search, color: Colors.grey),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 10),
            ),
            onChanged: (value) {
              setState(() {
                searchQuery = value.toLowerCase(); // تحديث البحث مع كل حرف
              });
            },
          ),
        ),
      ),
      body: searchQuery.isEmpty
          ? _buildInitialView() // عرض واجهة "ابدأ البحث" إذا كان الحقل فارغاً
          : _buildSearchResults(), // عرض النتائج من Firestore
    );
  }

  Widget _buildSearchResults() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('cafeterias').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        // فلترة النتائج بناءً على الاسم
        var results = snapshot.data!.docs.where((doc) {
          String name = doc['name'].toString().toLowerCase();
          return name.contains(searchQuery);
        }).toList();

        if (results.isEmpty) {
          return const Center(child: Text("No results found."));
        }

        return ListView.builder(
          itemCount: results.length,
          itemBuilder: (context, index) {
            var data = results[index].data() as Map<String, dynamic>;
            return ListTile(
              leading: const Icon(Icons.restaurant, color: Colors.blue),
              title: Text(data['name']),
              subtitle: Text(data['location'] ?? ""),
              onTap: () {
                // الانتقال لصفحة الوجبات عند الضغط على النتيجة
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MealsScreen(
                      cafeteriaId: results[index].id,
                      cafeteriaName: data['name'],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildInitialView() {
    return const Center(
      child: Text("Type something to search...", style: TextStyle(color: Colors.grey)),
    );
  }
}
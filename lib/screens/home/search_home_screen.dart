import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../cafeterias/meals_screen.dart';
import '../../widgets/custom_app_bar.dart';
import '../../utils/app_themes.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String searchQuery = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      // 1️⃣ استخدام الكستم أب بار الموحد
      appBar: CustomAppBar(
        showBackButton: true,
        title: Container(
          height: 45,
          decoration: BoxDecoration(
            color: Colors.white, // أبيض ليبرز فوق الأزرق الفاتح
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
                searchQuery = value.toLowerCase();
              });
            },
          ),
        ),
      ),

      body: searchQuery.isEmpty
          ? _buildInitialView()
          : _buildSearchResults(),
    );
  }

  Widget _buildSearchResults() {
    return StreamBuilder<QuerySnapshot>(
      // تأكدي أن اسم الكولكشن في فايربيز هو 'cafeterias' تماماً
      stream: FirebaseFirestore.instance.collection('cafeterias').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text("Something went wrong"));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("No cafeterias available."));
        }

        // فلترة النتائج بناءً على الاسم الموجود في الفايربيز
        var results = snapshot.data!.docs.where((doc) {
          // تأكدي أن الحقل في فايربيز اسمه 'name' وليس 'Name'
          String name = (doc.data() as Map<String, dynamic>)['name']?.toString().toLowerCase() ?? "";
          return name.contains(searchQuery);
        }).toList();

        if (results.isEmpty) {
          return const Center(child: Text("No results found."));
        }

        return ListView.builder(
          itemCount: results.length,
          itemBuilder: (context, index) {
            var doc = results[index];
            var data = doc.data() as Map<String, dynamic>;

            return ListTile(
              leading: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: data['image'] != null && data['image'] != ""
                      ? Image.network(
                    data['image'],
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        Icon(Icons.restaurant, color: Theme.of(context).primaryColor),
                  )
                      : Icon(Icons.restaurant, color: Theme.of(context).primaryColor),
                ),
              ),
              title: Text(data['name'] ?? "Unknown", style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                data['location'] ?? "No location",
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MealsScreen(
                      cafeteriaId: doc.id,
                      cafeteriaName: data['name'] ?? "Cafeteria",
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
    return  Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_rounded, size: 80, color: Theme.of(context).primaryColor.withOpacity(0.2)),
          const SizedBox(height: 10),
          const Text("Type something to search...", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
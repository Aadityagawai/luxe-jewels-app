import 'package:flutter/material.dart';
import '../models/category.dart';
import '../theme/app_theme.dart';
import 'product_listing_screen.dart';

class SubCategoryScreen extends StatelessWidget {
  final Category category;

  const SubCategoryScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final subcategories = category.subcategories ?? [];

    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: AppBar(
        title: Text(category.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: subcategories.isEmpty
          ? Center(
              child: TextButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProductListingScreen(
                        categoryId: category.id,
                        title: category.name,
                      ),
                    ),
                  );
                },
                child: const Text('View all products in this category'),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: subcategories.length,
              itemBuilder: (context, index) {
                final sub = subcategories[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProductListingScreen(
                          categoryId: category.id,
                          search: sub.name,
                          title: sub.name,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    constraints: const BoxConstraints(minHeight: 100),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(13),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
                          child: sub.image != null
                              ? Image.network(
                                  'https://jewellery.turnkeyinfotech.live/storage/${sub.image}',
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  width: 100,
                                  color: AppTheme.lightGold,
                                  child: const Icon(Icons.list, color: Colors.white),
                                ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  sub.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: AppTheme.deepBrown,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Explore Collections',
                                  style: TextStyle(color: Colors.grey, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: AppTheme.darkGold),
                        const SizedBox(width: 16),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

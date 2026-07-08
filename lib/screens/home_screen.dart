import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_application_2/models/product.dart';
import 'package:flutter_application_2/widgets/product_card.dart';
import 'package:flutter_application_2/utils/seeder.dart';
import 'package:flutter_application_2/core/theme/theme_provider.dart';
import 'package:provider/provider.dart';

class ProductsListScreen extends StatelessWidget {
  const ProductsListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final int crossAxisCount = screenWidth > 900 ? 4 : (screenWidth > 600 ? 3 : 2);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: CustomScrollView(
          slivers: [
            // --- Custom Modern Header ---
            SliverAppBar(
              expandedHeight: 140.0,
              floating: true,
              pinned: true,
              elevation: 0,
              backgroundColor: theme.scaffoldBackgroundColor,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                title: Text(
                  'اكتشف\nأحدث المنتجات ✨',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: theme.colorScheme.onSurface,
                    height: 1.2,
                  ),
                ),
                centerTitle: false,
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(left: 16.0, top: 8),
                  child: Row(
                    children: [
                      Consumer<ThemeProvider>(
                        builder: (context, themeProvider, child) {
                          return _buildHeaderActionIcon(
                            icon: themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode_outlined,
                            onTap: () => themeProvider.toggleTheme(),
                            theme: theme,
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      _buildHeaderActionIcon(
                        icon: Icons.logout_rounded,
                        onTap: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              title: const Text('تسجيل الخروج', style: TextStyle(fontWeight: FontWeight.bold)),
                              content: const Text('هل أنت متأكد من رغبتك في تسجيل الخروج؟'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context, false),
                                  child: const Text('إلغاء'),
                                ),
                                ElevatedButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: theme.colorScheme.error,
                                    elevation: 0,
                                  ),
                                  child: const Text('خروج'),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            await FirebaseAuth.instance.signOut();
                          }
                        },
                        theme: theme,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // --- Product Grid ---
            SliverPadding(
              padding: const EdgeInsets.only(left: 20, right: 20, bottom: 100),
              sliver: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('products').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SliverFillRemaining(
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error_outline, size: 64, color: theme.colorScheme.error),
                            const SizedBox(height: 16),
                            Text('حدث خطأ: ${snapshot.error}', style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return SliverFillRemaining(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.inventory_2_outlined, size: 80, color: theme.colorScheme.onSurface.withOpacity(0.2)),
                              const SizedBox(height: 24),
                              Text(
                                'لا توجد منتجات حالياً',
                                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'اضغط أدناه لإضافة منتجات تجريبية للقاعدة',
                                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.6)),
                              ),
                              const SizedBox(height: 32),
                              ElevatedButton.icon(
                                onPressed: () async {
                                  showDialog(
                                    context: context,
                                    barrierDismissible: false,
                                    builder: (context) => const Center(child: CircularProgressIndicator()),
                                  );
                                  try {
                                    await DatabaseSeeder.seedProducts();
                                    if (!context.mounted) return;
                                    Navigator.pop(context);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('تم بذر المنتجات بنجاح!'), backgroundColor: Colors.green),
                                    );
                                  } catch (e) {
                                    if (!context.mounted) return;
                                    Navigator.pop(context);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('خطأ: $e'), backgroundColor: theme.colorScheme.error),
                                    );
                                  }
                                },
                                icon: const Icon(Icons.auto_awesome),
                                label: const Text('إضافة بيانات تجريبية'),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  final docs = snapshot.data!.docs;
                  final productsList = docs.map((doc) {
                    return ProductModel.fromDoc(doc.data() as Map<String, dynamic>, doc.id);
                  }).toList();

                  return SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                      childAspectRatio: 0.68, // نسبة تناسب الكارت الجديدة
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return ProductCard(product: productsList[index]);
                      },
                      childCount: productsList.length,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderActionIcon({required IconData icon, required VoidCallback onTap, required ThemeData theme}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Icon(icon, color: theme.colorScheme.onSurface, size: 24),
      ),
    );
  }
}
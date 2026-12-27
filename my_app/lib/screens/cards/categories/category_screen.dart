import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_app/config/app_colors.dart';
import 'package:my_app/config/app_url.dart';
import 'package:my_app/controllers/category_controller.dart';
import 'package:my_app/routes/app_routes.dart';

class CategoryScreen extends GetView<CategoryController> {
  const CategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7FC),
      appBar: AppBar(
        backgroundColor: AppColors.bgColor,
        elevation: 0,
        title: const Text(
          'Categories',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.bgColor,
        elevation: 4,
        onPressed: () {
          Get.toNamed(AppRoutes.categoryAdd);
        },
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (value) => controller.searchCategory(value),
              decoration: InputDecoration(
                hintText: 'Search',
                hintStyle: TextStyle(color: Colors.grey.shade400),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 0,
                  horizontal: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.bgColor,
                    width: 1.5,
                  ),
                ),
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
              ),
            ),
          ),

          // Categories List
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value == true) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.bgColor),
                );
              }
              final categories = controller.filterCategories;

              if (categories.isEmpty) {
                return const Center(
                  child: Text(
                    'No categories found...',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                );
              }

              return ListView.separated(
                itemCount: categories.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, color: Colors.black12),
                itemBuilder: (context, index) {
                  final category = categories[index];

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: category.image == null
                          ? const SizedBox(
                              width: 70,
                              height: 70,
                              child: Icon(Icons.category_outlined),
                            )
                          : Image.network(
                              "${AppUrl.imageUrl}${category.image}",
                              width: 70,
                              height: 70,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const SizedBox(
                                width: 70,
                                height: 70,
                                child: Icon(Icons.broken_image_outlined),
                              ),
                            ),
                    ),
                    title: Text(
                      category.categoryName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),
                    subtitle: Text(
                      category.description ?? '',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Obx(() {
                      final isDeletingID =
                          controller.deletingId.value == category.id;

                      if (isDeletingID) {
                        return const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: AppColors.bgColor,
                            strokeWidth: 2.5,
                          ),
                        );
                      }

                      return PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert, color: Colors.grey),
                        onSelected: (value) {
                          if (value == 'edit') {
                            Get.toNamed(
                              AppRoutes.categoryEdit,
                              arguments: category,
                            );
                          } else if (value == 'delete') {
                            controller.deleteCategory(category);
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem<String>(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.edit,
                                  color: AppColors.bgColor,
                                  size: 20,
                                ),
                                SizedBox(width: 12),
                                Text('Edit'),
                              ],
                            ),
                          ),
                          const PopupMenuItem<String>(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete, color: Colors.red, size: 20),
                                SizedBox(width: 12),
                                Text(
                                  'Delete',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}

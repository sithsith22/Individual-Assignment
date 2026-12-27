import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_app/config/app_colors.dart';
import 'package:my_app/models/category_model.dart';
import 'package:my_app/services/category_service.dart';

class CategoryController extends GetxController {
  //field
  final CategoryService service;

  final isLoading = false.obs;
  final categories = <CategoryModel>[].obs;
  final textSearch = ''.obs;
  final deletingId = ''.obs;
  StreamSubscription<List<CategoryModel>>? _subscription;

  // constructor
  CategoryController(this.service);

  @override
  void onInit() {
    super.onInit();
    showCategories();
  }

  // add category
  Future<bool> addCategory({
    required String categoryName,
    String? description,
    XFile? image,
  }) async {
    try {
      isLoading.value = true;
      final success =
          await service.addCategory(categoryName, description, image);
      if (success) showCategories();
      return success;
    } catch (ex) {
      Get.snackbar(
        'Errors',
        'Error: ${ex.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 5),
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updateCategory({
    required String categoryId,
    required String categoryName,
    String? description,
    XFile? image,
  }) async {
    try {
      isLoading.value = true;
      final result = await service.updateCategory(
        categoryId,
        categoryName,
        description,
        image,
      );
      showCategories();
      return result;
    } catch (ex) {
      Get.snackbar(
        'Errors',
        'Error: ${ex.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 5),
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // delete category
  Future<void> deleteCategory(CategoryModel category) async {
    final result = await Get.dialog<bool>(AlertDialog(
      title: const Text('Confirm Delete'),
      content: Text(
        "Are you sure want to delete category: '${category.categoryName}'?",
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(result: false),
          child: const Text('NO'),
        ),
        FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.bgColor),
            onPressed: () => Get.back(result: true),
            child: const Text('YES'))
      ],
    ));

    if (result == true) {
      try {
        deletingId.value = category.id;
        final result = await service.deleteCategory(category.id);
        if (result == true) {
          categories.removeWhere((item) => item.id == category.id);
          showCategories();
          Get.snackbar(
            'Success',
            'Category deleted successfully',
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 5),
          );
        }
      } catch (ex) {
        Get.snackbar(
          'Errors',
          'Error: ${ex.toString()}',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 5),
        );
      } finally {
        deletingId.value = '';
      }
    }
  }

  void showCategories() {
    isLoading.value = true;
    _subscription?.cancel();

    _subscription = service.getCategories().listen(
      (data) {
        categories.assignAll(data);
        isLoading.value = false;
      },
      onError: (error) {
        isLoading.value = false;
        Get.snackbar(
          'Errors',
          'Error: ${error.toString()}',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 5),
        );
      },
      onDone: () {
        isLoading.value = false;
      },
    );
  }

  List<CategoryModel> get filterCategories {
    final keyword = textSearch.value.trim().toLowerCase();
    if (keyword.isEmpty) {
      return categories;
    }
    return categories.where((category) {
      return category.categoryName.trim().toLowerCase().contains(keyword);
    }).toList();
  }

  void searchCategory(String value) {
    textSearch.value = value;
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}

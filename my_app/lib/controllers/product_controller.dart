import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_app/models/category_model.dart';
import 'package:my_app/models/product_model.dart';
import 'package:my_app/services/category_service.dart';
import 'package:my_app/services/product_service.dart';

class ProductController extends GetxController {
  final ProductService service;
  final CategoryService categoryService;

  final products = <ProductModel>[].obs;
  final categories = <CategoryModel>[].obs;
  final isLoading = false.obs;
  final isSaving = false.obs;
  final deletingId = ''.obs;

  ProductController(this.service, this.categoryService);

  @override
  void onInit() {
    super.onInit();
    loadProducts();
    loadCategories();
  }

  Future<void> loadProducts() async {
    isLoading.value = true;
    try {
      products.assignAll(await service.getProducts());
    } catch (error) {
      _showError(error);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadCategories() async {
    try {
      categories.assignAll(await categoryService.getCategories().first);
    } catch (error) {
      _showError(error);
    }
  }

  Future<bool> saveProduct({
    String? id,
    required String name,
    required String categoryId,
    required String quantity,
    required String unitPriceIn,
    required String unitPriceOut,
    String? description,
    String? barcode,
    String? expireDate,
    XFile? image,
  }) async {
    isSaving.value = true;
    try {
      if (id == null) {
        await service.createProduct(
          name: name,
          categoryId: categoryId,
          quantity: quantity,
          unitPriceIn: unitPriceIn,
          unitPriceOut: unitPriceOut,
          description: description,
          barcode: barcode,
          expireDate: expireDate,
          image: image,
        );
      } else {
        await service.updateProduct(
          id: id,
          name: name,
          categoryId: categoryId,
          quantity: quantity,
          unitPriceIn: unitPriceIn,
          unitPriceOut: unitPriceOut,
          description: description,
          barcode: barcode,
          expireDate: expireDate,
          image: image,
        );
      }

      await loadProducts();
      Get.snackbar(
        'Success',
        id == null
            ? 'Product added successfully.'
            : 'Product updated successfully.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (error) {
      _showError(error);
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> deleteProduct(ProductModel product) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Confirm Delete'),
        content: Text('Delete "${product.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    deletingId.value = product.id;
    try {
      await service.deleteProduct(product.id);
      products.removeWhere((item) => item.id == product.id);
      Get.snackbar(
        'Success',
        'Product deleted successfully.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (error) {
      _showError(error);
    } finally {
      deletingId.value = '';
    }
  }

  void _showError(Object error) {
    Get.snackbar(
      'Error',
      error.toString().replaceFirst('Exception: ', ''),
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 5),
    );
  }
}

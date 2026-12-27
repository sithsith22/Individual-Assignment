import 'package:get/get.dart';
import 'package:my_app/controllers/product_controller.dart';
import 'package:my_app/services/category_service.dart';
import 'package:my_app/services/product_service.dart';

class ProductBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProductService>(() => ProductService());
    Get.lazyPut<CategoryService>(() => CategoryService());
    Get.lazyPut<ProductController>(
      () => ProductController(
        Get.find<ProductService>(),
        Get.find<CategoryService>(),
      ),
    );
  }
}

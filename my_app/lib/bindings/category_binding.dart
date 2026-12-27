import 'package:get/get.dart';
import 'package:my_app/controllers/category_controller.dart';
import 'package:my_app/services/category_service.dart';

class CategoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CategoryService>(() => CategoryService(), fenix: true);
    Get.lazyPut<CategoryController>(() => CategoryController(Get.find<CategoryService>()),
    fenix: true,
    );
  }
}

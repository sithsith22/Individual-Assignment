import 'package:get/get.dart';
import 'package:my_app/controllers/login_controller.dart';
import 'package:my_app/services/auth_service.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthService>(() => AuthService(), fenix: true);
    Get.lazyPut<LoginController>(
      () => LoginController(),
      fenix: true,
    );
  }
}
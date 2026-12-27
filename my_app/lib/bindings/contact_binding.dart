import 'package:get/get.dart';
import 'package:my_app/controllers/contact_controller.dart';
import 'package:my_app/services/contact_service.dart';

class ContactBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ContactService>(() => ContactService(), fenix: true);
    Get.lazyPut<ContactController>(() => ContactController(Get.find<ContactService>()),
    fenix: true,
    );
  }
}
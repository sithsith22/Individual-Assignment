import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:my_app/routes/app_routes.dart';

class AuthService extends GetxService {
  Future<bool> login(String username, String password) async {
    try {
      if (username.isNotEmpty && password.isNotEmpty) {
        final sp = await SharedPreferences.getInstance();
        await sp.setString("FULLNAME", username);
        await sp.setBool("IS_LOGGED_IN", true);
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Login Error', e.toString());
      return false;
    }
  }

  // Method logout
  Future<void> logout() async {
    try {
      await FirebaseAuth.instance.signOut();

      final sp = await SharedPreferences.getInstance();
      await sp.clear();
      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      Get.snackbar('Logout Error', e.toString());
    }
  }

  Future<bool> isLoggedIn() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getBool("IS_LOGGED_IN") ?? false;
  }
}
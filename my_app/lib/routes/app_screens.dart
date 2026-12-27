import 'package:get/get.dart';
import 'package:my_app/bindings/category_binding.dart';
import 'package:my_app/bindings/contact_binding.dart';
import 'package:my_app/bindings/login_binding.dart';
import 'package:my_app/bindings/product_binding.dart';
import 'package:my_app/menu/popular_items.dart';
import 'package:my_app/menu/favorite_items.dart';
import 'package:my_app/routes/app_routes.dart';
import 'package:my_app/screens/cards/categories/add_category.dart';
import 'package:my_app/screens/cards/categories/category_screen.dart';
import 'package:my_app/screens/cards/categories/update_category.dart';
import 'package:my_app/screens/cards/contacts/contact_screen.dart';
import 'package:my_app/screens/cards/group_screen.dart';
import 'package:my_app/screens/cards/help_screen.dart';
import 'package:my_app/screens/cards/product_screen.dart';
import 'package:my_app/screens/cards/setting_screen.dart';
import 'package:my_app/auth/login_screen.dart';
import 'package:my_app/screens/main_screen.dart';

class AppScreens {
  static const home = AppRoutes.login;

  static final routes = <GetPage>[
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
      binding: LoginBinding(),
    ),
    GetPage(name: AppRoutes.home, page: () => const MainScreen()),
    GetPage(
      name: AppRoutes.categories,
      page: () => const CategoryScreen(),
      binding: CategoryBinding(),
    ),
    GetPage(
      name: AppRoutes.categoryAdd,
      page: () => const AddCategory(),
      binding: CategoryBinding(),
    ),
    GetPage(
      name: AppRoutes.categoryEdit,
      page: () => const UpdateCategory(),
      binding: CategoryBinding(),
    ),

    GetPage(
      name: AppRoutes.contact,
      page: () => const ContactScreen(),
      binding: ContactBinding(),
    ),
    GetPage(
      name: AppRoutes.products,
      page: () => const ProductScreen(),
      binding: ProductBinding(),
    ),
    GetPage(name: AppRoutes.groups, page: () => const GroupScreen()),
    GetPage(name: AppRoutes.help, page: () => const HelpScreen()),
    GetPage(name: AppRoutes.settings, page: () => const SettingScreen()),
    GetPage(name: AppRoutes.popularItems, page: () => const PopularItems()),
    GetPage(name: AppRoutes.favoriteItems, page: () => const FavoriteItems()),
    GetPage(
      name: AppRoutes.logout,
      page: () => const LoginScreen(),
      binding: LoginBinding(),
    ),
  ];
}

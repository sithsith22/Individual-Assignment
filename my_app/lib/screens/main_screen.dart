import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_app/config/app_colors.dart';
import 'package:my_app/menu/popular_items.dart';
import 'package:my_app/menu/favorite_items.dart';
import 'package:my_app/menu/navigation_menu.dart';
import 'package:my_app/routes/app_routes.dart';
import 'package:my_app/screens/cards/group_screen.dart';
import 'package:my_app/screens/cards/help_screen.dart';
import 'package:my_app/screens/cards/product_screen.dart';
import 'package:my_app/screens/cards/setting_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  String? fullname;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final sp = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        fullname = sp.getString("FULLNAME");
      });
    }
  }

  String greetingMessage() {
    int hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning!';
    } else if (hour < 18) {
      return 'Good Afternoon!';
    } else {
      return 'Good Evening!';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BBU Store'),
        actions: <Widget>[
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.qr_code),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications),
          ),
          PopupMenuButton<int>(
            itemBuilder: (context) => <PopupMenuEntry<int>>[
              const PopupMenuItem(
                value: 1,
                child: ListTile(
                  leading: Icon(Icons.add_shopping_cart),
                  title: Text('My Orders'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 2,
                child: ListTile(
                  leading: Icon(Icons.notifications),
                  title: Text('Popular Items'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 3,
                child: ListTile(
                  leading: Icon(Icons.favorite, color: AppColors.yellow),
                  title: Text('Favorite Items'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
            onSelected: (value) {
              switch (value) {
                case 1:
                  Get.to(() => const ProductScreen());
                  break;
                case 2:
                  Get.to(() => const PopularItems());
                  break;
                case 3:
                  Get.to(() => const FavoriteItems());
                  break;
              }
            },
          ),
        ],
      ),
      drawer: const NavigationMenu(),
      body: Container(
        color: AppColors.bgmain,
        child: Stack(
          children: [
            Container(
              height: 80,
              decoration: const BoxDecoration(
                color: AppColors.bgColor,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
            ),
            ListView(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              children: [
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                greetingMessage(),
                                style: const TextStyle(
                                  color: AppColors.bgColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                fullname ?? 'Guest',
                                style: const TextStyle(fontSize: 16),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.bgColor,
                                      minimumSize: const Size(90, 32),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(6),
                                      ),
                                    ),
                                    onPressed: () {},
                                    child: const Text(
                                      'MY ORDERS',
                                      style: TextStyle(
                                        color: AppColors.white,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(90, 32),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(6),
                                      ),
                                    ),
                                    onPressed: () {},
                                    child: const Text(
                                      'TOP NEWS',
                                      style: TextStyle(
                                        color: AppColors.bgColor,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const CircleAvatar(
                          radius: 30,
                          backgroundColor: AppColors.bgColor,
                          backgroundImage:
                              AssetImage('assets/images/person.png'),
                        ),
                      ],
                    ),
                  ),
                ),
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    cardBox('Contacts', Icons.person),
                    cardBox('Groups', Icons.people),
                    cardBox('Products', Icons.shopping_cart),
                    cardBox('Categories', Icons.playlist_add_check),
                    cardBox('Help', Icons.help_outline),
                    cardBox('Settings', Icons.settings),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget cardBox(String title, IconData icon) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          switch (title) {
            case 'Contacts':
              Get.toNamed(AppRoutes.contact);
              break;
            case 'Categories':
              Get.toNamed(AppRoutes.categories);
              break;
            case 'Products':
              Get.to(() => const ProductScreen());
              break;
            case 'Groups':
              Get.to(() => const GroupScreen());
              break;
            case 'Help':
              Get.to(() => const HelpScreen());
              break;
            case 'Settings':
              Get.to(() => const SettingScreen());
              break;
          }
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: AppColors.bgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 40,
                color: AppColors.white,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              title.toUpperCase(),
              style: const TextStyle(
                color: AppColors.bgColor,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
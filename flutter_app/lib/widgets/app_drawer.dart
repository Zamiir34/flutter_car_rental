import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/user/my_bookings_screen.dart';
import '../screens/user/home_screen.dart';
import '../screens/admin/admin_dashboard.dart';
import '../screens/admin/manage_cars_screen.dart';
import '../screens/admin/manage_bookings_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;
    final isAdmin = authProvider.isAdmin;

    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 35,
                    backgroundColor: Colors.white,
                    child: Text(
                      (user?.name ?? 'G')[0].toUpperCase(),
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user?.name ?? 'Guest User',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.email ?? 'guest@example.com',
                    style: TextStyle(
                      color: Colors.white.withAlpha(200),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(30),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isAdmin ? 'Administrator' : 'User',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(30),
                  ),
                ),
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  children: [
                    _buildDrawerItem(
                      context: context,
                      icon: Icons.home_outlined,
                      title: 'Home',
                      onTap: () {
                        Get.back();
                        if (isAdmin) {
                          Get.offAll(() => const AdminDashboard());
                        } else {
                          Get.offAll(() => const HomeScreen());
                        }
                      },
                    ),
                    if (!isAdmin)
                      _buildDrawerItem(
                        context: context,
                        icon: Icons.history_outlined,
                        title: 'My Bookings',
                        onTap: () {
                          Get.back();
                          Get.to(() => const MyBookingsScreen());
                        },
                      ),
                    if (isAdmin) ...[
                      _buildDrawerItem(
                        context: context,
                        icon: Icons.directions_car_outlined,
                        title: 'Manage Cars',
                        onTap: () {
                          Get.back();
                          Get.to(() => const ManageCarsScreen());
                        },
                      ),
                      _buildDrawerItem(
                        context: context,
                        icon: Icons.book_online_outlined,
                        title: 'Manage Bookings',
                        onTap: () {
                          Get.back();
                          Get.to(() => const ManageBookingsScreen());
                        },
                      ),
                    ],
                    _buildDrawerItem(
                      context: context,
                      icon: Icons.person_outline,
                      title: 'Profile',
                      onTap: () {
                        Get.back();
                        Get.snackbar(
                          'Profile',
                          'Profile Settings Coming Soon',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.white,
                          colorText: Theme.of(context).primaryColor,
                        );
                      },
                    ),
                    const Divider(height: 40),
                    _buildDrawerItem(
                      context: context,
                      icon: Icons.logout,
                      title: 'Logout',
                      textColor: Colors.red,
                      onTap: () {
                        Get.back();
                        authProvider.logout();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? textColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: textColor ?? Colors.grey[700]),
      title: Text(
        title,
        style: TextStyle(
          color: textColor ?? Colors.grey[800],
          fontWeight: FontWeight.w500,
          fontSize: 16,
        ),
      ),
      onTap: onTap,
    );
  }
}

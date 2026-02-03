import 'package:flutter/material.dart';
import 'package:flutter_zoom_drawer/flutter_zoom_drawer.dart';
import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/api_service.dart';
import 'manage_cars_screen.dart';
import 'manage_bookings_screen.dart';
import 'user_management_screen.dart';
import 'reports_screen.dart';
import '../../widgets/app_drawer.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final ApiService _apiService = ApiService();
  final ZoomDrawerController _drawerController = ZoomDrawerController();
  Map<String, dynamic>? _stats;
  bool _isLoading = true;
  int _currentIndex = 0;

  final List<IconData> _iconList = [
    Icons.dashboard_outlined,
    Icons.directions_car_outlined,
    Icons.people_outline,
    Icons.settings_outlined,
  ];

  final List<String> _titleList = [
    'Dashboard',
    'Cars',
    'Users',
    'Settings',
  ];

  @override
  void initState() {
    super.initState();
    _fetchStats();
  }

  Future<void> _fetchStats() async {
    try {
      final response = await _apiService.getStats();
      if (response.statusCode == 200 && mounted) {
        setState(() {
          _stats = response.data['data'];
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ZoomDrawer(
      controller: _drawerController,
      menuScreen: const AppDrawer(),
      mainScreen: _buildMainScreen(),
      borderRadius: 24.0,
      showShadow: true,
      angle: -12.0,
      menuBackgroundColor: Theme.of(context).primaryColor,
      slideWidth: MediaQuery.of(context).size.width * 0.75,
    );
  }

  Widget _buildMainScreen() {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titleList[_currentIndex]),
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _drawerController.toggle?.call(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              Get.snackbar(
                'Notifications',
                'No new notifications',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(() => const ReportsScreen()),
        child: const Icon(Icons.analytics),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: AnimatedBottomNavigationBar(
        icons: _iconList,
        activeIndex: _currentIndex,
        gapLocation: GapLocation.center,
        notchSmoothness: NotchSmoothness.verySmoothEdge,
        leftCornerRadius: 32,
        rightCornerRadius: 32,
        onTap: (index) => setState(() => _currentIndex = index),
        activeColor: Theme.of(context).primaryColor,
        inactiveColor: Colors.grey,
        backgroundColor: Colors.white,
        elevation: 8,
        shadow: BoxShadow(
          offset: const Offset(0, -2),
          blurRadius: 12,
          color: Colors.black.withAlpha(15),
        ),
      ),
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return _buildDashboardView();
      case 1:
        return const ManageCarsScreen();
      case 2:
        return const UserManagementScreen();
      case 3:
        return _buildSettingsView();
      default:
        return _buildDashboardView();
    }
  }

  Widget _buildDashboardView() {
    return RefreshIndicator(
      onRefresh: _fetchStats,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Revenue Analytics',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildChartPreview(),
            const SizedBox(height: 32),
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _ConfigCard(
                  title: 'Manage\nCars',
                  icon: Icons.directions_car_outlined,
                  color: Colors.blue,
                  onTap: () => setState(() => _currentIndex = 1),
                ),
                _ConfigCard(
                  title: 'Manage\nBookings',
                  icon: Icons.book_online_outlined,
                  color: Colors.green,
                  onTap: () => Get.to(() => const ManageBookingsScreen()),
                ),
                _ConfigCard(
                  title: 'User\nManagement',
                  icon: Icons.people_outline,
                  color: Colors.orange,
                  onTap: () => setState(() => _currentIndex = 2),
                ),
                _ConfigCard(
                  title: 'Full\nReports',
                  icon: Icons.bar_chart_outlined,
                  color: Colors.purple,
                  onTap: () => Get.to(() => const ReportsScreen()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartPreview() {
    final List<dynamic> monthlyData = _stats?['monthlyRevenue'] ?? [];
    
    return Container(
      height: 200,
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : monthlyData.isEmpty
          ? const Center(child: Text('Data will appear here'))
          : LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: monthlyData.map((d) {
                      return FlSpot(
                        (d['_id']['month'] as int).toDouble(),
                        (d['total'] as num).toDouble(),
                      );
                    }).toList(),
                    isCurved: true,
                    color: Theme.of(context).primaryColor,
                    barWidth: 4,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: Theme.of(context).primaryColor.withAlpha(30),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSettingsView() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 20),
        _buildSettingCard(
          icon: Icons.color_lens_outlined,
          title: 'Appearance',
          subtitle: 'Customize theme and colors',
          onTap: () {
            Get.snackbar('Settings', 'Theme customization coming soon',
                snackPosition: SnackPosition.BOTTOM);
          },
        ),
        _buildSettingCard(
          icon: Icons.notifications_outlined,
          title: 'Notifications',
          subtitle: 'Manage notification preferences',
          onTap: () {
            Get.snackbar('Settings', 'Notification settings coming soon',
                snackPosition: SnackPosition.BOTTOM);
          },
        ),
        _buildSettingCard(
          icon: Icons.security_outlined,
          title: 'Security',
          subtitle: 'Password and authentication',
          onTap: () {
            Get.snackbar('Settings', 'Security settings coming soon',
                snackPosition: SnackPosition.BOTTOM);
          },
        ),
        _buildSettingCard(
          icon: Icons.backup_outlined,
          title: 'Backup & Restore',
          subtitle: 'Manage data backups',
          onTap: () {
            Get.snackbar('Settings', 'Backup feature coming soon',
                snackPosition: SnackPosition.BOTTOM);
          },
        ),
        _buildSettingCard(
          icon: Icons.info_outline,
          title: 'About',
          subtitle: 'App version and information',
          onTap: () {
            Get.defaultDialog(
              title: 'About',
              middleText: 'Car Rental Management System\nVersion 1.0.0\n\nDeveloped with Flutter',
              textConfirm: 'OK',
              confirmTextColor: Colors.white,
              onConfirm: () => Get.back(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSettingCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withAlpha(20),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Theme.of(context).primaryColor),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class _ConfigCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ConfigCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withAlpha(20),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 32, color: color),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

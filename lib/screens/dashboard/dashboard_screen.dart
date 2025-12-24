import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:point_of_sale/screens/products/add_products_screen.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/sales_provider.dart';
import '../inventory/inventory_screen.dart';
import '../pos/pos_screen.dart';
import '../products/product_list_screen.dart';
import '../reports/reports_screen.dart';
import '../sales/sales_list_screen.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardHome(),
    const PosScreen(),
    const ProductListScreen(),
    const InventoryScreen(),
    const AddProductScreen(),
    const SalesListScreen(),
    const ReportsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.point_of_sale),
            label: 'POS',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory),
            label: 'Products',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.warehouse), label: 'Stock'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt), label: 'Sales'),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: 'Reports',
          ),
        ],
      ),
    );
  }
}

class DashboardHome extends StatelessWidget {
  const DashboardHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          Consumer<AuthProvider>(
            builder: (context, authProvider, child) {
              return PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'logout') {
                    authProvider.logout();
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'logout',
                    child: const Row(
                      children: [
                        Icon(Icons.logout),
                        SizedBox(width: 8),
                        Text('Logout'),
                      ],
                    ),
                  ),
                ],
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: CircleAvatar(
                    child: Text(
                      authProvider.user?.name.substring(0, 1).toUpperCase() ??
                          'U',
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer2<AuthProvider, SaleProvider>(
        builder: (context, authProvider, saleProvider, child) {
          return RefreshIndicator(
            onRefresh: () async {
              await saleProvider.loadTodaySales();
            },
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome Section
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20.w),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Theme.of(context).primaryColor,
                          Theme.of(context).primaryColor.withOpacity(0.8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome, ${authProvider.user?.name ?? 'User'}!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          authProvider.store?.name ?? 'Store',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 16.sp,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'Role: ${authProvider.user?.roles.join(', ') ?? 'User'}',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 14.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 24.h),

                  // Today's Sales Summary
                  Text(
                    'Today\'s Sales',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Consumer<SaleProvider>(
                    builder: (context, saleProvider, child) {
                      if (saleProvider.isLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final summary = saleProvider.todaySummary;

                      final formatter = NumberFormat('#,##0', 'en_US');
                      final formattedSales = formatter.format(
                        summary['total_sales'] ?? 0,
                      );
                      return Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              'Total Sales',
                              '${authProvider.store?.currency ?? 'UGX'}$formattedSales',
                              Icons.attach_money,
                              Colors.green,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: _buildStatCard(
                              'Transactions',
                              '${summary['total_transactions'] ?? 0}',
                              Icons.receipt,
                              Colors.blue,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  SizedBox(height: 24.h),

                  // Quick Actions
                  Text(
                    'Quick Actions',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12.w,
                    mainAxisSpacing: 12.h,
                    childAspectRatio: 1.2,
                    children: [
                      _buildActionCard(
                        'New Sale',
                        Icons.add_shopping_cart,
                        Colors.green,
                        () => _navigateToPos(context),
                      ),
                      _buildActionCard(
                        'Add Product',
                        Icons.add_box,
                        Colors.blue,
                        () => _navigateToProduct(context),
                      ),
                      _buildActionCard(
                        'Stock Check',
                        Icons.inventory_2,
                        Colors.orange,
                        () => _navigateToInventory(context),
                      ),
                      _buildActionCard(
                        'View Reports',
                        Icons.analytics,
                        Colors.purple,
                        () => _navigateToReports(context),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 24.w),
              const Spacer(),
              Text(
                value,
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            title,
            style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32.w),
            SizedBox(height: 8.h),
            Text(
              title,
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToPos(BuildContext context) {
    // Switch to POS tab
    if (context.findAncestorStateOfType<_DashboardScreenState>() != null) {
      context.findAncestorStateOfType<_DashboardScreenState>()!.setState(() {
        context
                .findAncestorStateOfType<_DashboardScreenState>()!
                ._currentIndex =
            1;
      });
    }
  }

  void _navigateToProducts(BuildContext context) {
    if (context.findAncestorStateOfType<_DashboardScreenState>() != null) {
      context.findAncestorStateOfType<_DashboardScreenState>()!.setState(() {
        context
                .findAncestorStateOfType<_DashboardScreenState>()!
                ._currentIndex =
            2;
      });
    }
  }

  void _navigateToInventory(BuildContext context) {
    if (context.findAncestorStateOfType<_DashboardScreenState>() != null) {
      context.findAncestorStateOfType<_DashboardScreenState>()!.setState(() {
        context
                .findAncestorStateOfType<_DashboardScreenState>()!
                ._currentIndex =
            3;
      });
    }
  }

  void _navigateToProduct(BuildContext context) {
    if (context.findAncestorStateOfType<_DashboardScreenState>() != null) {
      context.findAncestorStateOfType<_DashboardScreenState>()!.setState(() {
        context
                .findAncestorStateOfType<_DashboardScreenState>()!
                ._currentIndex =
            4;
      });
    }
  }

  void _navigateToReports(BuildContext context) {
    if (context.findAncestorStateOfType<_DashboardScreenState>() != null) {
      context.findAncestorStateOfType<_DashboardScreenState>()!.setState(() {
        context
                .findAncestorStateOfType<_DashboardScreenState>()!
                ._currentIndex =
            5;
      });
    }
  }
}

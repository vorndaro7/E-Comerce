import 'package:flutter/material.dart';
import '../../services/catalog_service.dart';
import '../../services/order_service.dart';
import 'category_management_screen.dart';
import 'product_management_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  final String adminEmail;

  const AdminDashboardScreen({
    super.key,
    required this.adminEmail,
  });

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final CatalogService _catalogService = CatalogService.instance;
  final OrderService _orderService = OrderService.instance;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _catalogService.addListener(_onCatalogChanged);
    _orderService.addListener(_onCatalogChanged);
  }

  @override
  void dispose() {
    _catalogService.removeListener(_onCatalogChanged);
    _orderService.removeListener(_onCatalogChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _onCatalogChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.indigo.shade900,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Admin Control Panel',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Text(
              'Logged in as: ${widget.adminEmail}',
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.amber,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.shield, color: Colors.black, size: 14),
                SizedBox(width: 4),
                Text(
                  'ADMIN',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: Colors.amber,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: const [
            Tab(icon: Icon(Icons.dashboard_outlined), text: 'Overview'),
            Tab(icon: Icon(Icons.category_outlined), text: 'Categories'),
            Tab(icon: Icon(Icons.inventory_2_outlined), text: 'Products'),
            Tab(icon: Icon(Icons.shopping_bag_outlined), text: 'Orders'),
            Tab(icon: Icon(Icons.people_alt_outlined), text: 'Users'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(theme),
          const CategoryManagementScreen(),
          const ProductManagementScreen(),
          _buildOrdersTab(),
          _buildUsersTab(),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(ThemeData theme) {
    final totalProducts = _catalogService.products.length;
    final totalCategories = _catalogService.categories.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'System Metrics',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _buildStatCard(
                title: 'Total Products',
                count: '$totalProducts',
                icon: Icons.inventory_2,
                color: Colors.blue,
                onTap: () => _tabController.animateTo(2),
              ),
              _buildStatCard(
                title: 'Categories',
                count: '$totalCategories',
                icon: Icons.category,
                color: Colors.purple,
                onTap: () => _tabController.animateTo(1),
              ),
              _buildStatCard(
                title: 'Total Orders',
                count: '${_orderService.orders.length}',
                icon: Icons.local_shipping,
                color: Colors.orange,
                onTap: () => _tabController.animateTo(3),
              ),
              _buildStatCard(
                title: 'Active Users',
                count: '4',
                icon: Icons.people,
                color: Colors.green,
                onTap: () => _tabController.animateTo(4),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Quick Management Actions
          const Text(
            'Quick Catalog Management',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.purpleAccent,
                    child: Icon(Icons.add_box, color: Colors.white),
                  ),
                  title: const Text('Manage Categories'),
                  subtitle: const Text('Create, update or remove categories'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => _tabController.animateTo(1),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.blueAccent,
                    child: Icon(Icons.post_add, color: Colors.white),
                  ),
                  title: const Text('Manage Products'),
                  subtitle: const Text('Add products, set price & inventory'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => _tabController.animateTo(2),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Recent Activity Log
          const Text(
            'Recent System Activity',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                _buildActivityTile(
                  icon: Icons.check_circle,
                  color: Colors.green,
                  title: 'New product added: Wireless Headphones',
                  time: '10 minutes ago',
                ),
                const Divider(height: 1),
                _buildActivityTile(
                  icon: Icons.category,
                  color: Colors.purple,
                  title: 'Category "Electronics" updated',
                  time: '1 hour ago',
                ),
                const Divider(height: 1),
                _buildActivityTile(
                  icon: Icons.shopping_bag,
                  color: Colors.orange,
                  title: 'Order #1042 placed by customer',
                  time: '3 hours ago',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String count,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                Icon(Icons.arrow_forward, color: Colors.grey.shade400, size: 16),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  count,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityTile({
    required IconData icon,
    required Color color,
    required String title,
    required String time,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: const TextStyle(fontSize: 14)),
      subtitle: Text(time, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
    );
  }

  Widget _buildOrdersTab() {
    final orders = _orderService.orders.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (orders.isEmpty) return const Center(child: Text('No orders yet.'));
    return ListView.builder(padding: const EdgeInsets.all(16), itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return Card(margin: const EdgeInsets.only(bottom: 12), child: ListTile(
          title: Text(order.id, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('${order.items.length} items · ${order.paymentMethod}\nTotal: \$${order.total.toStringAsFixed(2)}'),
          isThreeLine: true,
          trailing: DropdownButton<String>(value: order.status,
            items: const ['Processing', 'Shipped', 'Delivered'].map((status) => DropdownMenuItem(value: status, child: Text(status))).toList(),
            onChanged: (status) { if (status != null) _orderService.updateStatus(order.id, status); }),
        ));
      });
  }

  Widget _buildOrderCard(
      String id, String customer, String price, String status, Color statusColor) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        title: Text('$id - $customer', style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('Total: $price'),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: statusColor),
          ),
          child: Text(
            status,
            style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
      ),
    );
  }

  Widget _buildUsersTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildUserTile('admin@example.com', 'System Administrator', 'ADMIN', Colors.amber),
        _buildUserTile('vorn.daro@example.com', 'VORN Daro', 'ADMIN', Colors.amber),
        _buildUserTile('khoun.nat@example.com', 'Khoun Natelanutarak', 'CUSTOMER', Colors.blue),
        _buildUserTile('customer@example.com', 'Standard Customer', 'CUSTOMER', Colors.blue),
      ],
    );
  }

  Widget _buildUserTile(String email, String name, String role, Color roleColor) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: roleColor.withValues(alpha: 0.2),
          child: Text(name[0], style: TextStyle(color: roleColor, fontWeight: FontWeight.bold)),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(email),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: roleColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            role,
            style: TextStyle(color: roleColor, fontWeight: FontWeight.bold, fontSize: 11),
          ),
        ),
      ),
    );
  }
}

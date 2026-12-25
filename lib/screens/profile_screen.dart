import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/cart_service.dart';
import '../services/catalog_service.dart';
import 'admin/admin_dashboard_screen.dart';
import 'login_screen.dart';
import 'payment_screen.dart';
import '../services/checkout_preferences.dart';

class ProfileScreen extends StatelessWidget {
  final String userEmail;

  const ProfileScreen({
    super.key,
    required this.userEmail,
  });

  bool get _isAdmin =>
      userEmail.toLowerCase().contains('admin') ||
      userEmail.toLowerCase().contains('vorn') ||
      userEmail.toLowerCase().contains('khoun');

  void _editAddress(BuildContext context) {
    final controller = TextEditingController(
        text: CheckoutPreferences.instance.deliveryAddress);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Shipping Address'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Delivery address'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final address = controller.text.trim();
              if (address.length < 8) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(
                    content: Text('Enter an address with at least 8 characters.'),
                  ),
                );
                return;
              }
              CheckoutPreferences.instance.setDeliveryAddress(address);
              Navigator.pop(dialogContext);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ).whenComplete(controller.dispose);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 45,
                  backgroundColor: Colors.indigoAccent,
                  backgroundImage: AssetImage('assets/images/profile.jpg'),
                ),
                const SizedBox(height: 12),
                Text(
                  userEmail,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _isAdmin
                        ? Colors.amber.shade100
                        : Colors.indigo.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _isAdmin ? 'System Administrator' : 'Customer Account',
                    style: TextStyle(
                      color: _isAdmin
                          ? Colors.amber.shade900
                          : Colors.indigo.shade800,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Account Options Section
          const Text(
            'Account Settings',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          AnimatedBuilder(
            animation: CheckoutPreferences.instance,
            builder: (context, _) => Column(children: [
              ListTile(
                leading: const Icon(Icons.location_on_outlined),
                title: const Text('Shipping Address'),
                subtitle: Text(CheckoutPreferences.instance.deliveryAddress),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _editAddress(context),
              ),
              ListTile(
                leading: const Icon(Icons.payment_outlined),
                title: const Text('Payment Methods'),
                subtitle: Text('Selected: ${CheckoutPreferences.instance.paymentMethod}'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (context) => const PaymentScreen())),
              ),
            ]),
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Settings'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              ScaffoldMessenger.of(context).clearSnackBars();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Settings feature coming soon.'),
                  duration: Duration(milliseconds: 1200),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),

          if (_isAdmin) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),

            // Administration Section
            const Text(
              'Administration',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.admin_panel_settings, color: Colors.indigo),
              title: const Text(
                'Admin Panel (Dashboard, Orders, Users)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text('Manage categories, products, orders & users'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AdminDashboardScreen(adminEmail: userEmail),
                  ),
                );
              },
            ),
          ],

          const SizedBox(height: 16),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Sign Out', style: TextStyle(color: Colors.red)),
            onTap: () {
              CartService.instance.clearInMemory();
              CatalogService.instance.clearInMemoryFavorites();
              SharedPreferences.getInstance().then((prefs) async {
                await prefs.remove('active_session');
                if (context.mounted) {
                  Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (context) => const LoginScreen()));
                }
              });
            },
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../services/checkout_preferences.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final CheckoutPreferences _preferences = CheckoutPreferences.instance;
  String get _selectedPaymentMethod => _preferences.paymentMethod;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Methods'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Preferred Payment Method',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildPaymentOptionCard(
              title: 'Pay in Cash (Cash on Delivery)',
              subtitle: 'Pay physical cash when your package arrives.',
              icon: Icons.payments_outlined,
              iconColor: Colors.green,
              value: 'Cash on Delivery',
              theme: theme,
            ),
            const SizedBox(height: 12),
            _buildPaymentOptionCard(
              title: 'Credit / Debit Card',
              subtitle: 'Visa, Mastercard, or UnionPay',
              icon: Icons.credit_card,
              iconColor: Colors.blue,
              value: 'Credit Card',
              theme: theme,
            ),
            const SizedBox(height: 12),
            _buildPaymentOptionCard(
              title: 'Mobile Banking / QR Code',
              subtitle: 'Scan QR with local banking app',
              icon: Icons.qr_code_scanner,
              iconColor: Colors.orange,
              value: 'QR Code',
              theme: theme,
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: const Row(
                children: [
                  Icon(Icons.verified_user_outlined, color: Colors.green),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Cash on delivery is fully supported without extra processing fees.',
                      style: TextStyle(fontSize: 13, color: Colors.black87),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOptionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required String value,
    required ThemeData theme,
  }) {
    final isSelected = _selectedPaymentMethod == value;

    return InkWell(
      onTap: () {
        setState(() => _preferences.setPaymentMethod(value));
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Selected: $title'),
            duration: const Duration(milliseconds: 1200),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? theme.primaryColor : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: theme.primaryColor.withValues(alpha: 0.1),
                blurRadius: 8,
              ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 30),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected ? theme.primaryColor : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}

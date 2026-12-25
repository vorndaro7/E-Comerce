import 'package:flutter/foundation.dart';

class CheckoutPreferences extends ChangeNotifier {
  CheckoutPreferences._();
  static final CheckoutPreferences instance = CheckoutPreferences._();

  String _paymentMethod = 'Cash on Delivery';
  String _deliveryAddress = '123 Main Street, Phnom Penh, Cambodia';

  String get paymentMethod => _paymentMethod;
  String get deliveryAddress => _deliveryAddress;

  void setPaymentMethod(String value) {
    if (_paymentMethod == value) return;
    _paymentMethod = value;
    notifyListeners();
  }

  void setDeliveryAddress(String value) {
    if (_deliveryAddress == value) return;
    _deliveryAddress = value;
    notifyListeners();
  }
}

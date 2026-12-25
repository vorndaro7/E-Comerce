import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week12/models/product.dart';
import 'package:week12/screens/cart_screen.dart';
import 'package:week12/services/cart_service.dart';
import 'package:week12/services/catalog_service.dart';

void main() {
  final catalog = CatalogService.instance;
  final cart = CartService.instance;

  Future<void> seedCart(WidgetTester tester, {bool longName = false}) async {
    cart.clearInMemory();
    final products = catalog.products.take(3).toList();
    if (longName) {
      catalog.updateProduct(products.first.copyWith(
        name: 'A very long product name that exceeds sixty characters for layout testing',
      ));
    }
    for (final product in products) {
      cart.addProduct(product.id, product.id == products.first.id && longName ? 99 : 1);
    }
    await tester.pumpWidget(const MaterialApp(home: CartScreen()));
    await tester.pumpAndSettle();
  }

  for (final size in const [Size(320, 640), Size(360, 800), Size(412, 915)]) {
    testWidgets('cart rows fit ${size.width}x${size.height}', (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await seedCart(tester);
      expect(tester.takeException(), isNull);
      expect(find.byTooltip('Increase quantity'), findsNWidgets(3));
      expect(find.byTooltip('Decrease quantity'), findsNWidgets(3));
      expect(find.byTooltip('Delete item'), findsNWidgets(3));
      await tester.ensureVisible(find.byTooltip('Increase quantity').first);
      await tester.tap(find.byTooltip('Increase quantity').first);
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Decrease quantity').first);
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Delete item').first);
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('long name and quantity 99 do not overflow', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    await seedCart(tester, longName: true);
    expect(tester.takeException(), isNull);
  });
}

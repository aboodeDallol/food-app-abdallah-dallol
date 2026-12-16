import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_delivery/main.dart';

Finder label(String text) =>
    find.byWidgetPredicate((w) => w is IconButton && w.tooltip == text);
Finder quantity(String id) => find.byKey(ValueKey('quantity-$id'));
String? value(WidgetTester tester, Finder target) =>
    tester.widget<Text>(target).data;
String? total(WidgetTester tester) =>
    value(tester, find.byKey(const ValueKey('Total')));

Future<void> tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> tapAddOn(WidgetTester tester, String name) async {
  final target = find.text(name);
  await tester.scrollUntilVisible(
    target,
    120,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> boot(WidgetTester tester, Size size, {double scale = 1}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(const FoodDeliveryApp());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'details, quantities, deduplication, cart total, badge and delete',
    (tester) async {
      await boot(tester, const Size(390, 844));
      expect(label('Cart (0)'), findsOneWidget);
      await tap(tester, find.text('Truffle Burger'));
      expect(find.text('Truffle Smash Burger'), findsOneWidget);
      // Extra Cheddar is selected by default, like the Figma design.
      expect(find.text(r'Add to Cart • $16.00'), findsOneWidget);
      expect(
        tester
            .widget<IconButton>(label('Decrease quantity (detail)'))
            .onPressed,
        isNull,
      );
      await tap(tester, label('Increase quantity (detail)'));
      expect(value(tester, quantity('detail')), '2');
      await tap(tester, find.text(r'Add to Cart • $32.00'));
      expect(label('Cart (2)'), findsOneWidget);
      await tap(tester, find.text('Truffle Burger'));
      await tap(tester, find.text(r'Add to Cart • $16.00'));
      expect(label('Cart (3)'), findsOneWidget);
      await tap(tester, label('Cart (3)'));
      expect(find.byKey(const ValueKey('cart-burger')), findsOneWidget);
      expect(value(tester, quantity('burger')), '3');
      expect(find.text('Extra Cheddar'), findsOneWidget);
      expect(total(tester), r'$50.50');
      await tap(tester, label('Increase quantity (burger)'));
      expect(total(tester), r'$66.50');
      await tap(tester, label('Decrease quantity (burger)'));
      await tap(tester, label('Decrease quantity (burger)'));
      await tap(tester, label('Decrease quantity (burger)'));
      expect(
        tester
            .widget<IconButton>(label('Decrease quantity (burger)'))
            .onPressed,
        isNull,
      );
      expect(total(tester), r'$18.50');
      await tap(tester, label('Back'));
      expect(label('Cart (1)'), findsOneWidget);
      await tap(tester, label('Cart (1)'));
      await tap(tester, label('Remove Truffle Smash Burger'));
      expect(find.text('Your cart is empty'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Place Order'),
            )
            .onPressed,
        isNull,
      );
      await tap(tester, label('Back'));
      expect(label('Cart (0)'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('bonus category filtering, search, and add-ons per unit', (
    tester,
  ) async {
    await boot(tester, const Size(390, 844));
    await tap(tester, find.widgetWithText(ChoiceChip, 'Pizza'));
    expect(find.text('Truffle Burger'), findsNothing);
    expect(find.text('Margherita Pizza'), findsOneWidget);
    await tap(tester, find.widgetWithText(ChoiceChip, 'All'));
    await tester.enterText(find.byType(TextField), 'Pesto');
    await tester.pumpAndSettle();
    expect(find.text('Pesto Pasta'), findsOneWidget);
    expect(find.text('Truffle Burger'), findsNothing);
    await tap(tester, label('Clear search'));
    await tap(tester, find.text('Truffle Burger'));
    // Remove the default Extra Cheddar: price drops to the base price.
    await tapAddOn(tester, 'Extra Cheddar');
    expect(find.text(r'Add to Cart • $14.50'), findsOneWidget);
    await tap(tester, label('Increase quantity (detail)'));
    expect(find.text(r'Add to Cart • $29.00'), findsOneWidget);
    // Add Extra Cheddar back: price is per unit.
    await tapAddOn(tester, 'Extra Cheddar');
    expect(find.text(r'Add to Cart • $32.00'), findsOneWidget);
    await tap(tester, find.text(r'Add to Cart • $32.00'));
    await tap(tester, label('Cart (2)'));
    expect(find.text('Extra Cheddar'), findsOneWidget);
    expect(value(tester, quantity('burger')), '2');
    expect(total(tester), r'$34.50');
    await tap(tester, label('Back'));
    await tap(tester, find.text('Truffle Burger'));
    // Let the "added to cart" snack bar clear before tapping near the bottom.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tapAddOn(tester, 'Extra Cheddar');
    expect(find.text(r'Add to Cart • $14.50'), findsOneWidget);
    await tap(tester, find.text(r'Add to Cart • $14.50'));
    await tap(tester, label('Cart (3)'));
    expect(find.byKey(const ValueKey('cart-burger')), findsOneWidget);
    expect(find.text('Extra Cheddar'), findsNothing);
    expect(total(tester), r'$46.00');
    expect(tester.takeException(), isNull);
  });

  testWidgets('320px phone and enlarged text do not overflow on any screen', (
    tester,
  ) async {
    await boot(tester, const Size(320, 640), scale: 1.5);
    expect(tester.takeException(), isNull);
    await tap(tester, find.widgetWithText(ChoiceChip, 'Burgers'));
    final outer = tester.state<ScrollableState>(find.byType(Scrollable).first);
    outer.position.jumpTo(outer.position.maxScrollExtent);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Truffle Burger'));
    await tester.drag(find.byType(ListView), const Offset(0, -430));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tap(tester, find.text(r'Add to Cart • $16.00'));
    await tap(tester, label('Cart (1)'));
    expect(total(tester), r'$18.50');
    expect(tester.takeException(), isNull);
  });
}

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_delivery/main.dart';

void main() {
  testWidgets('capture three live Flutter screens', (tester) async {
    final tool = Platform.environment['FLUTTER_ROOT'];
    if (tool == null) throw StateError('Run this with flutter test.');
    final fonts = '$tool/bin/cache/artifacts/material_fonts';
    await tester.runAsync(() async {
      Future<ByteData> load(String name) async =>
          ByteData.sublistView(await File('$fonts/$name').readAsBytes());
      final text = FontLoader('Roboto')
        ..addFont(load('Roboto-Regular.ttf'))
        ..addFont(load('Roboto-Medium.ttf'))
        ..addFont(load('Roboto-Bold.ttf'))
        ..addFont(load('Roboto-Black.ttf'));
      final icons = FontLoader('MaterialIcons')
        ..addFont(load('MaterialIcons-Regular.otf'));
      await text.load();
      await icons.load();
    });
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final frame = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(key: frame, child: const FoodDeliveryApp()),
    );
    final context = tester.element(find.byType(HomePage));
    final output = Directory('docs/screenshots')..createSync(recursive: true);

    await tester.runAsync(() async {
      for (final id in ['burger', 'pizza', 'pasta', 'bowl', 'fries']) {
        await precacheImage(AssetImage('assets/food/$id.png'), context);
      }
    });
    await tester.pumpAndSettle();

    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    Future<void> capture(String name) async {
      final boundary =
          frame.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2);
        final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        File(
          '${output.path}/$name.png',
        ).writeAsBytesSync(bytes.buffer.asUint8List());
        image.dispose();
      });
    }

    await capture('home');
    await tap(find.text('Truffle Burger'));
    expect(find.text(r'Add to Cart • $16.00'), findsOneWidget);
    await capture('item-details');
    await tap(find.text(r'Add to Cart • $16.00'));
    await tap(find.byTooltip('Quick add Margherita Pizza'));
    final homeScroll = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    homeScroll.position.jumpTo(homeScroll.position.maxScrollExtent);
    await tester.pumpAndSettle();
    await tap(find.byTooltip('Quick add Garlic Fries'));
    await tap(find.byTooltip('Cart (3)'));
    expect(find.text(r'$41.50'), findsOneWidget);
    await capture('cart');
    expect(tester.takeException(), isNull);
  });
}

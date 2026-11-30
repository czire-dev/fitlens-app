import 'dart:async';
import 'dart:io';

import 'package:fitlens/features/cart/cart_controller.dart';
import 'package:fitlens/features/cart/cart_database.dart';
import 'package:fitlens/features/cart/cart_repository.dart';
import 'package:fitlens/features/catalog/catalog_provider.dart';
import 'package:fitlens/features/catalog/product.dart';
import 'package:fitlens/features/checkout/checkout_models.dart';
import 'package:fitlens/features/checkout/order_repository.dart';
import 'package:fitlens/features/orders/order_providers.dart';
import 'package:fitlens/features/orders/orders_page.dart';
import 'package:fitlens/main.dart';
import 'package:fitlens/shared/widgets/order_amount_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _older = 'FL-A-OLDER-ORDER-REFERENCE-THAT-WRAPS-001';
const _newer = 'FL-Z-NEWER';
const _medium = (productId: 'test-tee', size: 'M');
const _delivery = (
  name: 'Mika Example',
  mobile: '09000000000',
  address:
      'Unit 12-A, Fictional Sample Building, 84 Test Street, Brgy. Demo Heights, near the model corner store',
  city: 'Sample City',
  postalCode: '1100',
);
const _longShirtName =
    'SEVN Extended Collection Black Graphic Streetwear Shirt';

Product _shirt(String name, int price) => Product(
  id: _medium.productId,
  name: name,
  description: 'Test fixture',
  imageAsset: 'assets/products/black-graphic-front.png',
  variants: [ProductVariant(size: _medium.size, priceCentavos: price)],
);

void main() {
  testWidgets(
    'Reopened history is newest first and the older receipt keeps its saved prices',
    (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final olderAt = DateTime.utc(2026, 10, 31, 9);
      final newerAt = olderAt.add(const Duration(microseconds: 1));
      final container = (await tester.runAsync(() async {
        sqfliteFfiInit();
        final dir = await Directory.systemTemp.createTemp('fitlens-history-');
        addTearDown(() => dir.delete(recursive: true));
        final file = path.join(dir.path, 'cart.sqlite');
        CartRepository openCart() => CartRepository(
          () => databaseFactoryFfi.openDatabase(
            file,
            options: cartDatabaseOptions,
          ),
        );
        final cart = openCart();
        addTearDown(cart.close);
        final orders = OrderRepository(cart.database);
        final checkout = ProviderContainer(
          overrides: [
            cartRepositoryProvider.overrideWithValue(cart),
            catalogProvider.overrideWith(
              (ref) async => [_shirt(_longShirtName, 89900)],
            ),
          ],
        );
        addTearDown(checkout.dispose);

        Future<void> save(String reference, int quantity, DateTime time) async {
          for (var count = 0; count < quantity; count++) {
            await cart.add(_medium);
          }
          final state = await checkout.refresh(cartProvider.future);
          await orders.save(
            CheckoutReview(reference, state, _delivery),
            reviewIsCurrent: () => true,
          );
          final database = await cart.database();
          await database.update(
            'orders',
            {'created_at': time.toIso8601String()},
            where: 'reference = ?',
            whereArgs: [reference],
          );
        }

        await save(_older, 2, olderAt);
        await save(_newer, 1, newerAt);
        expect((await orders.listOrders()).map((order) => order.reference), [
          _newer,
          _older,
        ]);
        final db = await cart.database();
        Future<void> setNewerTime(DateTime time) => db.update(
          'orders',
          {'created_at': time.toIso8601String()},
          where: 'reference = ?',
          whereArgs: [_newer],
        );
        await setNewerTime(olderAt);
        expect((await orders.listOrders()).map((order) => order.reference), [
          _older,
          _newer,
        ]);
        await setNewerTime(newerAt);
        await cart.close();

        final reopened = openCart();
        addTearDown(reopened.close);
        final app = ProviderContainer(
          overrides: [
            cartRepositoryProvider.overrideWithValue(reopened),
            catalogProvider.overrideWith(
              (ref) async => [_shirt('Renamed Shirt', 94900)],
            ),
          ],
        );
        addTearDown(app.dispose);
        // Keep the real asynchronous reads outside the widget test's fake clock.
        app.listen(orderDetailsProvider(_older), (_, _) {});
        await app.read(orderHistoryProvider.future);
        await app.read(orderDetailsProvider(_older).future);
        await app.read(cartProvider.future);
        return app;
      }))!;

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const MainApp()),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Renamed Shirt'));
      expect(find.text('Renamed Shirt').hitTestable(), findsOneWidget);
      await tester.ensureVisible(find.text('₱949.00'));
      expect(find.text('₱949.00').hitTestable(), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Orders'),
        ),
      );
      await tester.pumpAndSettle();

      final older = find.text(_older).hitTestable();
      final newer = find.text(_newer).hitTestable();
      expect(
        tester.getTopLeft(newer).dy,
        lessThan(tester.getTopLeft(older).dy),
      );
      final earlierRow = find.ancestor(of: older, matching: find.byType(Card));
      expect(
        find.descendant(of: earlierRow, matching: find.text('₱1,798.00')),
        findsOneWidget,
      );
      final expectedDate = MaterialLocalizations.of(
        tester.element(older),
      ).formatShortDate(olderAt.toLocal());
      expect(
        find.descendant(of: earlierRow, matching: find.text(expectedDate)),
        findsOneWidget,
      );

      await tester.tap(older);
      await tester.pumpAndSettle();
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await tester.pumpAndSettle();
      expect(find.text('Order details'), findsOneWidget);
      expect(find.widgetWithText(SelectableText, _older), findsOneWidget);
      expect(find.text(expectedDate), findsOneWidget);
      expect(find.text(_longShirtName), findsOneWidget);
      expect(find.text('Size M · Quantity 2'), findsOneWidget);
      expect(find.text('₱899.00 each'), findsOneWidget);
      expect(find.text('₱949.00 each'), findsNothing);
      expect(find.text(_delivery.address), findsOneWidget);
      final total = find.byWidgetPredicate(
        (widget) =>
            widget is OrderAmountRow &&
            widget.label == 'Total' &&
            widget.centavos == 179800,
      );
      expect(
        find.descendant(of: total, matching: find.text('₱1,798.00')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(_older));
      await tester.pumpAndSettle();
      expect(find.text(_older).hitTestable(), findsOneWidget);
    },
  );

  testWidgets(
    'History distinguishes initial loading, failure, and an empty retry',
    (tester) async {
      final firstRead = Completer<List<OrderSummary>>();
      var reads = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            orderHistoryProvider.overrideWith(
              (ref) => reads++ == 0 ? firstRead.future : Future.value([]),
            ),
          ],
          child: MaterialApp(
            home: Scaffold(body: OrdersPage(onBrowse: () {})),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Loading orders'), findsOneWidget);
      expect(find.text('No orders yet'), findsNothing);
      firstRead.completeError(StateError('Test read failure'));
      await tester.pumpAndSettle();
      expect(find.text('Could not load your orders.'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('No orders yet'), findsOneWidget);
      expect(find.text('Browse shirts'), findsOneWidget);
    },
  );

  testWidgets(
    'Keep order is harmless; confirmed cancellation refreshes history',
    (tester) async {
      final repository = _CancellationRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            orderRepositoryProvider.overrideWithValue(repository),
            orderHistoryProvider.overrideWith((ref) => repository.listOrders()),
            orderDetailsProvider(repository.order.reference).overrideWith(
              (ref) => repository.find(repository.order.reference),
            ),
          ],
          child: const MaterialApp(
            home: Scaffold(body: OrdersPage(onBrowse: _noop)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(repository.order.reference));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel order'));
      await tester.pumpAndSettle();
      expect(find.text('Cancel this demo order?'), findsOneWidget);
      await tester.tap(find.text('Keep order'));
      await tester.pumpAndSettle();
      expect(repository.order.status, OrderStatus.saved);
      expect(find.text('Cancelled'), findsNothing);

      await tester.tap(find.text('Cancel order'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yes, cancel order'));
      await tester.pump();
      expect(find.text('Cancelling…'), findsOneWidget);
      expect(repository.cancelCalls, 1);
      repository.gate.complete();
      await tester.pumpAndSettle();
      expect(repository.order.status, OrderStatus.cancelled);
      expect(find.text('Cancelled'), findsOneWidget);
      expect(find.text('Cancel order'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text(repository.order.reference), findsOneWidget);
      expect(find.text('Cancelled'), findsOneWidget);
    },
  );
}

void _noop() {}

class _CancellationRepository extends OrderRepository {
  _CancellationRepository() : super(() => throw UnimplementedError());

  SavedOrder order = SavedOrder(
    reference: 'FL-CANCEL-WIDGET',
    createdAt: DateTime.utc(2026),
    delivery: (
      name: 'Mika Example',
      mobile: '09000000000',
      address: '12 Test Street',
      city: 'Sample City',
      postalCode: '1100',
    ),
    subtotalCentavos: 89900,
    deliveryCentavos: 0,
    totalCentavos: 89900,
    items: const [
      (
        productId: 'shirt',
        productName: 'Sample Tee',
        size: 'M',
        quantity: 1,
        unitPriceCentavos: 89900,
      ),
    ],
  );
  final gate = Completer<void>();
  int cancelCalls = 0;

  @override
  Future<SavedOrder?> find(String reference) async =>
      reference == order.reference ? order : null;

  @override
  Future<List<OrderSummary>> listOrders() async => [
    (
      reference: order.reference,
      createdAt: order.createdAt,
      totalCentavos: order.totalCentavos,
      status: order.status,
    ),
  ];

  @override
  Future<SavedOrder?> cancel(String reference) async {
    cancelCalls++;
    if (!gate.isCompleted) await gate.future;
    order = SavedOrder(
      reference: order.reference,
      createdAt: order.createdAt,
      delivery: order.delivery,
      subtotalCentavos: order.subtotalCentavos,
      deliveryCentavos: order.deliveryCentavos,
      totalCentavos: order.totalCentavos,
      items: order.items,
      status: OrderStatus.cancelled,
    );
    return order;
  }
}

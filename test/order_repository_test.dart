import 'dart:io';

import 'package:fitlens/features/cart/cart_controller.dart';
import 'package:fitlens/features/cart/cart_database.dart';
import 'package:fitlens/features/cart/cart_repository.dart';
import 'package:fitlens/features/catalog/catalog_provider.dart';
import 'package:fitlens/features/catalog/product.dart';
import 'package:fitlens/features/checkout/checkout_models.dart';
import 'package:fitlens/features/checkout/order_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _medium = (productId: 'shirt', size: 'M');
const _large = (productId: 'shirt', size: 'L');
const _delivery = (
  name: 'Mika',
  mobile: '+639171234567',
  address: '12-A Rizal St., Brgy. 6',
  city: 'Quezon City',
  postalCode: '1100',
);

const _product = Product(
  id: 'shirt',
  name: 'Reviewed Shirt',
  description: 'Demo',
  imageAsset: 'shirt.png',
  variants: [
    ProductVariant(size: 'M', priceCentavos: 89900),
    ProductVariant(size: 'L', priceCentavos: 94900),
  ],
);

void main() {
  late String databasePath;
  late CartRepository cart;
  late OrderRepository orders;

  CartRepository openCart() => CartRepository(
    () => databaseFactoryFfi.openDatabase(
      databasePath,
      options: cartDatabaseOptions,
    ),
  );

  setUp(() async {
    sqfliteFfiInit();
    final directory = await Directory.systemTemp.createTemp('fitlens-orders-');
    addTearDown(() => directory.delete(recursive: true));
    databasePath = path.join(directory.path, 'cart.sqlite');
    cart = openCart();
    addTearDown(cart.close);
    orders = OrderRepository(cart.database);
  });

  Future<CheckoutReview> review([String reference = 'FL-REVIEW']) async {
    final container = ProviderContainer(
      overrides: [
        cartRepositoryProvider.overrideWithValue(cart),
        catalogProvider.overrideWith((ref) async => [_product]),
      ],
    );
    addTearDown(container.dispose);
    return CheckoutReview(
      reference,
      await container.read(cartProvider.future),
      _delivery,
    );
  }

  test(
    'Version 1 cart survives migration and the reviewed order survives reopening',
    () async {
      final oldDb = await databaseFactoryFfi.openDatabase(
        databasePath,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) => db.execute('''
          CREATE TABLE cart_lines (
            product_id TEXT NOT NULL, size TEXT NOT NULL,
            quantity INTEGER NOT NULL CHECK (typeof(quantity) = 'integer' AND quantity > 0),
            PRIMARY KEY (product_id, size)
          )
        '''),
        ),
      );
      await oldDb.insert('cart_lines', {
        'product_id': 'shirt',
        'size': 'M',
        'quantity': 2,
      });
      await oldDb.insert('cart_lines', {
        'product_id': 'shirt',
        'size': 'L',
        'quantity': 1,
      });
      await oldDb.close();

      expect(await cart.read(), {_medium: 2, _large: 1});
      final approved = await review();
      final saved = await orders.save(approved, reviewIsCurrent: () => true);
      await cart.close();

      final reopened = openCart();
      addTearDown(reopened.close);
      final stored = await OrderRepository(
        reopened.database,
      ).find(saved.reference);
      expect(stored?.createdAt, saved.createdAt);
      expect(stored?.delivery, _delivery);
      expect(stored?.subtotalCentavos, 274700);
      expect(stored?.deliveryCentavos, 0);
      expect(stored?.totalCentavos, 274700);
      expect(stored?.items, approved.items);
      expect(stored?.items.first.productName, 'Reviewed Shirt');
      expect(stored?.items.first.unitPriceCentavos, 89900);
      expect(await reopened.read(), isEmpty);
    },
  );

  test(
    'Version 2 saved receipts migrate with saved status and intact items',
    () async {
      final oldDb = await databaseFactoryFfi.openDatabase(
        databasePath,
        options: OpenDatabaseOptions(
          version: 2,
          onCreate: (db, _) async {
            await db.execute('''
            CREATE TABLE cart_lines (
              product_id TEXT NOT NULL, size TEXT NOT NULL,
              quantity INTEGER NOT NULL CHECK (typeof(quantity) = 'integer' AND quantity > 0),
              PRIMARY KEY (product_id, size)
            )
          ''');
            await db.execute('''
            CREATE TABLE orders (
              reference TEXT PRIMARY KEY NOT NULL, created_at TEXT NOT NULL,
              name TEXT NOT NULL, mobile TEXT NOT NULL, address TEXT NOT NULL,
              city TEXT NOT NULL, postal_code TEXT NOT NULL,
              subtotal_centavos INTEGER NOT NULL, delivery_centavos INTEGER NOT NULL,
              total_centavos INTEGER NOT NULL
            )
          ''');
            await db.execute('''
            CREATE TABLE order_items (
              order_reference TEXT NOT NULL REFERENCES orders(reference),
              product_id TEXT NOT NULL, product_name TEXT NOT NULL,
              size TEXT NOT NULL, quantity INTEGER NOT NULL,
              unit_price_centavos INTEGER NOT NULL,
              PRIMARY KEY (order_reference, product_id, size)
            )
          ''');
          },
        ),
      );
      await oldDb.insert('orders', {
        'reference': 'FL-OLD-SAVED',
        'created_at': DateTime.utc(2026).toIso8601String(),
        'name': _delivery.name,
        'mobile': _delivery.mobile,
        'address': _delivery.address,
        'city': _delivery.city,
        'postal_code': _delivery.postalCode,
        'subtotal_centavos': 89900,
        'delivery_centavos': 0,
        'total_centavos': 89900,
      });
      await oldDb.insert('order_items', {
        'order_reference': 'FL-OLD-SAVED',
        'product_id': 'shirt',
        'product_name': 'Reviewed Shirt',
        'size': 'M',
        'quantity': 1,
        'unit_price_centavos': 89900,
      });
      await oldDb.close();

      final migrated = await orders.find('FL-OLD-SAVED');
      expect(migrated?.status, OrderStatus.saved);
      expect(migrated?.items.single.productName, 'Reviewed Shirt');
      expect(migrated?.totalCentavos, 89900);
    },
  );

  test(
    'Cancellation is isolated, atomic, idempotent, and survives reopen',
    () async {
      await cart.add(_medium);
      final first = await orders.save(
        await review('FL-CANCEL-ONE'),
        reviewIsCurrent: () => true,
      );
      await cart.add(_large);
      final second = await orders.save(
        await review('FL-KEEP-TWO'),
        reviewIsCurrent: () => true,
      );
      await cart.add(_medium);
      final db = await cart.database();
      await db.execute('''
      CREATE TRIGGER fail_cancel BEFORE UPDATE OF status ON orders
      WHEN OLD.reference = 'FL-CANCEL-ONE'
      BEGIN SELECT RAISE(ABORT, 'forced cancellation failure'); END
    ''');
      await expectLater(
        orders.cancel(first.reference),
        throwsA(isA<DatabaseException>()),
      );
      expect((await orders.find(first.reference))?.status, OrderStatus.saved);
      expect(await cart.read(), {_medium: 1});

      await db.execute('DROP TRIGGER fail_cancel');
      final cancelled = await orders.cancel(first.reference);
      expect(cancelled?.status, OrderStatus.cancelled);
      expect(cancelled?.items, first.items);
      expect(cancelled?.delivery, first.delivery);
      expect(cancelled?.totalCentavos, first.totalCentavos);
      expect(
        (await orders.cancel(first.reference))?.status,
        OrderStatus.cancelled,
      );
      expect((await orders.find(second.reference))?.status, OrderStatus.saved);
      expect(await cart.read(), {_medium: 1});

      await cart.close();
      final reopened = openCart();
      addTearDown(reopened.close);
      final reopenedOrders = OrderRepository(reopened.database);
      expect(
        (await reopenedOrders.find(first.reference))?.status,
        OrderStatus.cancelled,
      );
      expect(
        (await reopenedOrders.find(first.reference))?.totalCentavos,
        89900,
      );
      expect((await reopenedOrders.find(first.reference))?.items, first.items);
      expect(
        (await reopenedOrders.find(second.reference))?.status,
        OrderStatus.saved,
      );
      expect(
        {
          for (final summary in await reopenedOrders.listOrders())
            summary.reference: summary.status,
        },
        {
          'FL-CANCEL-ONE': OrderStatus.cancelled,
          'FL-KEEP-TWO': OrderStatus.saved,
        },
      );
    },
  );

  test(
    'Failed cart deletion rolls everything back and a committed retry leaves a new cart',
    () async {
      await cart.add(_medium);
      await cart.add(_large);
      final approved = await review();
      final db = await cart.database();
      await db.execute('''
      CREATE TRIGGER fail_checkout AFTER DELETE ON cart_lines
      WHEN OLD.size = 'L'
      BEGIN SELECT RAISE(ABORT, 'forced checkout failure'); END
    ''');
      await expectLater(
        orders.save(approved, reviewIsCurrent: () => true),
        throwsA(isA<DatabaseException>()),
      );
      expect(await db.query('orders'), isEmpty);
      expect(await db.query('order_items'), isEmpty);
      expect(await cart.read(), {_medium: 1, _large: 1});

      await db.execute('DROP TRIGGER fail_checkout');
      final saved = await orders.save(approved, reviewIsCurrent: () => true);
      expect(await cart.read(), isEmpty);
      await cart.add(_medium);
      final repeated = await orders.save(
        approved,
        reviewIsCurrent: () => false,
      );
      expect(repeated.reference, saved.reference);
      expect(repeated.items, saved.items);
      expect(await db.query('orders'), hasLength(1));
      expect(await db.query('order_items'), hasLength(2));
      expect(await cart.read(), {_medium: 1});
    },
  );

  test('Changed catalog or cart prevents an order from being saved', () async {
    await cart.add(_medium);
    final approved = await review();
    expect(approved.matchesCatalog([_product]), isTrue);
    expect(approved.matchesCatalog([]), isFalse);
    const repriced = Product(
      id: 'shirt',
      name: 'Reviewed Shirt',
      description: 'Demo',
      imageAsset: 'shirt.png',
      variants: [ProductVariant(size: 'M', priceCentavos: 90000)],
    );
    await expectLater(
      orders.save(
        approved,
        reviewIsCurrent: () => approved.matchesCatalog([repriced]),
      ),
      throwsA(isA<CheckoutChanged>()),
    );
    await cart.add(_large);
    await expectLater(
      orders.save(approved, reviewIsCurrent: () => true),
      throwsA(isA<CheckoutChanged>()),
    );
    expect(await orders.find(approved.reference), isNull);
    expect(await cart.read(), {_medium: 1, _large: 1});
  });
}

# FitLens

## What works today

Shop has five offline sample shirts. Shoppers can choose a size, manage the SQLite-backed cart, and save a guest demo order on this device. **Find my size** and **Try in AR** are informational only. Confirmation opens the saved receipt in **Orders**. No payment or delivery is initiated. **My fit** remains a placeholder.

## How one tap works

Product detail owns local size and front/back view. [Product detail](lib/features/catalog/product_detail_page.dart) opens [product placeholders](lib/features/catalog/product_placeholder_page.dart); Back returns to that product. Both chart links open the [SEVN Co. Oversized / Drop Shoulder guide](lib/features/catalog/size_chart.dart) with S/M/L/XL in inches/cm; variants still gate selection. At large text, locality suggestions open below the field and accept valid unlisted places. [Delivery form](lib/features/checkout/delivery_form.dart)

`OrderRepository.save` commits order and item snapshots in one SQLite transaction. Confirmation’s **View in Orders** passes the saved reference through [CartPage](lib/features/cart/cart_page.dart) to [AppShell](lib/app_shell.dart), which selects Orders and pushes [OrderDetailsPage](lib/features/orders/orders_page.dart). Back reveals the refreshed list; checkout does not run again.

## Concepts I practiced

| Concept | Where we used it | Why it matters |
| --- | --- | --- |
| Local widget state | [Product detail](lib/features/catalog/product_detail_page.dart) | The page owns size and image view; pushing another route leaves it alive, while leaving the product page discards those choices. |
| Navigator stack | Product placeholders and confirmation | Push keeps the underlying screen; pop returns to it. Confirmation pops before the saved receipt opens, so Back cannot reopen Review. |
| Riverpod + repository | [Order providers](lib/features/orders/order_providers.dart), [order repository](lib/features/checkout/order_repository.dart) | Widgets watch loading, data, or error; SQL remains outside the UI. |
| Saved snapshot | [Checkout models](lib/features/checkout/checkout_models.dart) | Order name, size, price, and delivery details stay readable even if Shop data changes. |

## Run and verify

Run `flutter run -d chrome` or `flutter run -d <android-device-id>`. `flutter analyze` passed and all 31 tests passed. SQLite reopen checks passed; no full app restart was performed in this pass. Chrome’s preview stayed blank; Android licenses (`flutter doctor --android-licenses`), iOS, and Windows remain unverified. [Catalog tests](test/catalog_test.dart) · [Checkout tests](test/checkout_test.dart)

## Try it yourself

Open the second shirt, choose M, switch to Back, and visit **Find my size**. Use **Back to product** and check that the selected M chip and back artwork remain. Then use system Back from **Try in AR** and confirm it returns to the same product page.

[Changelog](docs/CHANGELOG.md) · [Agent workflow](docs/AGENT.md)

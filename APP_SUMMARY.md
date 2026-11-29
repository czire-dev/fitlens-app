# FitLens

## What works today

Shop shows five offline sample shirts. Shoppers can choose a size, add it to the SQLite-backed cart, edit quantities, and save a guest demo order on this device. **Find my size** and **Try in AR** open informational pages without requesting measurements or camera access. Confirmation can open the saved receipt in **Orders**. Receipts use the saved checkout snapshot. No payment or delivery is initiated. **My fit** remains a placeholder.

## How one tap works

Product detail stores size and front/back view in its own `State`; informational routes sit above it, so Back restores the same instance. [Product detail](lib/features/catalog/product_detail_page.dart) opens [product placeholders](lib/features/catalog/product_placeholder_page.dart), and the size page reuses the [SEVN size chart](lib/features/catalog/size_chart.dart).

`OrderRepository.save` commits order and item snapshots in one SQLite transaction. Confirmation’s **View in Orders** passes the saved reference through [CartPage](lib/features/cart/cart_page.dart) to [AppShell](lib/app_shell.dart), which selects Orders and pushes [OrderDetailsPage](lib/features/orders/orders_page.dart). Back reveals the refreshed list; checkout does not run again.

## Concepts I practiced

| Concept | Where we used it | Why it matters |
| --- | --- | --- |
| Local widget state | [Product detail](lib/features/catalog/product_detail_page.dart) | The page owns size and image view; pushing another route leaves it alive, while leaving the product page discards those choices. |
| Navigator stack | Product placeholders and confirmation | Push keeps the underlying screen; pop returns to it. Confirmation pops before the saved receipt opens, so Back cannot reopen Review. |
| Riverpod + repository | [Order providers](lib/features/orders/order_providers.dart), [order repository](lib/features/checkout/order_repository.dart) | Widgets watch loading, data, or error; SQL remains outside the UI. |
| Saved snapshot | [Checkout models](lib/features/checkout/checkout_models.dart) | Order name, size, price, and delivery details stay readable even if Shop data changes. |

## Run and verify

Run `flutter run -d chrome` or `flutter run -d <android-device-id>`. Analysis reported no issues and all 29 tests passed, including both navigation risks. Chrome launched, but its phone-width preview stayed blank while loading, so visual inspection was incomplete. Android, iOS, and Windows were not tested. See [catalog tests](test/catalog_test.dart) and [checkout tests](test/checkout_test.dart).

## Try it yourself

Open the second shirt, choose M, switch to Back, and visit **Find my size**. Use **Back to product** and check that the selected M chip and back artwork remain. Then use system Back from **Try in AR** and confirm it returns to the same product page.

[Changelog](docs/CHANGELOG.md) · [Agent workflow](docs/AGENT.md)

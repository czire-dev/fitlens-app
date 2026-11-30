# FitLens

## What works today

Shop has five offline sample shirts. Shoppers can choose a size, manage the SQLite-backed cart, save a guest demo order on this device, and cancel a saved demo order. Orders and receipts remain in local history with their original amounts and delivery details. **Find my size** and **Try in AR** are informational only. No payment or delivery is initiated. **My fit** remains a placeholder.

## How one tap works

Product detail owns local size and front/back view. [Product detail](lib/features/catalog/product_detail_page.dart) opens [product placeholders](lib/features/catalog/product_placeholder_page.dart); Back returns to that product. Both chart links open the [SEVN Co. Oversized / Drop Shoulder guide](lib/features/catalog/size_chart.dart) with S/M/L/XL in inches/cm; variants still gate selection. At large text, locality suggestions open below the field and accept valid unlisted places. [Delivery form](lib/features/checkout/delivery_form.dart)

`OrderRepository.save` commits order and item snapshots in one SQLite transaction. On a receipt, **Cancel order** asks for confirmation, then `OrderRepository.cancel` changes only that order’s status in a SQLite transaction. Receipts, totals, items, and Cart stay intact; Orders refreshes when going back. Confirmation’s **View in Orders** passes the saved reference through [CartPage](lib/features/cart/cart_page.dart) to [AppShell](lib/app_shell.dart), which selects Orders and pushes [OrderDetailsPage](lib/features/orders/orders_page.dart). Checkout does not run again.

## Concepts I practiced

| Concept | Where we used it | Why it matters |
| --- | --- | --- |
| Local widget state | [Product detail](lib/features/catalog/product_detail_page.dart) | The page owns size and image view; pushing another route leaves it alive, while leaving the product page discards those choices. |
| Navigator stack | Product placeholders and confirmation | Push keeps the underlying screen; pop returns to it. Confirmation pops before the saved receipt opens, so Back cannot reopen Review. |
| Riverpod + repository | [Order providers](lib/features/orders/order_providers.dart), [order repository](lib/features/checkout/order_repository.dart) | Widgets watch loading, data, or error; SQL remains outside the UI. |
| Saved snapshot | [Checkout models](lib/features/checkout/checkout_models.dart) | Order name, size, price, and delivery details stay readable even if Shop data changes. |

## Run and verify

Run `flutter run -d chrome` or `flutter run -d <android-device-id>`. Analysis and all 34 tests passed, including order migration, cancellation failure/retry, idempotency, and history refresh. SQLite close/reopen confirmed both order states and the original receipt snapshots. Chrome launched, but I could not inspect its UI; Android, iOS, and Windows remain visually unverified. [Order history tests](test/order_history_test.dart) · [Repository tests](test/order_repository_test.dart)

## Try it yourself

Open the second shirt, choose M, switch to Back, and visit **Find my size**. Use **Back to product** and check that the selected M chip and back artwork remain. Then use system Back from **Try in AR** and confirm it returns to the same product page.

[Changelog](docs/CHANGELOG.md) · [Agent workflow](docs/AGENT.md)

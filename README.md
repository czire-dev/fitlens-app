# FitLens

FitLens is a Flutter shopping app for SEVN Co. Shoppers can browse streetwear, check shirt measurements, choose an available size, and save a demo order on their device. It is the shopping foundation for a thesis project on shirt size recommendation and augmented reality try-on.

## Try the app

1. Open **Shop** and select a shirt. Open the **Size guide** to see SEVN’s oversized shirt measurements in inches and centimeters.
2. Choose an available size and tap **Add to cart**. Adding the same shirt and size twice increases its quantity. Choosing a different size creates a separate cart item.
3. Open **Cart**, review the quantities and subtotal, then proceed to checkout. Use fictional delivery details when testing.
4. Review the items, address, and total, then tap **Save demo order**. The confirmation screen links to the saved receipt.
5. Restart the app and open **Orders**. The receipt keeps the product names, sizes, and prices recorded at checkout. You can cancel a saved demo order from its details page. Cancelled orders remain in history.

Demo orders are stored locally. Saving an order does not send it to SEVN Co., take payment, or arrange delivery.

## How it works

| Part                     | Responsibility                                                                                                      |
| ------------------------ | ------------------------------------------------------------------------------------------------------------------- |
| Flutter                  | Renders the storefront, product pages, cart, checkout, and order history.                                           |
| Riverpod                 | Shares catalog and cart state across screens. Screen-specific choices, such as the selected shirt size, stay local. |
| Bundled JSON and artwork | Supply five offline sample shirts, their available sizes, and variant prices.                                       |
| SQLite                   | Saves cart quantities and order records across app restarts.                                                        |

The **cart** uses current catalog prices. A **receipt** uses a snapshot of what the shopper approved. If a shirt’s price changes tomorrow, yesterday’s receipt still shows the original amount. Prices are stored in integer centavos, and checkout saves the order and clears the cart in one database transaction.

## Run locally

From the repository root, with the Flutter SDK installed:

    flutter pub get
    flutter devices
    flutter run -d <device-id>

Replace `<device-id>` with a device listed by Flutter. For Android, connect a phone with USB debugging enabled or start an emulator first. Run `flutter doctor` if Flutter cannot detect your device or reports a toolchain issue.

To run the checks:

    flutter analyze
    flutter test

## Project layout

| Path                        | What you’ll find                                                          |
| --------------------------- | ------------------------------------------------------------------------- |
| `lib/features/`             | Feature code for the catalog, cart, checkout, and orders.                 |
| `lib/core/`                 | App-wide configuration and theme.                                         |
| `lib/shared/`               | Widgets reused across features, including garment previews.               |
| `assets/data/products.json` | Sample catalog data. Start here to change a shirt or its available sizes. |
| `test/`                     | Automated checks for shopping flows, pricing, and persistence.            |

## Thesis features in development

**Find my size** and **Try in AR** currently open informational screens. The planned thesis application adds fit recommendations based on chest measurements and preferred fit, camera-based measurement, AR garment previews, shirt customization, customer accounts, a web admin dashboard, and Maya Sandbox payment verification.

For a short walkthrough of the current implementation, see [APP_SUMMARY.md](APP_SUMMARY.md). For changes and verification notes by milestone, see the [changelog](docs/CHANGELOG.md).

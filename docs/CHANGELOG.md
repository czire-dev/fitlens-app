# FitLens changelog

## Starting baseline (previously reported)

FitLens had an ivory streetwear storefront and a detail page for the sample SEVN Black Graphic Tee. The offline Riverpod catalog showed one product with front/back placeholders and local M/L selection. Formatting, analysis, five widget tests, and a 390 × 844 Chrome visual check were previously reported as passing. Android, iOS, and Windows desktop were untested.

## 2026-11-27 — Five shirts and bottom navigation

Added five offline sample shirts so shoppers can compare artwork, sizes, and prices. Added Shop, My fit, Cart, and Orders tabs so switching destinations preserves your place in Shop. Added a workflow and changelog for future batches.

Formatting, Flutter analysis, and all 11 tests passed. In Chrome at 390 × 844, the last card was fully reachable above the bar, Cart showed its placeholder, and the Slate Signal detail showed the exact XL price. Both tab switching and Back preserved the Shop position. The artwork is illustrative, the three secondary tabs are placeholders, and native targets were untested.

## 2026-11-28 — Select a size and build the cart

Added a size chart and availability checks, then connected product details to an in-memory cart so shoppers can combine variants, edit quantities, and see exact totals. Formatting, analysis, and all 14 tests passed. Chrome at 390 × 844 verified the chart, adding, editing, and removing the last item. Measurements are pending, the cart resets on restart, and native targets were untested.

## 2026-11-28 — Cart layout redesign

Added product thumbnails, compact quantity controls, and a pinned subtotal so shoppers can recognize and edit items while scrolling. The empty cart now uses an illustrated prompt to return to Shop. Formatting, analysis, and all 15 tests passed, including a long product name at 2× text on a 320 × 480 viewport. Inspected empty, one-item, and multi-item carts in Chrome at 390 × 844. Native targets were untested.

## 2026-11-28 — Keep the cart after restart

Saved variant quantities to SQLite so Cart survives restarts while prices continue to come from the catalog. Added retry for failed reads and writes, and kept unavailable lines removable. All 20 tests passed, including a real SQLite reopen test. Chrome restored one M and one L at ₱1,798.00 after a full browser restart with the same profile and origin. Android, iOS, and the Windows app were untested.

## 2026-11-28 — Checkout and save a demo order

Added guest delivery details and review so shoppers can verify their cart before saving an order on this device. The SQLite migration preserves existing carts, and saving the reviewed snapshot and clearing Cart happen in one transaction. All 25 tests passed, including migration, rollback, and repeat submission. Chrome at 390 × 844 showed the confirmation reference and empty Cart after saving. Payment, fulfillment, and order history remain outside this batch. Native apps were untested.

## 2026-11-28 — Polish checkout screens

Grouped delivery fields and added offline city suggestions so shoppers can enter addresses faster. Review now shows product artwork and a clearer price breakdown. The receipt offers a copyable reference and a direct return to Shop. Formatting, analysis, and all 26 tests passed. Chrome showed the Caloocan suggestion, a wrapped address, and matching review and receipt totals. Saved-profile autofill and native apps were untested.

## 2026-11-28 — Add local order history

Added a newest-first Orders list and read-only receipts from saved checkout snapshots, so later catalog changes do not alter past orders. Formatting, analysis, and all 28 tests passed, including SQLite reopen, timestamp ordering, empty history, refresh after checkout, and a fixture price-change check. Chrome was used to inspect a saved receipt; a clean first-launch visual check was unavailable, and native apps were untested.

## 2026-11-29 — Connect product placeholders and order receipts

Made **Find my size** and **Try in AR** open distinct offline information pages while preserving the product page’s selected size and image view. Confirmation can now open the exact saved receipt from Orders, whose history refreshes behind it. Formatting, analysis, and all 29 tests passed. Chrome launched, but the temporary preview remained on a blank loading screen; Android, iOS, and Windows were untested.

## 2026-11-29 — Reliability pass

At large text sizes, the city suggestion menu now opens below its field so it stays tappable above the keyboard. SQLite tests verified cart close/reopen, transaction rollback and retry, and snapshot prices; widget tests verified validation, draft recovery, rapid retry taps, long content at 2× text, and single-order routing. Formatting, analysis, and all 30 tests passed. No full app restart was performed; Android was unavailable because SDK licenses remain unaccepted, and Chrome’s visual preview stayed blank.

## 2026-11-30 — Add the SEVN Co. size guide

Replaced pending measurements with the official Oversized / Drop Shoulder S–XL guide, labeled inch/centimeter values, and added the fit explanation. Existing variants still gate size selection. The M/L-only widget check confirmed all four guide sizes, XL length, and L selection after closing. Formatting, analysis, and all 31 tests passed; verification was in widget tests, with no device or browser visual check.

## 2026-11-30 — Cancel saved demo orders

Added a saved/cancelled order status with a migration that preserves existing receipts, and a confirmation-gated receipt action that updates only the chosen order. The Orders list now marks cancelled orders; cart contents and receipt snapshots remain unchanged. Formatting, analysis, and all 34 tests passed, including migration, write failure, repeated cancellation, and UI confirmation/history refresh. Chrome launched but its UI could not be inspected; Android, iOS, and Windows remain visually unverified.


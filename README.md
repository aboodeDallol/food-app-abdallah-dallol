# Food Delivery App UI

A Flutter training project that implements the three screens from the Figma design: **Home**, **Item Details**, and **Cart**. It uses local demo data and `setState` only — no state management packages, no SharedPreferences, no backend.

## Screenshots

Actual app renders at a 390 × 844 logical-pixel viewport, captured from Flutter (`docs/screenshots/`). The cart screenshot shows three items and includes the default Extra Cheddar add-on in the burger price.

| Home | Item Details | Cart |
| :---: | :---: | :---: |
| <img src="docs/screenshots/home.png" alt="Home screen with search, category filters, and food cards" width="240"> | <img src="docs/screenshots/item-details.png" alt="Item details with quantity controls and Extra Cheddar selected" width="240"> | <img src="docs/screenshots/cart.png" alt="Cart with three items, quantities, delivery fee, and total" width="240"> |

## Features

- **Home**
  - Food cards are built from a single `List<Food>` in `lib/menu.dart`.
  - Category chips (`All`, `Burgers`, `Pizza`, `Pasta`, `Salads`, `Sides`) filter the menu.
  - Search filters dishes by name.
  - Tapping a food card opens **Item Details**; the cart icon opens **Cart**.
  - The cart icon badge shows the total number of units in the cart and updates on every change.
  - The `+` button on a card adds one unit quickly.
- **Item Details**
  - Shows the dish image, name, rating, prep time, price, description, and quantity picker.
  - Quantity has no stock limit (any quantity is available).
  - Every dish has the same three add-ons: **Extra Cheddar +$1.50**, **Crispy Bacon +$2.00**, **Truffle Fries +$3.50**. Extra Cheddar is selected by default like the Figma design; toggling add-ons updates the price per unit.
  - **Add to Cart** adds the chosen quantity and add-ons, then returns to Home.
- **Cart**
  - Adding a dish that is already in the cart increases its quantity instead of creating a duplicate row.
  - Each row has `−` / `+` quantity controls; the minimum quantity is 1.
  - Each row can be deleted.
  - Subtotal, a demo `$2.50` delivery fee, and Total update automatically.
  - Removing every row shows the empty-cart state and disables **Place Order**.
- **State**: only `setState` is used (`MenuFlow` in `lib/main.dart`).

## Project structure

```text
lib/menu.dart                 Food list, AddOn, CartLine, money helper
lib/main.dart                 App shell, Home, Item Details, Cart, setState logic
assets/food/                  Food images (one PNG per dish)
test/widget_test.dart         Widget tests for every required behavior and overflow checks
tool/screenshots_test.dart    Renders the three README screenshots at 390 × 844
docs/screenshots/             Screenshots used by this README
docs/RUN-AR.md                شرح التشغيل والكود بالعربي
```

## Run

Install [Flutter](https://docs.flutter.dev/get-started/install) and set up either an Android device/emulator or Chrome. Open the project folder containing `pubspec.yaml`. Tested with Flutter 3.50.2 (stable).

```sh
flutter doctor
flutter pub get
flutter devices
flutter run
```

For Chrome, use `flutter run -d chrome`. If your network blocks the CanvasKit CDN, run `flutter run -d chrome --no-web-resources-cdn` or `flutter build web --no-web-resources-cdn`.

To verify the project after edits:

```sh
flutter analyze
flutter test
```

To regenerate the README screenshots:

```sh
flutter test tool/screenshots_test.dart
```

## How it works

- `lib/menu.dart` holds the food list, add-ons, and cart line model. Prices are integers in cents so totals do not pick up decimal rounding errors.
- `MenuFlow` owns the cart as a map keyed by food ID. Adding the same food increments its quantity instead of making another row. The Home badge counts units, not distinct dishes.
- `ItemPage` uses local `setState` for quantity and add-ons.
- One dish has one cart row. If you change its add-ons after adding it, the new selection replaces the add-ons for all units of that dish. Add-on prices are per unit.
- The address, promo banner, notifications, bottom navigation placeholders, and checkout are sample UI. The promo does not change pricing. `Place Order` only confirms a demo order and clears the cart; no payment or delivery happens.

## Design reference

- [Food Delivery App - 3 Screens (Figma)](https://www.figma.com/design/bb8ourbF3X5Qc6my4DawV0/Food-Delivery-App---3-Screens?node-id=0-1)
- Food imagery was extracted from the supplied Figma export PDF (`Food Delivery App - 3 Screens.pdf`). It belongs to the original design/template authors and is used here for the training task; replace the assets if the license requires it.

[شرح التشغيل والكود بالعربي](docs/RUN-AR.md)

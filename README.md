# BongGaz

An Android/iOS app for small LPG businesses. It keeps track of customers,
orders, deliveries, trips to the supplier, your own tanks, prices and sales.
Everything is saved on the phone in SQLite, so it works without internet.

## Features

**Customers**
- Add a customer with their name, contact number, address and notes
- Then, on the customer's page, set how many tanks of each size they own and
  add as many orders as they make over time
- Call, text or open the address in Google Maps from the customer's page
- Search by name, number or address
- See each customer's open orders, unpaid balance, reminders and past orders

**Orders and deliveries**
- Order any product for a customer, with how many empty tanks they gave you
- A customer can order more than the tanks they gave. The app shows the
  shortfall and counts the extra tanks as your tanks lent to them.
- Record drop-offs as you hand tanks over, all at once or a few at a time
- The Deliveries tab shows what to load, and for each customer what they
  ordered, how many tanks they gave, how many you dropped and how many are left
- **Done** moves the order to History and counts it as a sale
- Payments in cash, GCash, bank transfer or other, including partial payments
- Unpaid balances list
- Edit, cancel, reopen or delete orders; undo a drop-off or payment

**Products and prices**
- Sell anything: LPG refills of any size, new tanks, regulators, hoses, stoves...
- A photo for each product (camera or gallery), which you can change or remove
- **Price changes only affect new orders.** If 11kg goes from ₱1,250 to ₱1,280,
  orders made at ₱1,250 and their sales totals stay at ₱1,250.
- Price change history per product

**Supplier trips**
- What you refilled or bought per size (2.8kg, 11kg, ...), with **your tanks and
  customers' tanks counted separately**
- One tap fills in the customers' tanks from open orders
- Repaint (default ₱50) and replace (default ₱500) per tank, yours or a customer's
- Trip expenses: transport, gasoline, food, other

**My tanks**
- Your own tanks per size: full, empty, lent out to customers, damaged
- Counts update by themselves from supplier trips and drop-offs; correct them
  any time after a recount
- Record when a customer returns the tanks you lent them

**Sales**
- Per day, week or month: sales, profit, payments collected and costs
- Sales by product
- Past days, weeks or months with their totals
- Order history grouped by day, with the sum

**Reminders**
- Set a date and time on a customer or order and get a phone notification,
  even when the app is closed
- Optional reminder when an order has a delivery date

**Settings**
- Light, dark or phone theme
- Text size: small, normal, large, extra large
- Business name, and the default repaint and replace prices
- Back up everything (data and photos) to one file you can save to Google
  Drive, Messenger or email, and restore it on another phone

**Security**
- App lock: a 4 to 6 digit PIN when the app opens, with optional fingerprint
  or face unlock. It locks again after you leave the app (right away, after
  1 minute or after 5 minutes). Easy PINs such as 1234 or 0000 are refused.
- Wrong PINs: after 5 wrong tries, tries are paused (30 seconds, growing to
  15 minutes). The count is kept even if the app is closed.
- Forgot the PIN? Reset it with the phone's own screen lock.
- The PIN is never saved. Only a salted PBKDF2-SHA256 hash of it is kept,
  in a file that is not part of backups.
- Hide in recent apps: shows a blank screen in the recent-apps view and
  blocks screenshots (Android), or a plain cover in the app switcher (iOS)
- Password-protected backups, encrypted with AES-256 (key made with
  PBKDF2-SHA256, 150,000 rounds)
- A backup is checked before it replaces anything: wrong, damaged or newer
  files are refused, and photo names cannot write outside the photo folder
- Works offline: the Android release app does not ask for internet access

## Built with

- [Flutter](https://flutter.dev) (Dart)
- SQLite through [sqflite](https://pub.dev/packages/sqflite)
- [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications)
  and [timezone](https://pub.dev/packages/timezone) for reminders
- [image_picker](https://pub.dev/packages/image_picker) and
  [path_provider](https://pub.dev/packages/path_provider) for product photos
- [share_plus](https://pub.dev/packages/share_plus),
  [file_picker](https://pub.dev/packages/file_picker) and
  [archive](https://pub.dev/packages/archive) for backup and restore
- [url_launcher](https://pub.dev/packages/url_launcher) for call, text and maps
- [local_auth](https://pub.dev/packages/local_auth) for fingerprint and face
  unlock, and [crypto](https://pub.dev/packages/crypto) for PIN and password
  hashing
- [intl](https://pub.dev/packages/intl) for dates

## Getting started

Requires Flutter 3.47 or newer (Dart 3.13).

```bash
flutter pub get
flutter run            # with an Android phone or emulator connected
```

> **Windows:** keep the project in a folder **without spaces** in its path
> (e.g. `C:\Users\you\bonggaz`). Some packages run a native build step that
> fails when the project path has a space in it.

Run the checks:

```bash
flutter analyze
flutter test
```

Build an APK to install on a phone:

```bash
flutter build apk --release --obfuscate --split-debug-info=build/symbols
# -> build/app/outputs/flutter-apk/app-release.apk
```

`--obfuscate` makes the app's code harder to read if someone unpacks the
APK. Keep the `build/symbols` folder: it is needed to read crash reports.

The release build uses the debug signing key. Set up your own key before
publishing to the Play Store: <https://docs.flutter.dev/deployment/android>.

## Project structure

```
lib/
├── main.dart                 # Start-up: app lock, database, settings, photos, notifications
├── app.dart                  # MaterialApp: themes, text size, app lock over everything
├── core/
│   ├── constants/            # App name, ₱ sign, default repaint/replace prices
│   ├── security/             # PBKDF2 key making for the PIN and backup passwords
│   ├── settings/             # Theme, text size, business name (saved in SQLite)
│   ├── theme/                # Light and dark themes
│   └── utils/                # Money (centavos <-> ₱), day/week/month ranges, date text
├── data/
│   ├── database/             # SQLite schema and database opener
│   ├── models/               # One class per table, plus combined views
│   └── repositories/         # All reads and writes, and the business rules
├── services/                 # App lock, notifications, product photos, backup/restore
├── widgets/                  # Shared widgets (inputs, tiles, live lists)
└── features/                 # One folder per screen area
    ├── shell/                # Bottom navigation: Home, Customers, Deliveries, Supplier, Sales
    ├── home/                 # Today's numbers, next reminders, shortcuts
    ├── customers/            # List, add/edit, customer page, tanks they own
    ├── orders/               # New/edit order, order page, drop-off, payment, Done
    ├── deliveries/           # What's left to drop off
    ├── products/             # Products, prices and photos
    ├── supplier_trips/       # Trips to the supplier
    ├── inventory/            # My Tanks
    ├── reports/              # Sales per day/week/month
    ├── history/              # Done orders
    ├── unpaid/               # Unpaid balances
    ├── expenses/             # All expenses
    ├── reminders/            # Reminder list and form
    ├── security/             # Lock screen, PIN keypad, Security settings
    └── settings/             # Settings, backup and restore
test/                         # Unit, database and screen tests
docs/data-model.md            # Tables and business rules
```

How the data is stored and how the rules work (locked prices, lent tanks,
drop-offs, sales totals) is explained in [docs/data-model.md](docs/data-model.md).

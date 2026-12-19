# Data model

All data lives in one SQLite database on the phone (`bonggaz.db`). The tables
are created in [`lib/data/database/schema.dart`](../lib/data/database/schema.dart),
each table has a matching class in [`lib/data/models/`](../lib/data/models/),
and all reads and writes go through [`lib/data/repositories/`](../lib/data/repositories/).

## Conventions

| What     | How it is stored                                              |
|----------|---------------------------------------------------------------|
| Money    | Whole centavos as INTEGER: ₱1,250.00 is `125000`. No decimals, so totals never drift. |
| Dates    | INTEGER milliseconds since epoch.                             |
| Booleans | INTEGER 0 / 1.                                                |
| Enums    | TEXT, the Dart enum name (`lpgRefill`, `gcash`, ...).         |
| Photos   | Files in the app's `product_photos` folder; the table stores only the file name. |

## Tables

| Table                 | Model              | Holds                                                     |
|-----------------------|--------------------|-----------------------------------------------------------|
| `app_settings`        | –                  | Theme, text size, business name, repaint/replace prices    |
| `customers`           | `Customer`         | Name, contact number, address, notes                      |
| `customer_tanks`      | `CustomerTank`     | How many tanks of each size a customer owns               |
| `products`            | `Product`          | Anything sold, its current price, cost and photo          |
| `price_changes`       | `PriceChange`      | Log of every price change                                 |
| `orders`              | `CustomerOrder`    | Order: customer, dates, status                            |
| `order_items`         | `OrderItem`        | Order lines with the **locked price** and tanks received  |
| `payments`            | `Payment`          | Money received for an order (can be several)              |
| `delivery_drops`      | `DeliveryDrop`     | Tanks/items handed to the customer (can be several)       |
| `reminders`           | `Reminder`         | Date/time to notify, optionally for a customer or order   |
| `supplier_trips`      | `SupplierTrip`     | A trip to the direct supplier                             |
| `supplier_trip_items` | `SupplierTripItem` | Per product: your quantity + customers' quantity, cost each |
| `tank_services`       | `TankService`      | Repaints and replacements, yours or a customer's          |
| `expenses`            | `Expense`          | Transport, gasoline, food, other; optionally from a trip  |
| `tank_inventory`      | `TankInventory`    | Your own tanks per size: full, empty, damaged             |
| `tank_returns`        | `TankReturn`       | Lent tanks a customer gave back                           |

`OrderDetails`, `TripDetails`, `SalesSummary`, `CustomerSummary`, `TankStock`
and `LentTanks` are not tables. They are put together from the tables above
for the screens.

## Business rules

### 1. Prices are locked into each order
When an order is made, the product's current price is **copied** into
`order_items.unit_price_centavos` (and its name into `product_name`).
Changing a product's price only updates `products.price_centavos` and adds a
`price_changes` row. Old orders and every sales total keep the old price.

> 11kg was ₱1,250 all last week → those orders total at ₱1,250.
> The price changes to ₱1,280 → only orders made from now on use ₱1,280.

The price on an order line can also be edited by hand (e.g. a discount).

### 2. Customers can order more than the tanks they give
Each order line stores `quantity` (ordered) and `tanks_received` (empty tanks
the customer handed over). These can differ and the app allows it. The
difference is covered with your own tanks.

When tanks are dropped off, the customer's own tanks go back first. Anything
dropped beyond `tanks_received` is one of yours, so:

- your **full** count goes down by that many, and
- those tanks show as **lent out** to that customer until you record a return
  on the customer's page (they come back **empty**).

"Lent out" is never stored. It is always worked out from orders, drops and
`tank_returns`, so it can't drift. Cancelling or deleting an order, or undoing
a drop-off, puts the tanks back automatically. If the customer had already
returned those tanks, that return is taken off too (newest first), so an old
return never hides tanks lent to them later.

### 3. Your tanks vs customer tanks on supplier trips
Each trip line has `owner_quantity` and `customer_quantity`, so refilling both
together doesn't mix up the counts. Only your tanks change `tank_inventory`:
your empties become full. If you refill more than the empties on record, the
extra count as newly bought tanks. Editing or deleting a trip moves the counts
back by the difference.

Repaints and replacements are costs only; they don't change the counts.
The counts can be corrected by hand at any time on My Tanks.

### 4. Drop-offs and Done
Each hand-over is a `delivery_drops` row, so one order can be dropped off in
parts.

- **Left to drop** = ordered − sum of drops
- Status: `pending` → `partiallyDelivered` (after the first drop) → `done`,
  or `cancelled`
- **Done** records anything still not dropped as dropped now, sets
  `completed_at`, closes the order's reminders and moves the order to History.
  A done order can be reopened.

### 5. How sales are counted
- **Sales** for a day/week/month = sum of `unit_price_centavos × quantity` for
  orders marked Done (`completed_at`) in that range.
- **Collected** = payments with `paid_at` in the range.
- **Costs** = supplier trip items + repaints/replacements (by trip date) +
  expenses (by date).
- **Profit** = sales − costs.
- Weeks run Monday to Sunday.

### 6. Deleting
- A product used in any order, trip or repair can't be deleted, only hidden.
- Deleting a customer deletes their orders and reminders (the app asks first),
  and puts back any of your tanks they still had.

## Backup file
A backup without a password is a `.zip` with `bonggaz.db` and a
`product_photos/` folder.

A backup with a password is a `.zip` with two files:

| File | What it holds |
|---|---|
| `bonggaz-backup.json` | `format: "bonggaz-backup"`, `version: 2`, `kdf: "pbkdf2-sha256"`, `iterations` (150,000), a random 16-byte `salt` (base64) |
| `data.zip` | The same `.zip` as above, encrypted with AES-256 (WinZip AES) using the key made from the password, the salt and the iterations |

Nothing personal can be read without the password. A wrong password is
caught by the AES password check, and any change to the file by the AES
checksum.

Before a restore replaces anything, the app checks the backup:
- It must be a `.zip` of either kind above.
- The iteration count must be between 1,000 and 5,000,000, so a made-up
  file cannot freeze the app.
- The unpacked size must be at most 1 GB.
- `bonggaz.db` must be a SQLite file that passes `PRAGMA quick_check`.
- It must have every table, and a `user_version` from 1 up to this app's
  schema version. A backup from a newer app is refused with a message to
  update.
- Photos are written under their plain file name only (any `../` is
  dropped), and only picture types (`.jpg`, `.png`, `.webp`, `.gif`,
  `.heic`) are kept.

Restoring replaces the database and photos, then schedules the reminders
again. If the new database cannot be opened, the old one is put back.
Backup copies left in the app's temporary folder are deleted before each new
backup and when the app starts.

## App lock settings (`app_lock.json`)
The app lock settings belong to the phone, not the business data, so they
are kept in `app_lock.json` in the app's private support folder, not in
SQLite. A backup never carries the PIN, and restoring a backup never changes
it.

| Key | Meaning |
|---|---|
| `enabled` | App lock on or off |
| `pin` | `salt` (16 random bytes), `hash` (PBKDF2-SHA256, 30,000 rounds), `iterations`, `length` (4 to 6). The PIN itself is never saved. |
| `biometrics` | Unlock with fingerprint or face |
| `delay` | `immediately`, `oneMinute` or `fiveMinutes`: how long the app can be in the background before it locks |
| `hideInRecents` | Blank screen in recent apps and no screenshots (Android `FLAG_SECURE`); plain cover in the app switcher (iOS) |
| `failed`, `blockedUntil` | Wrong PINs in a row, and when the next try is allowed. Kept here so closing the app does not reset them. |

After 5 wrong PINs, each wrong try pauses tries for 30 seconds, then 1, 2,
4 and 8 minutes, then 15 minutes for every try after that. A right PIN, a
fingerprint, or the phone's screen lock (Forgot PIN) resets the count.
Leaving the app on purpose to take a photo, pick a file, share a backup or
answer a permission prompt does not lock it, unless that takes more than
5 minutes.

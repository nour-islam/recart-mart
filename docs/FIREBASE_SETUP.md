# Firebase / Firestore Setup — ReCart Mart

Firebase/Firestore is the **primary external backend** for ReCart Mart.
The app also runs in **local demo mode** when Firebase is not configured
on a build, so the graduation demo never opens to a crash or blank page.
Account screen shows which mode the current build is in.

## Current state (19 Dec 2026)

- Firebase project **`recart-mart`** exists (Spark plan).
- Apps already registered: `recart_mart` (Android), `recart_mart` (iOS),
  `recart_mart` (Web).
- Firestore database `(default)` exists but is **empty** (no collections).
- Authentication exists, **Email/Password provider is Enabled**, no users yet.
- Nour's computer already has generated `lib/firebase_options.dart` and
  `android/app/google-services.json` (untracked). This repo copy does not.
- This repo now contains the Firebase dependencies and integration code,
  but **not** Nour's generated config values. Do not invent them.

## What only Nour can do (in order)

### 1. Email/Password sign-in — DONE
Already Enabled in Firebase Console → Authentication → Sign-in method.

### 2. Publish the security rules
Firestore Database → **Rules** → replace the contents with
[`firestore.rules`](../firestore.rules) from this repo → **Publish**.

If you enable Storage (Build → Storage → Get started), also publish
[`storage.rules`](../storage.rules) under Storage → Rules.

### 3. Generate the app config on your computer
Install the tools once:

```bash
# Firebase CLI: https://firebase.google.com/docs/cli
firebase login
dart pub global activate flutterfire_cli
```

Then, inside the project folder (after `git pull`):

```bash
flutter pub get
flutterfire configure --project=recart-mart
```

Select the existing Android / iOS / Web apps when asked. This generates
`lib/firebase_options.dart` (replacing the placeholder in this repo),
`android/app/google-services.json`, and the iOS plist. These config
files are **not secrets** — commit them so every build connects to the
same project:

```bash
git add lib/firebase_options.dart android/app/google-services.json ios/Runner/GoogleService-Info.plist
git commit -m "Add Firebase config for recart-mart"
git push
```

**Already generated on Nour's computer:** `lib/firebase_options.dart`
and `android/app/google-services.json` exist locally (untracked), which
is why VS Code showed "Target of URI doesn't exist" until the Firebase
packages were added to pubspec. Do NOT overwrite them with the
placeholder `lib/firebase_options.dart` in this repo. Before `git pull`,
copy both files somewhere safe (or commit them on a branch); after
pulling, put the real files back and commit them together with any
`android/` Gradle changes FlutterFire made. That replaces the
placeholder with the real config — no need to run configure again.

### 4. Run and seed the catalogue
```bash
flutter run
```

1. Register a new account (this creates the first Auth user + `users/{uid}` doc).
2. Open **Account** — it should say **"Firebase / Firestore (online)"**.
3. Tap **"Seed 347 products to Firestore"** once. This writes the full
   catalogue (at least 10 products per condition × category) into the
   `products` collection. It is safe to tap again; ids are stable.
4. Check Firebase Console → Firestore → Data: `products`, `users`,
   and after a checkout, `orders`.

## Data model

| Collection | Contents |
|---|---|
| `products/{id}` | Catalogue + seller listings. Fields include `condition` (New/Used/Refurbished/Recycled), `category`, `price`, `oldPrice`, `sellerName`, `sellerId`, `imageUrl`, `seeded` |
| `users/{uid}` | Profile (`name`, `email`) |
| `users/{uid}/wishlist/{productId}` | Saved products |
| `users/{uid}/cart/current` | `{ items: { productId: quantity } }` |
| `users/{uid}/following/{sellerName}` | Followed sellers |
| `orders/{orderId}` | Items, totals, delivery details, `paymentMethod`, `paymentStatus`, `paymentReference`, `userId` |
| Storage `listings/{uid}/{productId}.jpg` | Listing photos |

Browsing always honours **condition × category**: queries filter on both
fields, and the local fallback catalogue guarantees no empty section.

## Demo mode behaviour (no config yet)

- Login/Register create a local demo session (password never stored).
- Catalogue = built-in 347 products; cart/wishlist/orders/listings are
  stored with shared_preferences.
- Forgot Password explains it needs Firebase instead of pretending to
  send an email.
- Card payment runs in clearly-labelled **Test Mode**
  (see [PAYMENT_PAYMOB.md](PAYMENT_PAYMOB.md)).

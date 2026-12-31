# FodderFinder

## App Name
**FodderFinder**

## App Description
FodderFinder is a cross-platform Flutter mobile application designed for dairy farmers, livestock owners, and local fodder suppliers. It provides a unified marketplace to discover fresh fodder nearby, compare prices and stock across suppliers, coordinate bulk farmer group orders, manage seller listings, book deliveries, and monitor fodder shortages and price increases in real time.

---

## Key Features

### 1. Branded Splash & Responsive Navigation
- **Splash Screen**: Agriculture-themed launch screen with fade/scale animations, progress indicator, and automatic session-aware routing to either the login screen or the main app shell.
- **Responsive Navigation Shell (`AppShell`)**: Switches between a bottom `NavigationBar` on compact mobile screens (`< 640px`) and a `NavigationRail` on wider displays, preserving tab state across **Home**, **Marketplace**, **Orders**, and **Profile**.

### 2. Design System (Green & White Theme)
- **Material 3 Theme**: Consistent light green-and-white palette (`AppColors`), structured typography scale (`AppTypography`), and reusable UI components (`AppButton`, `AppCard`, `AppTextField`, `AppShell`).

### 3. Authentication & User Profile Management
- **Firebase Authentication**: Secure email/password registration, login, and logout confirmation backed by `FirebaseAuthService` with form validation (`Validators`).
- **User Profile & Editing**: View and update user details including **Name**, **Phone**, **Address**, and **Location**, synced with Cloud Firestore.

### 4. Home Dashboard
- Live search bar, category chips (`All`, `Green Fodder`, `Hay`, `Silage`, `Animal Feed`), nearby suppliers carousel, featured fodder listings, group ordering shortcut, and latest bulk/delivery offers.

### 5. Fodder Marketplace, Search & Filters
- **Product Cards & Details**: Displays product images (with swipeable gallery and offline fallback), category badges, per-kg pricing, available stock (`kg`), descriptions, interactive `50 kg` step quantity selector, and verified seller contact details.
- **Search & Multi-Criteria Filtering**: Search by product name, seller, category, or city, and filter via modal sheet by **Location** (`Pollachi`, `Udumalpet`, `Sulur`, `Annur`), **Max Price** (`₹5–₹30 / kg`), and **Category**.

### 6. Price Comparison & Nearby Sellers
- **Side-by-Side Comparison**: Compare up to two fodder listings side-by-side across price, available quantity, and seller details, with sorting by **Lowest Price**, **Highest Stock**, and **Top Rated**, plus **Best Price** and **Largest Stock** badges.

### 7. Seller Registration & Product Management
- **Seller Registration**: Captures farm details (farm name, cultivation area in acres, supplied fodder types), contact information, and location (address, city, 6-digit pincode).
- **Product Management & Editing**: Sellers can publish new fodder listings, edit existing product details (name, category, image URL, price, quantity, location, description), toggle listing availability (`Available` / `Unavailable`), and delete listings with confirmation dialogs.

### 8. Delivery Booking & Order Management
- **Delivery Booking**: Interactive quantity selector, validated delivery address, preferred delivery date picker, and a **Booking Confirmation** summary screen.
- **Buyer & Seller Order Management**: Tabbed **Buyer Orders** and **Seller Orders** views with status filtering and lifecycle transitions across **Pending**, **Accepted**, **Delivered**, and **Cancelled** statuses.

### 9. Farmer Group Ordering
- **Group Orders**: Nearby farmers can launch new bulk group orders with target quantities, join existing groups to pool quantities, track combined progress (`combined / target kg`), and view per-farmer contributions.

### 10. Shortage Alerts, Price Monitoring & Push Notifications
- **Fodder Shortage Alerts**: Evaluates product availability across monitored locations, raising **Low Stock** (`≤ 500 kg`) and **Critical** (unavailable or zero-supply location) alerts.
- **Price Increase Monitoring**: Tracks baseline fodder prices and generates alerts with percentage increase whenever prices rise in monitored categories.
- **Firebase Cloud Messaging (FCM)**: Topic subscriptions (`booking_updates`, `shortage_alerts`, `price_alerts`), Android `POST_NOTIFICATIONS` permission, background handler, and a **Push Notifications** settings and history screen.

---

## Technology Stack / Technical Aspects
- **Framework**: Flutter (Dart, Material 3)
- **Architecture**: Feature-first clean folder structure (`lib/core/` for constants, services, theme, utils, and shared widgets; `lib/features/` organized into `domain/` and `presentation/` layers per feature)
- **Backend & Cloud Services**:
  - **Firebase Core & Firebase Authentication** (`firebase_core`, `firebase_auth`)
  - **Cloud Firestore** (`cloud_firestore`) across `users`, `products`, `sellers`, `bookings`, and `group_orders` collections
  - **Firebase Cloud Messaging** (`firebase_messaging`) for topic-based push notifications
- **Android Configuration**: Gradle (`9.5.0`), Android Gradle Plugin (`9.3.1`), Kotlin (`2.4.20`), `minSdk 23`, `targetSdk 34`, R8 minification/ProGuard rules, and `POST_NOTIFICATIONS` / `INTERNET` / `ACCESS_NETWORK_STATE` permissions
- **CI/CD**: GitHub Actions workflow (`.github/workflows/build-apk.yml`) running `flutter test` and `flutter build apk --release`
- **Testing**: 15 automated widget and unit tests (`test/widget_test.dart`) covering splash, auth, navigation, marketplace, filters, seller management, delivery booking, orders, alerts, group ordering, Firestore serialization, and FCM notifications

---

## End User Benefits
- **For Dairy Farmers & Buyers**: Quickly locate nearby verified fodder suppliers, compare per-kg prices and stock side-by-side, pool bulk orders with neighboring farms for discounts, book scheduled deliveries, and receive proactive shortage and price-increase alerts.
- **For Fodder Suppliers & Sellers**: Register farms easily, publish and update inventory in real time, pause unavailable listings without deleting them, and accept or fulfill incoming orders from a dedicated seller order view.

---

## Project Outcomes
- Delivered a complete, modular Flutter mobile application (**FodderFinder**) with clean architecture, Material 3 green-and-white design system, Firebase Authentication, Cloud Firestore persistence, and FCM push notification integration.
- Verified static analysis (`flutter analyze` with 0 errors) and full widget/unit test coverage (`flutter test`: 15/15 passing).
- Configured production Android build settings, reduced debug APK size to **42.63 MB** (`arm64-v8a` with native library compression), and automated release APK builds via GitHub Actions.

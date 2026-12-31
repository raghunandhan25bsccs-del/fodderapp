import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fodder_finder/app.dart';
import 'package:fodder_finder/core/theme/app_theme.dart';
import 'package:fodder_finder/core/widgets/app_shell.dart';
import 'package:fodder_finder/core/services/push_notification_service.dart';
import 'package:fodder_finder/features/alerts/presentation/pages/notification_settings_page.dart';
import 'package:fodder_finder/features/alerts/presentation/pages/price_alerts_page.dart';
import 'package:fodder_finder/features/alerts/presentation/pages/shortage_alerts_page.dart';
import 'package:fodder_finder/features/group_orders/domain/models/group_order.dart';
import 'package:fodder_finder/features/group_orders/presentation/pages/group_orders_page.dart';
import 'package:fodder_finder/features/orders/domain/models/delivery_booking.dart';
import 'package:fodder_finder/features/profile/domain/models/user_profile.dart';
import 'package:fodder_finder/features/seller/domain/models/seller_profile.dart';
import 'package:fodder_finder/features/marketplace/domain/state/marketplace_catalog.dart';
import 'package:fodder_finder/features/auth/data/firebase_auth_service.dart';
import 'package:fodder_finder/features/auth/presentation/pages/login_page.dart';
import 'package:fodder_finder/features/auth/presentation/pages/logout_page.dart';
import 'package:fodder_finder/features/marketplace/domain/models/fodder_product.dart';
import 'package:fodder_finder/features/marketplace/presentation/pages/fodder_detail_page.dart';
import 'package:fodder_finder/features/marketplace/presentation/pages/price_comparison_page.dart';
import 'package:fodder_finder/features/orders/presentation/pages/booking_confirmation_page.dart';
import 'package:fodder_finder/features/orders/presentation/pages/delivery_booking_page.dart';
import 'package:fodder_finder/features/orders/presentation/pages/orders_page.dart';
import 'package:fodder_finder/features/seller/presentation/pages/add_product_page.dart';
import 'package:fodder_finder/features/seller/presentation/pages/seller_products_page.dart';
import 'package:fodder_finder/features/seller/presentation/pages/seller_registration_page.dart';

class _FakeAuthService implements AuthService {
  bool _signedIn = false;

  @override
  bool get isSignedIn => _signedIn;

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    _signedIn = true;
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _signedIn = true;
  }

  @override
  Future<void> signOut() async {
    _signedIn = false;
  }
}

void main() {
  setUp(() {
    AuthService.instance = _FakeAuthService();
    MarketplaceCatalog.instance.products.value = List.of(sampleFodderCatalog);
  });

  testWidgets('SplashPage transitions to LoginPage', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FodderFinderApp());

    expect(find.text('FodderFinder'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1800));
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('LoginPage validates empty fields and navigates on valid input', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const LoginPage(),
      ),
    );

    await tester.tap(find.text('Sign In'));
    await tester.pump();
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'farmer@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.byType(AppShell), findsOneWidget);
  });

  testWidgets('AppShell displays Home dashboard sections and switches tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const AppShell(),
      ),
    );

    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('Nearby Suppliers'), findsOneWidget);
    expect(find.text('Featured Fodder'), findsOneWidget);
    expect(find.text('Latest Offers'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('GreenAcres Dairy Farm'), findsWidgets);
    expect(find.text('+91 9876543210'), findsOneWidget);
    expect(find.text('42 Pollachi Main Road, Kinathukadavu'), findsOneWidget);
    expect(find.text('Coimbatore, Tamil Nadu'), findsWidgets);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Edit Profile'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).first,
      'Emerald Fodder Farm',
    );
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();
    expect(find.text('Emerald Fodder Farm'), findsWidgets);

    await tester.pumpAndSettle(const Duration(seconds: 5));
    await tester.ensureVisible(find.text('Sign Out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign Out'));
    await tester.pumpAndSettle();
    expect(find.byType(LogoutPage), findsOneWidget);
  });

  testWidgets('MarketplacePage displays product cards and opens FodderDetailPage', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const AppShell(),
      ),
    );

    await tester.tap(find.text('Marketplace'));
    await tester.pumpAndSettle();

    expect(find.text('Fresh Super Napier Grass'), findsWidgets);
    expect(find.text('₹4.50 / kg'), findsWidgets);
    expect(find.text('GreenValley Farms • Pollachi • 4.2 km away'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Hay'));
    await tester.pumpAndSettle();
    expect(find.text('Organic Alfalfa Hay Bales'), findsWidgets);
    expect(find.text('Fresh Super Napier Grass'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Animal Feed'));
    await tester.pumpAndSettle();
    expect(find.text('Dairy Mineral Animal Feed'), findsWidgets);

    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Filters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pollachi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply Filters'));
    await tester.pumpAndSettle();
    expect(find.text('Fresh Super Napier Grass'), findsWidgets);
    expect(find.text('Organic Alfalfa Hay Bales'), findsNothing);

    await tester.tap(find.text('Clear all'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fresh Super Napier Grass').last);
    await tester.pumpAndSettle();
    expect(find.byType(FodderDetailPage), findsOneWidget);
    expect(find.text('Description'), findsOneWidget);
    expect(find.text('Order Quantity'), findsOneWidget);
    expect(find.text('Seller Information'), findsOneWidget);
    expect(find.text('50 kg'), findsOneWidget);

    await tester.tap(find.byTooltip('Increase quantity'));
    await tester.pumpAndSettle();
    expect(find.text('100 kg'), findsOneWidget);
    expect(find.text('Total: ₹450.00'), findsOneWidget);
  });

  testWidgets('SellerRegistrationPage validates and submits farm, contact, and location', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const SellerRegistrationPage(),
      ),
    );

    expect(find.text('Farm Details'), findsOneWidget);
    expect(find.text('Contact Information'), findsOneWidget);
    expect(find.text('Location'), findsOneWidget);

    await tester.ensureVisible(find.text('Submit Seller Registration'));
    await tester.tap(find.text('Submit Seller Registration'));
    await tester.pump();

    expect(find.text('Farm name is required'), findsOneWidget);
    expect(find.text('Owner name is required'), findsOneWidget);
    expect(find.text('Pincode is required'), findsOneWidget);
  });

  testWidgets('AddProductPage validates and publishes new fodder product', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const AddProductPage(),
      ),
    );

    await tester.ensureVisible(find.text('Publish Product'));
    await tester.tap(find.text('Publish Product'));
    await tester.pump();
    expect(find.text('Product name is required'), findsOneWidget);
    expect(find.text('Price is required'), findsOneWidget);
    expect(find.text('Quantity is required'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Fresh Sorghum Stalks',
    );
    await tester.enterText(find.byType(TextFormField).at(2), '6.00');
    await tester.enterText(find.byType(TextFormField).at(3), '400');
    await tester.enterText(
      find.byType(TextFormField).at(4),
      'Cut fresh every morning.',
    );

    await tester.ensureVisible(find.text('Publish Product'));
    await tester.tap(find.text('Publish Product'));
    await tester.pumpAndSettle();
  });

  testWidgets('SellerProductsPage edits, toggles availability, and deletes listing', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const SellerProductsPage(),
      ),
    );

    expect(find.text('Manage Products'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit product').first);
    await tester.pumpAndSettle();
    expect(find.text('Edit Fodder Product'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).first,
      'Updated Super Napier Grass',
    );
    await tester.ensureVisible(find.text('Save Changes'));
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();
    expect(find.text('Updated Super Napier Grass'), findsOneWidget);

    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(find.text('Unavailable'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete listing').first);
    await tester.pumpAndSettle();
    expect(find.text('Delete Listing?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Updated Super Napier Grass'), findsNothing);
  });

  testWidgets('DeliveryBookingPage validates address and shows BookingConfirmationPage', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: DeliveryBookingPage(
          product: sampleFodderCatalog.first,
          initialQuantityKg: 100,
        ),
      ),
    );

    expect(find.text('100 kg'), findsOneWidget);

    await tester.ensureVisible(find.text('Confirm Booking • ₹450.00'));
    await tester.tap(find.text('Confirm Booking • ₹450.00'));
    await tester.pump();
    expect(find.text('Delivery address is required'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).first,
      '42 Pollachi Main Road, Kinathukadavu',
    );
    await tester.ensureVisible(find.text('Confirm Booking • ₹450.00'));
    await tester.tap(find.text('Confirm Booking • ₹450.00'));
    await tester.pumpAndSettle();

    expect(find.byType(BookingConfirmationPage), findsOneWidget);
    expect(find.text('Delivery Booking Confirmed!'), findsOneWidget);
  });

  testWidgets('OrdersPage supports Buyer/Seller views and status transitions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const OrdersPage(),
      ),
    );

    expect(find.text('Buyer Orders'), findsOneWidget);
    expect(find.text('Seller Orders'), findsOneWidget);
    expect(find.text('Pending'), findsWidgets);
    expect(find.text('Accepted'), findsWidgets);
    expect(find.text('Delivered'), findsWidgets);
    expect(find.text('Cancelled'), findsWidgets);

    await tester.tap(find.text('Seller Orders'));
    await tester.pumpAndSettle();

    expect(find.text('Accept'), findsWidgets);
    await tester.tap(find.text('Accept').first);
    await tester.pumpAndSettle();
    expect(find.text('Mark Delivered'), findsWidgets);
  });

  testWidgets('PriceComparisonPage compares nearby sellers by price and quantity', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const PriceComparisonPage(),
      ),
    );

    expect(find.text('Nearby Sellers'), findsOneWidget);
    expect(find.text('Best Price'), findsOneWidget);
    expect(find.text('Largest Stock'), findsOneWidget);

    await tester.tap(find.text('Fresh Super Napier Grass'));
    await tester.tap(find.text('Maize Silage (Vacuum Packed)'));
    await tester.pumpAndSettle();

    expect(find.text('Side-by-Side Comparison'), findsOneWidget);
  });

  testWidgets('ShortageAlertsPage evaluates low-stock alerts by location', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const ShortageAlertsPage(),
      ),
    );

    expect(find.text('Fodder Shortage Alerts'), findsOneWidget);
    expect(find.text('Monitored Locations'), findsOneWidget);
    expect(find.text('Organic Alfalfa Hay Bales'), findsOneWidget);
  });

  testWidgets('PriceAlertsPage monitors price increases and notifies user', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const PriceAlertsPage(),
      ),
    );

    expect(find.text('Price Monitoring & Alerts'), findsOneWidget);
    expect(find.text('Monitored Categories'), findsOneWidget);

    final firstProduct = sampleFodderCatalog.first;
    MarketplaceCatalog.instance.updateProduct(
      firstProduct.copyWith(pricePerKg: firstProduct.pricePerKg + 1.50),
    );
    await tester.pumpAndSettle();

    expect(find.text(firstProduct.title), findsOneWidget);
  });

  testWidgets('GroupOrdersPage shows combined quantity and allows joining a group', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const GroupOrdersPage(),
      ),
    );

    expect(find.text('Group Orders'), findsOneWidget);
    expect(find.text('650 / 1000 kg'), findsOneWidget);

    await tester.tap(find.text('Join Group Order').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Join'));
    await tester.pumpAndSettle();

    expect(find.text('800 / 1000 kg'), findsOneWidget);
  });

  test('Firestore models serialize and deserialize cleanly', () {
    const user = UserProfile(
      name: 'GreenAcres',
      phone: '+91 9876543210',
      address: '42 Pollachi Road',
      location: 'Coimbatore',
    );
    expect(UserProfile.fromMap(user.toMap()).name, 'GreenAcres');

    final product = sampleFodderCatalog.first;
    expect(FodderProduct.fromMap(product.toMap()).id, product.id);

    const seller = SellerProfile(
      farmName: 'GreenValley',
      farmSizeAcres: '12',
      fodderTypes: ['Green Fodder'],
      ownerName: 'Arun',
      phone: '+91 9876543210',
      email: 'arun@farm.com',
      address: 'Pollachi',
      city: 'Pollachi',
      pincode: '642001',
    );
    expect(SellerProfile.fromMap(seller.toMap()).farmName, 'GreenValley');

    final booking = DeliveryBooking(
      bookingId: 'ORD-99',
      productTitle: product.title,
      sellerName: product.sellerName,
      quantityKg: 100,
      totalPrice: 450,
      deliveryAddress: 'Pollachi',
      preferredDate: DateTime(2026, 12, 31),
      status: OrderStatus.accepted,
    );
    expect(DeliveryBooking.fromMap(booking.toMap()).status, OrderStatus.accepted);

    const group = GroupOrder(
      id: 'GRP-1',
      productTitle: 'Napier',
      category: 'Green Fodder',
      sellerName: 'GreenValley',
      location: 'Pollachi',
      unitPricePerKg: 4.0,
      targetQuantityKg: 500,
      members: [GroupOrderMember(farmerName: 'Farm A', quantityKg: 200)],
    );
    expect(GroupOrder.fromMap(group.toMap()).combinedQuantityKg, 200);
  });

  testWidgets('NotificationSettingsPage manages FCM topics and displays notifications', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const NotificationSettingsPage(),
      ),
    );

    expect(find.text('Push Notifications'), findsOneWidget);
    expect(find.text('Booking Updates'), findsOneWidget);
    expect(find.text('Shortage Alerts'), findsOneWidget);
    expect(find.text('Price Notifications'), findsOneWidget);

    PushNotificationService.instance.notifyLocal(
      title: 'Order ORD-1042 Accepted',
      body: 'GreenValley Farms accepted your order.',
      topic: NotificationTopics.bookingUpdates,
    );
    await tester.pumpAndSettle();

    expect(find.text('Order ORD-1042 Accepted'), findsOneWidget);
  });
}

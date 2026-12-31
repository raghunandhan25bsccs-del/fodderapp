import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../alerts/domain/models/price_alert.dart';
import '../../../alerts/domain/models/shortage_alert.dart';
import '../../../alerts/presentation/pages/price_alerts_page.dart';
import '../../../alerts/presentation/pages/shortage_alerts_page.dart';
import '../../../group_orders/presentation/pages/group_orders_page.dart';
import '../../../marketplace/domain/models/fodder_product.dart';
import '../../../marketplace/domain/state/marketplace_catalog.dart';
import '../../../marketplace/presentation/pages/price_comparison_page.dart';

/// Home dashboard featuring search, categories, nearby suppliers,
/// featured fodder, and latest offers.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _searchQuery = '';

  static const List<String> _categories = [
    'All',
    'Green Fodder',
    'Hay',
    'Silage',
    'Animal Feed',
  ];

  static const List<_NearbySupplier> _nearbySuppliers = [
    _NearbySupplier(
      name: 'GreenValley Farms',
      distance: '4.2 km',
      rating: '4.8',
      specialty: 'Napier & Maize',
    ),
    _NearbySupplier(
      name: 'Sunrise Agro',
      distance: '6.8 km',
      rating: '4.7',
      specialty: 'Alfalfa & Hay',
    ),
    _NearbySupplier(
      name: 'Kaveri Fodder Co.',
      distance: '9.1 km',
      rating: '4.9',
      specialty: 'Packed Silage',
    ),
  ];

  static const List<_FeaturedFodder> _featuredFodder = [
    _FeaturedFodder(
      title: 'Fresh Super Napier Grass',
      category: 'Green Fodder',
      supplier: 'GreenValley Farms',
      price: '₹4.50 / kg',
      stock: '1,200 kg ready',
    ),
    _FeaturedFodder(
      title: 'Organic Alfalfa Hay Bales',
      category: 'Hay',
      supplier: 'Sunrise Agro',
      price: '₹18.00 / kg',
      stock: '450 kg ready',
    ),
    _FeaturedFodder(
      title: 'Maize Silage (Vacuum Packed)',
      category: 'Silage',
      supplier: 'Kaveri Fodder Co.',
      price: '₹7.20 / kg',
      stock: '900 kg ready',
    ),
    _FeaturedFodder(
      title: 'Dairy Mineral Animal Feed',
      category: 'Animal Feed',
      supplier: 'Cauvery Feeds',
      price: '₹26.00 / kg',
      stock: '300 kg ready',
    ),
  ];

  static const List<_OfferItem> _latestOffers = [
    _OfferItem(
      badge: '15% OFF',
      title: 'Bulk Green Napier Order',
      subtitle: 'Save 15% on orders above 500 kg this week.',
    ),
    _OfferItem(
      badge: 'FREE DELIVERY',
      title: 'First Silage Delivery',
      subtitle: 'Zero transport fee within 15 km on your first order.',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_FeaturedFodder> get _filteredFodder {
    final query = _searchQuery.trim().toLowerCase();
    return _featuredFodder.where((item) {
      final matchesCategory =
          _selectedCategory == 'All' || item.category == _selectedCategory;
      final matchesQuery = query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.supplier.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final visibleFodder = _filteredFodder;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppConstants.appName),
            Text(
              'Coimbatore • 15 km radius',
              style: AppTypography.bodySmall,
            ),
          ],
        ),
        actions: [
          ValueListenableBuilder<List<PriceAlert>>(
            valueListenable: PriceMonitorStore.instance.alerts,
            builder: (context, priceAlerts, _) {
              return IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const PriceAlertsPage(),
                    ),
                  );
                },
                icon: Badge(
                  isLabelVisible: priceAlerts.isNotEmpty,
                  label: Text('${priceAlerts.length}'),
                  backgroundColor: AppColors.warning,
                  child: const Icon(Icons.trending_up_rounded),
                ),
                tooltip: 'Price Alerts',
              );
            },
          ),
          ValueListenableBuilder<List<FodderProduct>>(
            valueListenable: MarketplaceCatalog.instance.products,
            builder: (context, products, _) {
              final alertCount = ShortageAlertEvaluator.evaluate(
                products,
                selectedLocations: const {},
              ).length;
              return IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ShortageAlertsPage(),
                    ),
                  );
                },
                icon: Badge(
                  isLabelVisible: alertCount > 0,
                  label: Text('$alertCount'),
                  backgroundColor: AppColors.warning,
                  child: const Icon(Icons.notifications_none_rounded),
                ),
                tooltip: 'Shortage Alerts',
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Find fresh fodder nearby',
                style: AppTypography.headlineMedium,
              ),
              const SizedBox(height: 6),
              const Text(
                'Browse verified local suppliers, compare stock, and claim farm offers.',
                style: AppTypography.bodyMedium,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _searchController,
                hintText: 'Search Napier, Alfalfa, Silage, or farm...',
                prefixIcon: Icons.search_rounded,
                onChanged: (value) => setState(() => _searchQuery = value),
              ),
              const SizedBox(height: AppConstants.sectionSpacing),
              const _SectionHeader(title: 'Categories'),
              const SizedBox(height: AppConstants.itemSpacing),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    final isSelected = category == _selectedCategory;
                    return ChoiceChip(
                      label: Text(category),
                      selected: isSelected,
                      onSelected: (_) {
                        setState(() => _selectedCategory = category);
                      },
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.surface,
                      side: BorderSide(
                        color: isSelected ? AppColors.primary : AppColors.border,
                      ),
                      labelStyle: AppTypography.bodyMedium.copyWith(
                        color: isSelected
                            ? AppColors.textOnPrimary
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      showCheckmark: false,
                    );
                  },
                ),
              ),
              const SizedBox(height: AppConstants.sectionSpacing),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const _SectionHeader(title: 'Nearby Suppliers'),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const PriceComparisonPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.compare_arrows_rounded, size: 18),
                    label: const Text('Compare Prices'),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.itemSpacing),
              SizedBox(
                height: 132,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _nearbySuppliers.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final supplier = _nearbySuppliers[index];
                    return SizedBox(
                      width: 210,
                      child: AppCard(
                        onTap: () {},
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryLight,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.storefront_rounded,
                                    color: AppColors.primary,
                                    size: 18,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceVariant,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '★ ${supplier.rating}',
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.primaryDark,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  supplier.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.titleMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${supplier.distance} • ${supplier.specialty}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppConstants.sectionSpacing),
              const _SectionHeader(title: 'Featured Fodder'),
              const SizedBox(height: AppConstants.itemSpacing),
              if (visibleFodder.isEmpty)
                const AppCard(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        'No matching fodder listings found.',
                        style: AppTypography.bodyMedium,
                      ),
                    ),
                  ),
                )
              else
                ...visibleFodder.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(
                      bottom: AppConstants.itemSpacing,
                    ),
                    child: AppCard(
                      onTap: () {},
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.eco_rounded,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: AppTypography.titleMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${item.supplier} • ${item.stock}',
                                  style: AppTypography.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            item.price,
                            style: AppTypography.titleMedium.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              AppCard(
                backgroundColor: AppColors.primaryLight,
                borderColor: AppColors.primary.withValues(alpha: 0.25),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const GroupOrdersPage(),
                    ),
                  );
                },
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.groups_rounded,
                        color: AppColors.textOnPrimary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Farmer Group Orders',
                            style: AppTypography.titleMedium,
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Pool quantities with nearby farms for bulk discounts',
                            style: AppTypography.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.primaryDark,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const _SectionHeader(title: 'Latest Offers'),
              const SizedBox(height: AppConstants.itemSpacing),
              ..._latestOffers.map(
                (offer) => Padding(
                  padding: const EdgeInsets.only(
                    bottom: AppConstants.itemSpacing,
                  ),
                  child: AppCard(
                    backgroundColor: AppColors.primaryLight,
                    borderColor: AppColors.primary.withValues(alpha: 0.25),
                    onTap: () {},
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            offer.badge,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textOnPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(offer.title, style: AppTypography.titleMedium),
                        const SizedBox(height: 4),
                        Text(offer.subtitle, style: AppTypography.bodyMedium),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(title, style: AppTypography.titleLarge);
  }
}

class _NearbySupplier {
  const _NearbySupplier({
    required this.name,
    required this.distance,
    required this.rating,
    required this.specialty,
  });

  final String name;
  final String distance;
  final String rating;
  final String specialty;
}

class _FeaturedFodder {
  const _FeaturedFodder({
    required this.title,
    required this.category,
    required this.supplier,
    required this.price,
    required this.stock,
  });

  final String title;
  final String category;
  final String supplier;
  final String price;
  final String stock;
}

class _OfferItem {
  const _OfferItem({
    required this.badge,
    required this.title,
    required this.subtitle,
  });

  final String badge;
  final String title;
  final String subtitle;
}

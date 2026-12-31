import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/models/fodder_product.dart';

/// Immutable filter state for [MarketplacePage].
class MarketplaceFilterOptions {
  const MarketplaceFilterOptions({
    this.category = FodderCategories.all,
    this.location = FodderLocations.all,
    this.maxPrice = defaultMaxPrice,
  });

  static const double minPrice = 5.0;
  static const double defaultMaxPrice = 30.0;

  final String category;
  final String location;
  final double maxPrice;

  bool get hasActiveFilters =>
      category != FodderCategories.all ||
      location != FodderLocations.all ||
      maxPrice < defaultMaxPrice;

  MarketplaceFilterOptions copyWith({
    String? category,
    String? location,
    double? maxPrice,
  }) {
    return MarketplaceFilterOptions(
      category: category ?? this.category,
      location: location ?? this.location,
      maxPrice: maxPrice ?? this.maxPrice,
    );
  }
}

/// Modal bottom sheet allowing users to filter fodder by location, max price, and category.
class MarketplaceFilterSheet extends StatefulWidget {
  const MarketplaceFilterSheet({
    super.key,
    required this.initialFilters,
  });

  final MarketplaceFilterOptions initialFilters;

  @override
  State<MarketplaceFilterSheet> createState() => _MarketplaceFilterSheetState();
}

class _MarketplaceFilterSheetState extends State<MarketplaceFilterSheet> {
  late String _category;
  late String _location;
  late double _maxPrice;

  @override
  void initState() {
    super.initState();
    _category = widget.initialFilters.category;
    _location = widget.initialFilters.location;
    _maxPrice = widget.initialFilters.maxPrice;
  }

  void _reset() {
    setState(() {
      _category = FodderCategories.all;
      _location = FodderLocations.all;
      _maxPrice = MarketplaceFilterOptions.defaultMaxPrice;
    });
  }

  void _apply() {
    Navigator.of(context).pop(
      MarketplaceFilterOptions(
        category: _category,
        location: _location,
        maxPrice: _maxPrice,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.pagePadding),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Filter Fodder', style: AppTypography.titleLarge),
                  TextButton(
                    onPressed: _reset,
                    child: const Text('Reset'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text('Location', style: AppTypography.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: FodderLocations.values.map((loc) {
                  final selected = loc == _location;
                  return ChoiceChip(
                    label: Text(loc),
                    selected: selected,
                    onSelected: (_) => setState(() => _location = loc),
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.surface,
                    side: BorderSide(
                      color: selected ? AppColors.primary : AppColors.border,
                    ),
                    labelStyle: AppTypography.bodyMedium.copyWith(
                      color: selected
                          ? AppColors.textOnPrimary
                          : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    showCheckmark: false,
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Max Price', style: AppTypography.titleMedium),
                  Text(
                    'Up to ₹${_maxPrice.toStringAsFixed(0)} / kg',
                    style: AppTypography.titleMedium.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              Slider(
                value: _maxPrice,
                min: MarketplaceFilterOptions.minPrice,
                max: MarketplaceFilterOptions.defaultMaxPrice,
                divisions: 25,
                activeColor: AppColors.primary,
                inactiveColor: AppColors.primaryLight,
                onChanged: (value) => setState(() => _maxPrice = value),
              ),
              const SizedBox(height: 12),
              const Text('Category', style: AppTypography.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: FodderCategories.values.map((cat) {
                  final selected = cat == _category;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: selected,
                    onSelected: (_) => setState(() => _category = cat),
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.surface,
                    side: BorderSide(
                      color: selected ? AppColors.primary : AppColors.border,
                    ),
                    labelStyle: AppTypography.bodyMedium.copyWith(
                      color: selected
                          ? AppColors.textOnPrimary
                          : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    showCheckmark: false,
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              AppButton(
                label: 'Apply Filters',
                onPressed: _apply,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../marketplace/domain/models/fodder_product.dart';
import '../../../marketplace/domain/state/marketplace_catalog.dart';

/// Screen allowing sellers to add a new fodder product or edit an existing one
/// (information, price, quantity, availability, location, and description).
class AddProductPage extends StatefulWidget {
  const AddProductPage({
    super.key,
    this.existingProduct,
    this.sellerName = 'GreenAcres Dairy Farm',
    this.sellerPhone = '+91 98765 43210',
    this.defaultCity = FodderLocations.pollachi,
  });

  final FodderProduct? existingProduct;
  final String sellerName;
  final String sellerPhone;
  final String defaultCity;

  bool get isEditing => existingProduct != null;

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _imageUrlController;
  late final TextEditingController _priceController;
  late final TextEditingController _quantityController;
  late final TextEditingController _descriptionController;

  late String _selectedCategory;
  late String _selectedCity;
  late bool _isAvailable;

  static const List<String> _categories = [
    FodderCategories.greenFodder,
    FodderCategories.hay,
    FodderCategories.silage,
    FodderCategories.animalFeed,
  ];

  static const List<String> _cities = [
    FodderLocations.pollachi,
    FodderLocations.udumalpet,
    FodderLocations.sulur,
    FodderLocations.annur,
  ];

  @override
  void initState() {
    super.initState();
    final existing = widget.existingProduct;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _imageUrlController = TextEditingController(
      text: existing?.imageUrl ??
          'https://images.unsplash.com/photo-1500382017468-9049fed747ef?w=800',
    );
    _priceController = TextEditingController(
      text: existing != null ? existing.pricePerKg.toStringAsFixed(2) : '',
    );
    _quantityController = TextEditingController(
      text: existing != null ? existing.availableKg.toString() : '',
    );
    _descriptionController = TextEditingController(
      text: existing?.description ?? '',
    );
    _selectedCategory = existing?.category ?? FodderCategories.greenFodder;
    _selectedCity = existing?.city ?? widget.defaultCity;
    _isAvailable = existing?.isAvailable ?? true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _imageUrlController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String? _validatePrice(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Price is required';
    }
    final parsed = double.tryParse(value.trim());
    if (parsed == null || parsed <= 0) {
      return 'Enter a valid price greater than 0';
    }
    return null;
  }

  String? _validateQuantity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Quantity is required';
    }
    final parsed = int.tryParse(value.trim());
    if (parsed == null || parsed <= 0) {
      return 'Enter a valid quantity in kg';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final existing = widget.existingProduct;
    if (existing != null) {
      final updated = existing.copyWith(
        title: _titleController.text.trim(),
        category: _selectedCategory,
        pricePerKg: double.parse(_priceController.text.trim()),
        availableKg: int.parse(_quantityController.text.trim()),
        imageUrl: _imageUrlController.text.trim(),
        galleryImages: [_imageUrlController.text.trim()],
        description: _descriptionController.text.trim(),
        city: _selectedCity,
        sellerLocation: '$_selectedCity • Local Farm',
        isAvailable: _isAvailable,
      );
      MarketplaceCatalog.instance.updateProduct(updated);
      Navigator.of(context).pop(updated);
      return;
    }

    final product = FodderProduct(
      id: 'ff-${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim(),
      category: _selectedCategory,
      pricePerKg: double.parse(_priceController.text.trim()),
      availableKg: int.parse(_quantityController.text.trim()),
      imageUrl: _imageUrlController.text.trim(),
      galleryImages: [_imageUrlController.text.trim()],
      description: _descriptionController.text.trim(),
      sellerName: widget.sellerName,
      city: _selectedCity,
      sellerLocation: '$_selectedCity • Local Farm',
      sellerPhone: widget.sellerPhone,
      sellerRating: 5.0,
      isAvailable: _isAvailable,
    );

    MarketplaceCatalog.instance.addProduct(product);
    Navigator.of(context).pop(product);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? 'Edit Fodder Product' : 'Add Fodder Product',
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.pagePadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppTextField(
                        controller: _titleController,
                        label: 'Product Name',
                        hintText: 'e.g. Fresh CO-4 Napier Grass',
                        prefixIcon: Icons.eco_rounded,
                        textInputAction: TextInputAction.next,
                        validator: (v) => Validators.requiredField(
                          v,
                          fieldName: 'Product name',
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Category',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _categories.map((cat) {
                          final selected = cat == _selectedCategory;
                          return ChoiceChip(
                            label: Text(cat),
                            selected: selected,
                            onSelected: (_) =>
                                setState(() => _selectedCategory = cat),
                            selectedColor: AppColors.primary,
                            backgroundColor: AppColors.surface,
                            side: BorderSide(
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.border,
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
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _imageUrlController,
                        label: 'Product Image URL',
                        hintText: 'https://...',
                        prefixIcon: Icons.image_outlined,
                        keyboardType: TextInputType.url,
                        textInputAction: TextInputAction.next,
                        validator: (v) => Validators.requiredField(
                          v,
                          fieldName: 'Image URL',
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              controller: _priceController,
                              label: 'Price (₹ / kg)',
                              hintText: 'e.g. 5.50',
                              prefixIcon: Icons.currency_rupee_rounded,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              textInputAction: TextInputAction.next,
                              validator: _validatePrice,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AppTextField(
                              controller: _quantityController,
                              label: 'Quantity (kg)',
                              hintText: 'e.g. 500',
                              prefixIcon: Icons.scale_outlined,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              validator: _validateQuantity,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Location',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _cities.map((city) {
                          final selected = city == _selectedCity;
                          return ChoiceChip(
                            label: Text(city),
                            selected: selected,
                            onSelected: (_) =>
                                setState(() => _selectedCity = city),
                            selectedColor: AppColors.primary,
                            backgroundColor: AppColors.surface,
                            side: BorderSide(
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.border,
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
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _descriptionController,
                        label: 'Description',
                        hintText:
                            'Describe harvest freshness, moisture, and packaging...',
                        prefixIcon: Icons.description_outlined,
                        maxLines: 3,
                        textInputAction: TextInputAction.done,
                        validator: (v) => Validators.requiredField(
                          v,
                          fieldName: 'Description',
                        ),
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Available for orders',
                          style: AppTypography.titleMedium,
                        ),
                        subtitle: const Text(
                          'Toggle off to pause orders without deleting the listing',
                          style: AppTypography.bodySmall,
                        ),
                        value: _isAvailable,
                        activeThumbColor: AppColors.primary,
                        onChanged: (value) =>
                            setState(() => _isAvailable = value),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.sectionSpacing),
                AppButton(
                  label: widget.isEditing ? 'Save Changes' : 'Publish Product',
                  icon: widget.isEditing
                      ? Icons.check_rounded
                      : Icons.add_business_rounded,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

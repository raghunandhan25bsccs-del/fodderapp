import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../marketplace/domain/models/fodder_product.dart';
import '../../domain/models/seller_profile.dart';

/// Seller registration screen capturing farm details, contact information, and location.
class SellerRegistrationPage extends StatefulWidget {
  const SellerRegistrationPage({super.key});

  @override
  State<SellerRegistrationPage> createState() => _SellerRegistrationPageState();
}

class _SellerRegistrationPageState extends State<SellerRegistrationPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Farm details
  final TextEditingController _farmNameController = TextEditingController();
  final TextEditingController _farmSizeController = TextEditingController();
  final Set<String> _selectedFodderTypes = {FodderCategories.greenFodder};

  // Contact information
  final TextEditingController _ownerNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  // Location
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();

  bool _showCategoryError = false;

  static const List<String> _availableFodderTypes = [
    FodderCategories.greenFodder,
    FodderCategories.hay,
    FodderCategories.silage,
    FodderCategories.animalFeed,
  ];

  @override
  void dispose() {
    _farmNameController.dispose();
    _farmSizeController.dispose();
    _ownerNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  String? _validatePincode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Pincode is required';
    }
    if (!RegExp(r'^[0-9]{6}$').hasMatch(value.trim())) {
      return 'Enter a valid 6-digit pincode';
    }
    return null;
  }

  void _submit() {
    final isFormValid = _formKey.currentState!.validate();
    final hasFodderType = _selectedFodderTypes.isNotEmpty;

    setState(() => _showCategoryError = !hasFodderType);
    if (!isFormValid || !hasFodderType) return;

    final seller = SellerProfile(
      farmName: _farmNameController.text.trim(),
      farmSizeAcres: _farmSizeController.text.trim(),
      fodderTypes: _selectedFodderTypes.toList(),
      ownerName: _ownerNameController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      address: _addressController.text.trim(),
      city: _cityController.text.trim(),
      pincode: _pincodeController.text.trim(),
    );

    Navigator.of(context).pop(seller);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Seller Registration'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.pagePadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Register your farm',
                  style: AppTypography.headlineMedium,
                ),
                const SizedBox(height: 6),
                const Text(
                  'List your fodder harvests and connect directly with nearby dairy farmers.',
                  style: AppTypography.bodyMedium,
                ),
                const SizedBox(height: AppConstants.sectionSpacing),
                const Text('Farm Details', style: AppTypography.titleLarge),
                const SizedBox(height: AppConstants.itemSpacing),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppTextField(
                        controller: _farmNameController,
                        label: 'Farm Name',
                        hintText: 'e.g. GreenValley Farms',
                        prefixIcon: Icons.agriculture_rounded,
                        textInputAction: TextInputAction.next,
                        validator: (v) => Validators.requiredField(
                          v,
                          fieldName: 'Farm name',
                        ),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _farmSizeController,
                        label: 'Cultivation Area (Acres)',
                        hintText: 'e.g. 12',
                        prefixIcon: Icons.landscape_outlined,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        validator: (v) => Validators.requiredField(
                          v,
                          fieldName: 'Cultivation area',
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Fodder Types Supplied',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _availableFodderTypes.map((type) {
                          final selected = _selectedFodderTypes.contains(type);
                          return FilterChip(
                            label: Text(type),
                            selected: selected,
                            onSelected: (value) {
                              setState(() {
                                if (value) {
                                  _selectedFodderTypes.add(type);
                                } else {
                                  _selectedFodderTypes.remove(type);
                                }
                                _showCategoryError =
                                    _selectedFodderTypes.isEmpty;
                              });
                            },
                            selectedColor: AppColors.primaryLight,
                            checkmarkColor: AppColors.primaryDark,
                            backgroundColor: AppColors.surface,
                            side: BorderSide(
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.border,
                            ),
                            labelStyle: AppTypography.bodyMedium.copyWith(
                              color: selected
                                  ? AppColors.primaryDark
                                  : AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          );
                        }).toList(),
                      ),
                      if (_showCategoryError) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Select at least one fodder type',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.sectionSpacing),
                const Text(
                  'Contact Information',
                  style: AppTypography.titleLarge,
                ),
                const SizedBox(height: AppConstants.itemSpacing),
                AppCard(
                  child: Column(
                    children: [
                      AppTextField(
                        controller: _ownerNameController,
                        label: 'Owner / Contact Name',
                        hintText: 'Full name',
                        prefixIcon: Icons.person_outline_rounded,
                        textInputAction: TextInputAction.next,
                        validator: (v) => Validators.requiredField(
                          v,
                          fieldName: 'Owner name',
                        ),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _phoneController,
                        label: 'Phone Number',
                        hintText: '+91 9876543210',
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        validator: Validators.phone,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _emailController,
                        label: 'Email Address',
                        hintText: 'seller@farm.com',
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: Validators.email,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.sectionSpacing),
                const Text('Location', style: AppTypography.titleLarge),
                const SizedBox(height: AppConstants.itemSpacing),
                AppCard(
                  child: Column(
                    children: [
                      AppTextField(
                        controller: _addressController,
                        label: 'Farm Address',
                        hintText: 'Survey no., street, or village',
                        prefixIcon: Icons.home_outlined,
                        maxLines: 2,
                        textInputAction: TextInputAction.next,
                        validator: (v) => Validators.requiredField(
                          v,
                          fieldName: 'Farm address',
                        ),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _cityController,
                        label: 'City / Taluk',
                        hintText: 'e.g. Pollachi',
                        prefixIcon: Icons.location_city_outlined,
                        textInputAction: TextInputAction.next,
                        validator: (v) => Validators.requiredField(
                          v,
                          fieldName: 'City',
                        ),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _pincodeController,
                        label: 'Pincode',
                        hintText: '642001',
                        prefixIcon: Icons.pin_drop_outlined,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        validator: _validatePincode,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.sectionSpacing),
                AppButton(
                  label: 'Submit Seller Registration',
                  icon: Icons.verified_outlined,
                  onPressed: _submit,
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

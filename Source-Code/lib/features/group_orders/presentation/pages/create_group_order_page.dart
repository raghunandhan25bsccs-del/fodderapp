import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../marketplace/domain/models/fodder_product.dart';
import '../../../marketplace/domain/state/marketplace_catalog.dart';
import '../../domain/models/group_order.dart';
import '../../domain/state/group_orders_store.dart';

/// Screen for creating a new nearby farmer group order.
class CreateGroupOrderPage extends StatefulWidget {
  const CreateGroupOrderPage({super.key});

  @override
  State<CreateGroupOrderPage> createState() => _CreateGroupOrderPageState();
}

class _CreateGroupOrderPageState extends State<CreateGroupOrderPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _farmerController = TextEditingController(
    text: 'GreenAcres Dairy Farm',
  );
  final TextEditingController _contributionController = TextEditingController(
    text: '250',
  );
  final TextEditingController _targetController = TextEditingController(
    text: '1000',
  );

  late FodderProduct _selectedProduct;
  String _selectedLocation = FodderLocations.pollachi;

  static const List<String> _locations = [
    FodderLocations.pollachi,
    FodderLocations.udumalpet,
    FodderLocations.sulur,
    FodderLocations.annur,
  ];

  @override
  void initState() {
    super.initState();
    final currentProducts = MarketplaceCatalog.instance.products.value;
    _selectedProduct = currentProducts.isNotEmpty
        ? currentProducts.first
        : sampleFodderCatalog.first;
  }

  @override
  void dispose() {
    _farmerController.dispose();
    _contributionController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  String? _validatePositiveInt(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    final parsed = int.tryParse(value.trim());
    if (parsed == null || parsed <= 0) {
      return 'Enter a valid quantity in kg';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final contribution = int.parse(_contributionController.text.trim());
    final target = int.parse(_targetController.text.trim());
    final id = 'GRP-${203 + GroupOrdersStore.instance.groupOrders.value.length}';

    final order = GroupOrder(
      id: id,
      productTitle: _selectedProduct.title,
      category: _selectedProduct.category,
      sellerName: _selectedProduct.sellerName,
      location: _selectedLocation,
      unitPricePerKg: _selectedProduct.pricePerKg * 0.85,
      targetQuantityKg: target,
      members: [
        GroupOrderMember(
          farmerName: _farmerController.text.trim(),
          quantityKg: contribution,
        ),
      ],
    );

    GroupOrdersStore.instance.createGroupOrder(order);
    Navigator.of(context).pop(order);
  }

  @override
  Widget build(BuildContext context) {
    final currentProducts = MarketplaceCatalog.instance.products.value;
    final products =
        currentProducts.isNotEmpty ? currentProducts : sampleFodderCatalog;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Group Order'),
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
                      Text(
                        'Select Fodder Product',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<FodderProduct>(
                        initialValue: _selectedProduct,
                        isExpanded: true,
                        items: products
                            .map(
                              (p) => DropdownMenuItem<FodderProduct>(
                                value: p,
                                child: Text('${p.title} (${p.sellerName})'),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedProduct = value);
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _farmerController,
                        label: 'Your Farm Name',
                        prefixIcon: Icons.agriculture_rounded,
                        validator: (v) => Validators.requiredField(
                          v,
                          fieldName: 'Farm name',
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Delivery Location',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _locations.map((loc) {
                          final selected = loc == _selectedLocation;
                          return ChoiceChip(
                            label: Text(loc),
                            selected: selected,
                            onSelected: (_) =>
                                setState(() => _selectedLocation = loc),
                            selectedColor: AppColors.primary,
                            backgroundColor: AppColors.surface,
                            side: BorderSide(
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.border,
                            ),
                            labelStyle: AppTypography.bodySmall.copyWith(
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
                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              controller: _contributionController,
                              label: 'Your Quantity (kg)',
                              keyboardType: TextInputType.number,
                              validator: (v) => _validatePositiveInt(
                                v,
                                'Your quantity',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AppTextField(
                              controller: _targetController,
                              label: 'Group Target (kg)',
                              keyboardType: TextInputType.number,
                              validator: (v) => _validatePositiveInt(
                                v,
                                'Group target',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.sectionSpacing),
                AppButton(
                  label: 'Launch Group Order',
                  icon: Icons.groups_rounded,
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

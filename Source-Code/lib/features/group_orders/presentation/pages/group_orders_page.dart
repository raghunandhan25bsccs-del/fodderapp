import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/models/group_order.dart';
import '../../domain/state/group_orders_store.dart';
import 'create_group_order_page.dart';

/// Screen where nearby farmers can create group orders, join existing groups,
/// and view combined quantities.
class GroupOrdersPage extends StatelessWidget {
  const GroupOrdersPage({super.key});

  Future<void> _openCreateGroup(BuildContext context) async {
    final created = await Navigator.of(context).push<GroupOrder>(
      MaterialPageRoute<GroupOrder>(
        builder: (_) => const CreateGroupOrderPage(),
      ),
    );
    if (!context.mounted || created == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Created group order ${created.id}')),
    );
  }

  Future<void> _openJoinDialog(
    BuildContext context,
    GroupOrder group,
  ) async {
    final member = await showDialog<GroupOrderMember>(
      context: context,
      builder: (_) => _JoinGroupDialog(groupId: group.id),
    );

    if (member == null) return;
    GroupOrdersStore.instance.joinGroupOrder(group.id, member);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added ${member.quantityKg} kg to ${group.id}'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Group Orders'),
        actions: [
          IconButton(
            onPressed: () => _openCreateGroup(context),
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Create Group Order',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateGroup(context),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnPrimary,
        icon: const Icon(Icons.groups_rounded),
        label: const Text('Create Group'),
      ),
      body: SafeArea(
        child: ValueListenableBuilder<List<GroupOrder>>(
          valueListenable: GroupOrdersStore.instance.groupOrders,
          builder: (context, groups, _) {
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.pagePadding,
                AppConstants.pagePadding,
                AppConstants.pagePadding,
                96,
              ),
              itemCount: groups.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppConstants.itemSpacing),
              itemBuilder: (context, index) {
                final group = groups[index];
                return AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(group.id, style: AppTypography.titleMedium),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              '₹${group.unitPricePerKg.toStringAsFixed(2)} / kg (15% off)',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(group.productTitle, style: AppTypography.titleLarge),
                      const SizedBox(height: 4),
                      Text(
                        '${group.sellerName} • ${group.location} • ${group.participantCount} farmers',
                        style: AppTypography.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Combined Quantity',
                            style: AppTypography.bodyMedium,
                          ),
                          Text(
                            '${group.combinedQuantityKg} / ${group.targetQuantityKg} kg',
                            style: AppTypography.titleMedium.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: group.progress,
                          minHeight: 8,
                          backgroundColor: AppColors.primaryLight,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: group.members
                            .map(
                              (m) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${m.farmerName}: ${m.quantityKg} kg',
                                  style: AppTypography.bodySmall,
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 14),
                      AppButton(
                        label: group.isTargetReached
                            ? 'Target Reached • Add More'
                            : 'Join Group Order',
                        icon: Icons.group_add_rounded,
                        onPressed: () => _openJoinDialog(context, group),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _JoinGroupDialog extends StatefulWidget {
  const _JoinGroupDialog({required this.groupId});

  final String groupId;

  @override
  State<_JoinGroupDialog> createState() => _JoinGroupDialogState();
}

class _JoinGroupDialogState extends State<_JoinGroupDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController(
    text: 'GreenAcres Dairy Farm',
  );
  final TextEditingController _qtyController = TextEditingController(
    text: '150',
  );

  @override
  void dispose() {
    _nameController.dispose();
    _qtyController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      GroupOrderMember(
        farmerName: _nameController.text.trim(),
        quantityKg: int.parse(_qtyController.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Join ${widget.groupId}'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                controller: _nameController,
                label: 'Farm Name',
                validator: (v) => Validators.requiredField(
                  v,
                  fieldName: 'Farm name',
                ),
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _qtyController,
                label: 'Quantity to Add (kg)',
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Quantity is required';
                  }
                  final parsed = int.tryParse(v.trim());
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a valid quantity';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _submit,
          child: const Text('Join'),
        ),
      ],
    );
  }
}

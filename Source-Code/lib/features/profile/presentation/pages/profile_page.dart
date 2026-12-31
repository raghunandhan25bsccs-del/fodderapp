import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/firestore_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../alerts/presentation/pages/notification_settings_page.dart';
import '../../../auth/presentation/pages/logout_page.dart';
import '../../../seller/domain/models/seller_profile.dart';
import '../../../seller/presentation/pages/seller_products_page.dart';
import '../../../seller/presentation/pages/seller_registration_page.dart';
import '../../domain/models/user_profile.dart';
import 'edit_profile_page.dart';

/// Profile screen displaying user details (name, phone, address, location)
/// and providing edit profile and sign-out actions.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  UserProfile _profile = const UserProfile(
    name: 'GreenAcres Dairy Farm',
    phone: '+91 9876543210',
    address: '42 Pollachi Main Road, Kinathukadavu',
    location: 'Coimbatore, Tamil Nadu',
  );
  SellerProfile? _sellerProfile;

  Future<void> _openSellerRegistration() async {
    final registered = await Navigator.of(context).push<SellerProfile>(
      MaterialPageRoute<SellerProfile>(
        builder: (_) => const SellerRegistrationPage(),
      ),
    );
    if (!mounted || registered == null) return;
    setState(() => _sellerProfile = registered);
    FirestoreService.instance.saveSellerProfile(registered);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Seller account registered for ${registered.farmName}'),
      ),
    );
  }

  Future<void> _openEditProfile() async {
    final updated = await Navigator.of(context).push<UserProfile>(
      MaterialPageRoute<UserProfile>(
        builder: (_) => EditProfilePage(profile: _profile),
      ),
    );
    if (!mounted || updated == null) return;
    setState(() => _profile = updated);
    FirestoreService.instance.saveUserProfile(updated);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            onPressed: _openEditProfile,
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Profile',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: AppColors.primaryLight,
                      child: Text(
                        _profile.initials,
                        style: AppTypography.titleLarge.copyWith(
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_profile.name, style: AppTypography.titleMedium),
                          const SizedBox(height: 2),
                          Text(
                            _profile.location,
                            style: AppTypography.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.sectionSpacing),
              const Text('Profile Details', style: AppTypography.titleLarge),
              const SizedBox(height: AppConstants.itemSpacing),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _ProfileDetailTile(
                      icon: Icons.person_outline_rounded,
                      label: 'Name',
                      value: _profile.name,
                    ),
                    const Divider(),
                    _ProfileDetailTile(
                      icon: Icons.phone_outlined,
                      label: 'Phone',
                      value: _profile.phone,
                    ),
                    const Divider(),
                    _ProfileDetailTile(
                      icon: Icons.home_outlined,
                      label: 'Address',
                      value: _profile.address,
                    ),
                    const Divider(),
                    _ProfileDetailTile(
                      icon: Icons.location_on_outlined,
                      label: 'Location',
                      value: _profile.location,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.sectionSpacing),
              AppButton(
                label: 'Edit Profile',
                icon: Icons.edit_rounded,
                onPressed: _openEditProfile,
              ),
              const SizedBox(height: 12),
              AppButton(
                label: _sellerProfile == null
                    ? 'Register as Seller'
                    : 'Registered Seller: ${_sellerProfile!.farmName}',
                variant: AppButtonVariant.secondary,
                icon: Icons.agriculture_rounded,
                onPressed: _openSellerRegistration,
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Manage Fodder Products',
                variant: AppButtonVariant.secondary,
                icon: Icons.inventory_2_outlined,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SellerProductsPage(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Push Notification Settings',
                variant: AppButtonVariant.secondary,
                icon: Icons.notifications_active_outlined,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const NotificationSettingsPage(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Sign Out',
                variant: AppButtonVariant.secondary,
                icon: Icons.logout_rounded,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const LogoutPage()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileDetailTile extends StatelessWidget {
  const _ProfileDetailTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(label, style: AppTypography.bodySmall),
      subtitle: Text(
        value,
        style: AppTypography.bodyLarge,
      ),
    );
  }
}

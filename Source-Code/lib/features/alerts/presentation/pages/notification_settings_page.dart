import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/push_notification_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/widgets.dart';

/// Screen for managing Firebase Cloud Messaging topic subscriptions
/// (booking updates, shortage alerts, price notifications) and viewing recent pushes.
class NotificationSettingsPage extends StatelessWidget {
  const NotificationSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Push Notifications'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.pagePadding),
          children: [
            const Text('Notification Topics', style: AppTypography.titleLarge),
            const SizedBox(height: 6),
            const Text(
              'Choose which Firebase Cloud Messaging alerts you want to receive.',
              style: AppTypography.bodyMedium,
            ),
            const SizedBox(height: AppConstants.itemSpacing),
            ValueListenableBuilder<Map<String, bool>>(
              valueListenable: PushNotificationService.instance.topicSubscriptions,
              builder: (context, topics, _) {
                return AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text(
                          'Booking Updates',
                          style: AppTypography.titleMedium,
                        ),
                        subtitle: const Text(
                          'Order confirmations, acceptances, and deliveries',
                          style: AppTypography.bodySmall,
                        ),
                        value: topics[NotificationTopics.bookingUpdates] ?? true,
                        activeColor: AppColors.primary,
                        onChanged: (value) {
                          PushNotificationService.instance.setTopicEnabled(
                            NotificationTopics.bookingUpdates,
                            value,
                          );
                        },
                      ),
                      const Divider(),
                      SwitchListTile(
                        title: const Text(
                          'Shortage Alerts',
                          style: AppTypography.titleMedium,
                        ),
                        subtitle: const Text(
                          'Low stock and unavailable listings in your locations',
                          style: AppTypography.bodySmall,
                        ),
                        value: topics[NotificationTopics.shortageAlerts] ?? true,
                        activeColor: AppColors.primary,
                        onChanged: (value) {
                          PushNotificationService.instance.setTopicEnabled(
                            NotificationTopics.shortageAlerts,
                            value,
                          );
                        },
                      ),
                      const Divider(),
                      SwitchListTile(
                        title: const Text(
                          'Price Notifications',
                          style: AppTypography.titleMedium,
                        ),
                        subtitle: const Text(
                          'Alerts when fodder prices increase in monitored categories',
                          style: AppTypography.bodySmall,
                        ),
                        value: topics[NotificationTopics.priceAlerts] ?? true,
                        activeColor: AppColors.primary,
                        onChanged: (value) {
                          PushNotificationService.instance.setTopicEnabled(
                            NotificationTopics.priceAlerts,
                            value,
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: AppConstants.sectionSpacing),
            const Text('Recent Notifications', style: AppTypography.titleLarge),
            const SizedBox(height: AppConstants.itemSpacing),
            ValueListenableBuilder<List<AppNotification>>(
              valueListenable: PushNotificationService.instance.notifications,
              builder: (context, items, _) {
                if (items.isEmpty) {
                  return const AppCard(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'No push notifications received yet.',
                          style: AppTypography.bodyMedium,
                        ),
                      ),
                    ),
                  );
                }
                return Column(
                  children: items
                      .map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppConstants.itemSpacing,
                          ),
                          child: AppCard(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.notifications_active_outlined,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        style: AppTypography.titleMedium,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item.body,
                                        style: AppTypography.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

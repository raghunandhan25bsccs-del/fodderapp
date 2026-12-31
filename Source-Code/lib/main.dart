import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'core/services/push_notification_service.dart';
import 'features/auth/data/firebase_auth_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (DefaultFirebaseOptions.isConfigured) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      await PushNotificationService.instance.initialize();
    } catch (error) {
      debugPrint('Firebase initialization skipped: $error');
      AuthService.instance = LocalAuthService();
    }
  } else {
    AuthService.instance = LocalAuthService();
  }
  runApp(const FodderFinderApp());
}

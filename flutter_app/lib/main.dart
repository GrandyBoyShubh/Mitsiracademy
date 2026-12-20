import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'theme/academy_theme.dart';
import 'utils/exam_notification_helper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ExamNotificationHelper.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final themeController = ThemeController(prefs: prefs);

  var firebaseReady = false;
  if (DefaultFirebaseOptions.isConfigured) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      firebaseReady = true;
    } catch (_) {
      firebaseReady = false;
    }
  } else {
    // Allow native GoogleService-Info.plist / google-services.json auto-init if present.
    try {
      await Firebase.initializeApp();
      firebaseReady = true;
    } catch (_) {
      firebaseReady = false;
    }
  }

  runApp(
    AnadkatAcademyApp(
      firebaseReady: firebaseReady,
      themeController: themeController,
    ),
  );
}

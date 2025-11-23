import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:joints_doctor/core/ui/pages/splash_page.dart';
import 'package:joints_doctor/core/ui/pages/home_page.dart';
import 'package:joints_doctor/features/auth/personal_info_page.dart';
import 'package:joints_doctor/features/reminders/add_reminder_page.dart';
import 'package:joints_doctor/features/reminders/edit_reminder_page.dart';
import 'package:joints_doctor/features/notes/notes_page.dart';
import 'package:joints_doctor/features/profile/profile_page.dart';
import 'package:joints_doctor/core/services/notifications_service.dart';
import 'package:joints_doctor/core/services/storage_service.dart';
import 'package:permission_handler/permission_handler.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  GoogleFonts.config.allowRuntimeFetching = false;

  await Permission.notification.isDenied.then((value) async {
    if (value) {
      await Permission.notification.request();
    }
  });

  // Initialize storage service
  await StorageService.init();

  // init Notifications
  NotificationsService().initializeNotifications();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/home':
        return MaterialPageRoute(builder: (_) => const HomePage());
      case '/personal_info':
        return MaterialPageRoute(builder: (_) => const PersonalInfoPage());
      case '/profile':
        return MaterialPageRoute(builder: (_) => const ProfilePage());
      case '/notes':
        return MaterialPageRoute(builder: (_) => const NotesPage());
      case '/add_reminder':
        return MaterialPageRoute(builder: (_) => const AddReminderPage());
      case '/edit_reminder':
        // Expecting arguments to be a NotificationModel instance
        final args = settings.arguments;
        if (args == null) {
          // Fallback — you can show an error page or return to previous
          return MaterialPageRoute(
            builder: (_) => Scaffold(
              body: Center(
                child: Text(
                  'خطأ: معطيات التعديل غير متوفرة',
                  textDirection: TextDirection.rtl,
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          );
        }
        // If you keep strong typing, cast to your NotificationModel:
        return MaterialPageRoute(
          builder: (_) => EditReminderPage(notification: args as dynamic),
        );
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
      ),
      home: const SplashPage(),
      // Remove the static routes map and use onGenerateRoute to handle arguments
      onGenerateRoute: _onGenerateRoute,
    );
  }
}

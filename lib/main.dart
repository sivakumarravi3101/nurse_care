import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nurse_care/admin/view/admin_dashboard.dart';
// import 'package:mappls_gl/mappls_gl.dart';
import 'package:nurse_care/admin/view/admin_home_page.dart';
import 'package:nurse_care/appcontext.dart';
import 'package:nurse_care/core/extension/context_extension.dart';
import 'package:nurse_care/core/helper/notification.dart';
import 'package:nurse_care/core/helper/review_remainder_notification.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/environment.dart';
import 'package:nurse_care/firebase_options.dart';
import 'package:nurse_care/mapples_config.dart';
import 'package:nurse_care/modules/appointment_book/view/appointment_details_screen.dart';
import 'package:nurse_care/modules/constant/user_role.dart';
import 'package:nurse_care/notification/notification_view.dart';
import 'package:nurse_care/nurse/enum/status_enum.dart';
import 'package:nurse_care/nurse/view/home_view.dart';
import 'package:nurse_care/router.dart';
import 'package:nurse_care/user/views/patient_home_screen.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // We MUST initialize Firebase here because this runs in a separate isolate
  await Firebase.initializeApp();
  print("Handling a background message: ${message.messageId}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();
  await ReviewNotificationService().init();
  await Appcontext.instance.initialize();
  //  await NotificationService.init();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await dotenv.load(fileName: '.env');
  Environment.instance = Environment.fromJson(dotenv.env);
  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'high_importance_channel', // Matches your FCM service code
    'High Importance Notifications',
    importance: Importance.max,
  );

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.createNotificationChannel(channel);
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
  );
  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: (NotificationResponse response) {
      // This handles clicking the banner while the app is FOREGROUND
      if (response.payload != null) {
        final data = jsonDecode(response.payload!);
        _handleNavigation(data);
      }
    },
  );
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  // Inside main() after Firebase.initializeApp...

  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print('Got a message whilst in the foreground!');

    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;

    if (notification != null && android != null) {
      flutterLocalNotificationsPlugin.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'high_importance_channel_v2',
            'Care Alerts',
            importance: Importance.max,
            priority: Priority.high,
            // This is the magic part for the long text:
            styleInformation: BigTextStyleInformation(''),
            sound: RawResourceAndroidNotificationSound('care_alert'),
            icon: '@mipmap/ic_launcher',
          ),
        ),
        payload: jsonEncode(message.data),
      );
    }
  });
  Future<void> requestNotificationPermission() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('User granted permission');
    } else {
      print('User declined or has not accepted permission');
    }
  }

  runApp(ProviderScope(child: MyApp()));
}

void _handleNavigation(Map<String, dynamic> data) {
  final String? type = data['type'];
  final String? bookingId = data['bookingId'];
  if (type == AppointmentStatus.assignedByAdmin.value) {
    router.push(DashboardScreen.path);
  }
  if (type == AppointmentStatus.created.value) {
    router.push(AdminHomeScreen.path);
  }
  final role = Appcontext.instance.userRole;
  if (type == AppointmentStatus.acceptedByNurse.value &&
      role == UserRole.admin) {
    router.push(AdminDashboardScreen.path);
    return;
  }
  if (type == AppointmentStatus.acceptedByNurse.value) {
    // Replace with your actual route path
    // router.push(AppointmentDetailsScreen.path, extra: {"bookId": bookingId});
    router.push(NotificationView.path);
  }
  if (type == AppointmentStatus.rejectedByNurse.value) {
    router.push(AdminDashboardScreen.path);
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
          child: Column(children: [Expanded(child: child!)]),
        );
      },
      debugShowCheckedModeBanner: false,
      title: 'NurseCare',
      theme: ThemeData(
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadiusGeometry.circular(26),
            ),
            minimumSize: Size(context.width, 50),
            elevation: 4,
            backgroundColor: ColorsTheme.elevatedButtonColor,
          ),
        ),
        colorScheme: ColorScheme.fromSeed(seedColor: ColorsTheme.themeColour),
      ),
      routerConfig: router,
    );
  }
}

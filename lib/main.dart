

// import 'dart:convert';
// import 'dart:io';
// import 'package:bot_toast/bot_toast.dart';
// import 'package:driver_app_alpha/Component/Network/baseUrl.dart';
// import 'package:driver_app_alpha/Controller/navigationController.dart';
// import 'package:driver_app_alpha/View/Auth/Controller/auth_controller.dart';
// import 'package:driver_app_alpha/theme/theme.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_easyloading/flutter_easyloading.dart';
// import 'package:get/get.dart';
// import 'package:get_storage/get_storage.dart';
// import 'Routes/app_pages.dart';
// import 'View/Deshboard/DriverDeshboard/DriverDeshboard/controller/controller.dart';
// import 'View/Deshboard/DriverDeshboard/controller/networkController.dart';
// import 'View/firebase_config.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'notification.dart';
// import 'View/Deshboard/job_Alert.dart';
//
//
//
//
// /// ---------- MAIN ----------
// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await GetStorage.init();
//   await Firebase.initializeApp(
//     options: ConfigFirebaseConfig.platformOptions,
//     );
//   Get.put(NetworkController(), permanent: true);
//
//   FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
//
//   // Initialize notifications for all platforms
//   flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
//
//   if (!kIsWeb && Platform.isAndroid) {
//     channel = const AndroidNotificationChannel(
//       'high_importance_channel',
//       'High Importance Notifications',
//       description: 'Important notifications.',
//       importance: Importance.max,
//     );
//
//     await flutterLocalNotificationsPlugin
//         .resolvePlatformSpecificImplementation<
//         AndroidFlutterLocalNotificationsPlugin>()
//         ?.createNotificationChannel(channel);
//   }
//
//   // Request notification permission on all platforms
//   await FirebaseMessaging.instance.requestPermission(
//     alert: true,
//     badge: true,
//     sound: true,
//   );
//
//   // Enable Foreground Notifications for iOS explicitly
//   await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
//     alert: true, // Required to display a heads up notification
//     badge: true,
//     sound: true,
//   );
//
//   await SystemChrome.setPreferredOrientations([
//     DeviceOrientation.portraitUp,
//     DeviceOrientation.portraitDown,
//   ]);
//
//   const String environment = String.fromEnvironment(
//     'ENVIRONMENT',
//     defaultValue: Environment.production,
//   );
//
//   Environment().initConfig(environment);
//
//   Get.put(ThemeController());
//   Get.put(AmountController());
//   Get.put(AuthController());
//   Get.put(TimerController());
//
//   runApp(const MyApp());
// }
//
// /// ---------- APP ----------
// class MyApp extends StatefulWidget {
//   const MyApp({super.key});
//
//   @override
//   State<MyApp> createState() => _MyAppState();
// }
//
//
// class _MyAppState extends State<MyApp> {
//   /// 🔐 Message duplicate blocker
//   final Set<String> _handledMessages = {};
//
//   @override
//   void initState() {
//     super.initState();
//     _initNotifications();
//   }
//
//   void _initNotifications() {
//     flutterLocalNotificationsPlugin.initialize(
//       initializationSettings,
//       onDidReceiveNotificationResponse: onSelectNotification,
//       onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
//     );
//
//     /// ✅ Terminated state
//     FirebaseMessaging.instance.getInitialMessage().then((message) {
//       if (message != null) {
//         _navigateIfNotHandled(message);
//       }
//     });
//
//     /// ✅ Foreground (AUTO OPEN + SHOW NOTI)
//     FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//       if (message.notification != null) {
//         noti(message.notification, message.data);
//       }
//       // 🔥 ALWAYS AUTO OPEN regardless of notification object existence
//       _navigateIfNotHandled(message);
//     });
//
//      /// ✅ Background tap
//     FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
//       _navigateIfNotHandled(message);
//     });
//   }
//
//   _attachDuplicateGuard(String? msgId) {
//     if (msgId == null) return false;
//     if (_handledMessages.contains(msgId)) return true;
//     _handledMessages.add(msgId);
//     return false;
//   }
//
//
//   // void _navigateIfNotHandled(RemoteMessage message) {
//   //   final bookingId = message.data['booking_id'];
//   //   final breakStatus = message.data['break_status']; // Naya field extract kiya
//   //   final msgId = message.messageId;
//   //
//   //   /// 🔐 Duplicate message block
//   //   if (_attachDuplicateGuard(msgId)) {
//   //     print("Duplicate blocked");
//   //     return;
//   //   }
//   //
//   //   /// ✅ CONDITION: Agar break_status "Accepted" ho
//   //   if (breakStatus == "Accepted") {
//   //     Get.toNamed(Routes.BreakScreen);
//   //     return; // Yahan return kar dena zaroori hai taaki niche wala booking logic na chale
//   //   }
//   //
//   //   /// 🔐 Booking logic (Pehle jaisa hi hai)
//   //   if (bookingId == null || bookingId.isEmpty) return;
//   //
//   //   if (Get.currentRoute == "/JobAlertScreenn") {
//   //     print("Already on Job Screen");
//   //     return;
//   //   }
//   //
//   //   Get.to(
//   //         () => const JobAlertScreenn(),
//   //     arguments: {'booking_id': bookingId},
//   //   );
//   // }
//   void _navigateIfNotHandled(RemoteMessage message) {
//     print("🔥 _navigateIfNotHandled TRIGGERED! Data: ${message.data}");
//
//     String? bookingId = message.data['booking_id']?.toString();
//     if (bookingId == null && message.data['booking'] != null) {
//       try {
//         bookingId = jsonDecode(message.data['booking'])['id']?.toString();
//       } catch (e) {
//         print("❌ Error decoding booking JSON: $e");
//       }
//     }
//
//     print("🔥 bookingId parsed: $bookingId");
//
//     final breakStatus = message.data['break_status'];
//     final notificationType = message.data['type']; // 👈 Naya field extract kiya
//     final msgId = message.messageId;
//
//     print("🔥 msgId: $msgId, breakStatus: $breakStatus, type: $notificationType");
//
//     /// 🔐 Duplicate message block
//     if (_attachDuplicateGuard(msgId)) {
//       print("Duplicate blocked");
//       return;
//     }
//
//     /// ✅ CONDITION 1: Agar type "RECOVER_BOOKING" ho
//     if (notificationType == "RECOVER_BOOKING") {
//       // Dashboard route par le jaane ke liye (AppPages.initial ya jo bhi aapka dashboard route name hai use karein)
//       // offAllNamed se purane saare screens remove ho jayenge taaki user dashboard par clean aaye
//       Get.offAllNamed(Routes.driverDashboard); // 👈 Apne dashboard ka exact route yahan likhein (e.g., Routes.HOME ya Routes.DASHBOARD)
//
//       // Popup (Dialog) dikhane ke liye
//       Get.defaultDialog(
//         title: "Booking Recovered",
//         middleText: "Your booking has been recovered.",
//         textConfirm: "OK",
//         confirmTextColor: Colors.white,
//         buttonColor: Colors.blue, // Aap apni theme ke mutabiq color change kar sakte hain
//         onConfirm: () {
//           Get.back(); // Dialog ko close karne ke liye
//         },
//       );
//       return; // Logic yahan khatam
//     }
//
//     /// ✅ CONDITION 2: Agar break_status "Accepted" ho
//     if (breakStatus == "Accepted") {
//       Get.toNamed(Routes.BreakScreen);
//       return;
//     }
//
//     /// 🔐 Booking logic (Pehle jaisa hi hai)
//     if (bookingId == null || bookingId.isEmpty) return;
//
//     if (Get.currentRoute == "/JobAlertScreenn") {
//       print("Already on Job Screen");
//       return;
//     }
//
//     Get.to(
//           () => const JobAlertScreenn(),
//       arguments: {'booking_id': bookingId},
//     );
//   }
//   @override
//   Widget build(BuildContext context) {
//     final controller = Get.find<ThemeController>();
//
//     return Obx(
//           () => GetMaterialApp(
//         debugShowCheckedModeBanner: false,
//         title: 'Driver App',
//         theme: controller.theme,
//         initialRoute: AppPages.initial,
//         getPages: AppPages.routes,
//         navigatorObservers: [BotToastNavigatorObserver()],
//         builder: (context, child) {
//           child = BotToastInit()(context, child);
//           child = EasyLoading.init()(context, child);
//           return ScrollConfiguration(
//             behavior: MyBehavior(),
//             child: child!,
//           );
//         },
//       ),
//     );
//   }
// }
//
// class MyBehavior extends ScrollBehavior {
//   @override
//   Widget buildOverscrollIndicator(
//       BuildContext context,
//       Widget child,
//       ScrollableDetails details,
//       ) {
//     return child;
//   }
// }
///==========================================================================
// import 'dart:convert';
// import 'dart:io';
//
// import 'package:bot_toast/bot_toast.dart';
// import 'package:driver_app_alpha/Component/Network/baseUrl.dart';
// import 'package:driver_app_alpha/Controller/navigationController.dart';
// import 'package:driver_app_alpha/View/Auth/Controller/auth_controller.dart';
// import 'package:driver_app_alpha/theme/theme.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_easyloading/flutter_easyloading.dart';
// import 'package:get/get.dart';
// import 'package:get_storage/get_storage.dart';
//
// import 'Routes/app_pages.dart';
// // import 'View/Deshboard/DriverDeshboard/controller/controller.dart';
// import 'View/Deshboard/DriverDeshboard/DriverDeshboard/controller/controller.dart';
// import 'View/Deshboard/DriverDeshboard/controller/networkController.dart';
// import 'View/firebase_config.dart';
//
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'notification.dart';
// import 'View/Deshboard/job_Alert.dart';
//
//
//
//
// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//
//   // GetStorage
//   await GetStorage.init();
//
//   // Firebase
//   await Firebase.initializeApp(
//     options: ConfigFirebaseConfig.platformOptions,
//   );
//
//   // Network Controller
//   Get.put(
//     NetworkController(),
//     permanent: true,
//   );
//
//   // Firebase background handler
//   FirebaseMessaging.onBackgroundMessage(
//     firebaseMessagingBackgroundHandler,
//   );
//
//   // ============================================================
//   // LOCAL NOTIFICATIONS INITIALIZATION
//   // ============================================================
//
//   flutterLocalNotificationsPlugin =
//       FlutterLocalNotificationsPlugin();
//
//   // Android Notification Channel
//   if (!kIsWeb && Platform.isAndroid) {
//     channel = const AndroidNotificationChannel(
//       'high_importance_channel',
//       'High Importance Notifications',
//       description: 'Important notifications.',
//       importance: Importance.max,
//     );
//
//     await flutterLocalNotificationsPlugin
//         .resolvePlatformSpecificImplementation<
//         AndroidFlutterLocalNotificationsPlugin>()
//         ?.createNotificationChannel(channel);
//   }
//
//   // ============================================================
//   // FIREBASE NOTIFICATION PERMISSION
//   // ============================================================
//
//   await FirebaseMessaging.instance.requestPermission(
//     alert: true,
//     badge: true,
//     sound: true,
//   );
//
//   // ============================================================
//   // iOS FOREGROUND NOTIFICATION
//   // ============================================================
//
//   await FirebaseMessaging.instance
//       .setForegroundNotificationPresentationOptions(
//     alert: true,
//     badge: true,
//     sound: true,
//   );
//
//   // ============================================================
//   // ORIENTATION
//   // ============================================================
//
//   await SystemChrome.setPreferredOrientations([
//     DeviceOrientation.portraitUp,
//     DeviceOrientation.portraitDown,
//   ]);
//
//   // ============================================================
//   // ENVIRONMENT
//   // ============================================================
//
//   const String environment = String.fromEnvironment(
//     'ENVIRONMENT',
//     defaultValue: Environment.production,
//   );
//
//   Environment().initConfig(environment);
//
//   // ============================================================
//   // GETX CONTROLLERS
//   // ============================================================
//
//   Get.put(ThemeController());
//   Get.put(AmountController());
//   Get.put(AuthController());
//   Get.put(TimerController());
//
//   // ============================================================
//   // RUN APP
//   // ============================================================
//
//   runApp(const MyApp());
// }
//
//
//
// class MyApp extends StatefulWidget {
//   const MyApp({super.key});
//
//   @override
//   State<MyApp> createState() => _MyAppState();
// }
//
//
//
// class _MyAppState extends State<MyApp> {
//
//   /// ------------------------------------------------------------
//   /// Duplicate notification blocker
//   /// ------------------------------------------------------------
//
//   final Set<String> _handledMessages = <String>{};
//
//
//   @override
//   void initState() {
//     super.initState();
//
//     _initNotifications();
//   }
//
//
//   /// ============================================================
//   /// INITIALIZE NOTIFICATIONS
//   /// ============================================================
//
//   void _initNotifications() {
//
//     // ==========================================================
//     // LOCAL NOTIFICATION INITIALIZATION
//     // ==========================================================
//
//     flutterLocalNotificationsPlugin.initialize(
//       initializationSettings,
//
//       // Local notification tap
//       onDidReceiveNotificationResponse:
//       onSelectNotification,
//
//       // Background local notification tap
//       onDidReceiveBackgroundNotificationResponse:
//       notificationTapBackground,
//     );
//
//
//     // ==========================================================
//     // TERMINATED STATE
//     // ==========================================================
//     //
//     // App completely closed thi aur notification se open hui
//     //
//     // Yahan navigation allowed hai.
//     // ==========================================================
//
//     FirebaseMessaging.instance
//         .getInitialMessage()
//         .then((RemoteMessage? message) {
//
//       if (message != null) {
//
//         print(
//           "🔥 APP OPENED FROM TERMINATED NOTIFICATION",
//         );
//
//         print(
//           "🔥 Data: ${message.data}",
//         );
//
//         _navigateIfNotHandled(message);
//       }
//     });
//
//
//     // ==========================================================
//     // FOREGROUND MESSAGE
//     // ==========================================================
//     //
//     // Jab app already open hai aur new job notification aati hai.
//     //
//     // 1. Notification banner show hoga
//     // 2. JobAlert screen automatically open hogi
//     //
//     // ==========================================================
//
//     FirebaseMessaging.onMessage.listen(
//           (RemoteMessage message) {
//
//         print(
//           "🔥 FOREGROUND NOTIFICATION RECEIVED",
//         );
//
//         print(
//           "🔥 Data: ${message.data}",
//         );
//
//
//         // ------------------------------------------------------
//         // Show notification banner
//         // ------------------------------------------------------
//
//         if (message.notification != null) {
//
//           noti(
//             message.notification,
//             message.data,
//           );
//         }
//
//
//         // ------------------------------------------------------
//         // Automatically open relevant screen
//         // ------------------------------------------------------
//
//         _navigateIfNotHandled(message);
//       },
//     );
//
//
//     // ==========================================================
//     // BACKGROUND NOTIFICATION TAP
//     // ==========================================================
//     //
//     // IMPORTANT:
//     //
//     // Yahan hum _navigateIfNotHandled() call nahi kar rahe.
//     //
//     // Kyun?
//     //
//     // User notification banner par tap kare to same notification
//     // dobara JobAlert screen nahi kholni.
//     //
//     // ==========================================================
//
//     FirebaseMessaging.onMessageOpenedApp.listen(
//           (RemoteMessage message) {
//
//         print(
//           "🔥 BACKGROUND NOTIFICATION TAPPED",
//         );
//
//         print(
//           "🔥 Data: ${message.data}",
//         );
//
//         // Intentionally no navigation here.
//         //
//         // _navigateIfNotHandled(message);
//         //
//         // Isko call nahi karna.
//       },
//     );
//   }
//
//
//   /// ============================================================
//   /// DUPLICATE MESSAGE GUARD
//   /// ============================================================
//
//   bool _isDuplicateMessage(RemoteMessage message) {
//
//     // ----------------------------------------------------------
//     // First priority = Firebase messageId
//     // ----------------------------------------------------------
//
//     String msgId = message.messageId ?? '';
//
//
//     // ----------------------------------------------------------
//     // Agar messageId null/empty ho to fallback key create karo
//     // ----------------------------------------------------------
//
//     if (msgId.isEmpty) {
//
//       final String bookingId =
//           message.data['booking_id']?.toString() ?? '';
//
//       final String type =
//           message.data['type']?.toString() ?? '';
//
//       final String breakStatus =
//           message.data['break_status']?.toString() ?? '';
//
//       msgId =
//       '$type-$bookingId-$breakStatus-${message.sentTime?.millisecondsSinceEpoch ?? ''}';
//     }
//
//
//     // ----------------------------------------------------------
//     // Duplicate check
//     // ----------------------------------------------------------
//
//     if (_handledMessages.contains(msgId)) {
//
//       print(
//         "⚠️ DUPLICATE NOTIFICATION BLOCKED: $msgId",
//       );
//
//       return true;
//     }
//
//
//     // ----------------------------------------------------------
//     // Save message
//     // ----------------------------------------------------------
//
//     _handledMessages.add(msgId);
//
//
//     // ----------------------------------------------------------
//     // Memory ko unnecessarily huge hone se bachana
//     // ----------------------------------------------------------
//
//     if (_handledMessages.length > 100) {
//
//       _handledMessages.remove(
//         _handledMessages.first,
//       );
//     }
//
//
//     print(
//       "✅ NEW NOTIFICATION ACCEPTED: $msgId",
//     );
//
//     return false;
//   }
//
//
//   /// ============================================================
//   /// NAVIGATION HANDLER
//   /// ============================================================
//
//   void _navigateIfNotHandled(
//       RemoteMessage message,
//       ) {
//
//     print(
//
//       "🔥 _navigateIfNotHandled TRIGGERED",
//     );
//
//     print(
//       "🔥 Notification Data: ${message.data}",
//     );
//
//
//     // ==========================================================
//     // DUPLICATE CHECK
//     // ==========================================================
//
//     if (_isDuplicateMessage(message)) {
//
//       print(
//         "⚠️ Navigation skipped because notification is duplicate",
//       );
//
//       return;
//     }
//
//
//     // ==========================================================
//     // GET NOTIFICATION DATA
//     // ==========================================================
//
//     String? bookingId;
//
//     final dynamic rawBookingId =
//     message.data['booking_id'];
//
//     if (rawBookingId != null) {
//
//       bookingId =
//           rawBookingId.toString();
//     }
//
//
//     // ==========================================================
//     // BOOKING JSON FALLBACK
//     // ==========================================================
//
//     if ((bookingId == null || bookingId.isEmpty) &&
//         message.data['booking'] != null) {
//
//       try {
//
//         final dynamic bookingData =
//         message.data['booking'];
//
//         dynamic decodedBooking;
//
//         if (bookingData is String) {
//
//           decodedBooking =
//               jsonDecode(bookingData);
//
//         } else {
//
//           decodedBooking =
//               bookingData;
//         }
//
//
//         if (decodedBooking is Map) {
//
//           bookingId =
//               decodedBooking['id']?.toString();
//         }
//
//       } catch (e) {
//
//         print(
//           "❌ Error decoding booking JSON: $e",
//         );
//       }
//     }
//
//
//     // ==========================================================
//     // OTHER DATA
//     // ==========================================================
//
//     final String? breakStatus =
//     message.data['break_status']?.toString();
//
//     final String? notificationType =
//     message.data['type']?.toString();
//
//
//     print(
//       "🔥 bookingId: $bookingId",
//     );
//
//     print(
//       "🔥 breakStatus: $breakStatus",
//     );
//
//     print(
//       "🔥 notificationType: $notificationType",
//     );
//
//     print(
//       "🔥 messageId: ${message.messageId}",
//     );
//
//
//     // ==========================================================
//     // CONDITION 1
//     // RECOVER_BOOKING
//     // ==========================================================
//
//     if (notificationType == "RECOVER_BOOKING") {
//
//       print(
//         "🔄 RECOVER_BOOKING notification received",
//       );
//
//
//       // --------------------------------------------------------
//       // Dashboard par le jao
//       // --------------------------------------------------------
//
//       Get.offAllNamed(
//         Routes.driverDashboard,
//       );
//
//
//       // --------------------------------------------------------
//       // Recovery Dialog
//       // --------------------------------------------------------
//
//       Future.delayed(
//         const Duration(milliseconds: 300),
//             () {
//
//           if (Get.isDialogOpen == true) {
//             return;
//           }
//
//           Get.defaultDialog(
//             title: "Booking Recovered",
//             middleText:
//             "Your booking has been recovered.",
//             textConfirm: "OK",
//             confirmTextColor: Colors.white,
//             buttonColor: Colors.blue,
//             onConfirm: () {
//
//               Get.back();
//             },
//           );
//         },
//       );
//
//       return;
//     }
//
//
//     // ==========================================================
//     // CONDITION 2
//     // BREAK ACCEPTED
//     // ==========================================================
//
//     if (breakStatus == "Accepted") {
//
//       print(
//         "🟢 Break Accepted notification received",
//       );
//
//
//       // --------------------------------------------------------
//       // Already on BreakScreen?
//       // --------------------------------------------------------
//
//       if (Get.currentRoute == Routes.BreakScreen) {
//
//         print(
//           "⚠️ Already on BreakScreen",
//         );
//
//         return;
//       }
//
//
//       // --------------------------------------------------------
//       // Open Break Screen
//       // --------------------------------------------------------
//
//       Get.toNamed(
//         Routes.BreakScreen,
//       );
//
//       return;
//     }
//
//
//     // ==========================================================
//     // CONDITION 3
//     // NORMAL JOB
//     // ==========================================================
//
//     if (bookingId == null ||
//         bookingId.isEmpty) {
//
//       print(
//         "⚠️ No bookingId found. Navigation cancelled.",
//       );
//
//       return;
//     }
//
//
//     // ==========================================================
//     // CHECK IF ALREADY ON JOB ALERT SCREEN
//     // ==========================================================
//
//     if (Get.currentRoute ==
//         "/JobAlertScreenn") {
//
//       print(
//         "⚠️ Already on JobAlertScreenn",
//       );
//
//       return;
//     }
//
//
//     // ==========================================================
//     // OPEN JOB ALERT
//     // ==========================================================
//
//     print(
//       "🚕 Opening JobAlertScreenn",
//     );
//
//     Get.to(
//           () => const JobAlertScreenn(),
//       arguments: {
//         'booking_id': bookingId,
//       },
//     );
//   }
//
//
//   /// ============================================================
//   /// BUILD
//   /// ============================================================
//
//   @override
//   Widget build(
//       BuildContext context,
//       ) {
//
//     final ThemeController controller =
//     Get.find<ThemeController>();
//
//
//     return Obx(
//           () => GetMaterialApp(
//
//         debugShowCheckedModeBanner: false,
//
//         title: 'Driver App',
//
//         theme: controller.theme,
//
//         initialRoute: AppPages.initial,
//
//         getPages: AppPages.routes,
//
//         navigatorObservers: [
//           BotToastNavigatorObserver(),
//         ],
//
//         builder: (
//             BuildContext context,
//             Widget? child,
//             ) {
//
//           child =
//               BotToastInit()(context, child);
//
//           child =
//               EasyLoading.init()(
//                 context,
//                 child,
//               );
//
//
//           return ScrollConfiguration(
//             behavior: MyBehavior(),
//             child: child!,
//           );
//         },
//       ),
//     );
//   }
// }
//
//
//
// class MyBehavior extends ScrollBehavior {
//
//   @override
//   Widget buildOverscrollIndicator(
//       BuildContext context,
//       Widget child,
//       ScrollableDetails details,
//       ) {
//
//     return child;
//   }
// }
///========================================
import 'dart:convert';
import 'dart:io';
import 'package:bot_toast/bot_toast.dart';
import 'package:driver_app_alpha/Component/Network/baseUrl.dart';
import 'package:driver_app_alpha/Controller/navigationController.dart';
import 'package:driver_app_alpha/View/Auth/Controller/auth_controller.dart';
import 'package:driver_app_alpha/theme/theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'Routes/app_pages.dart';
import 'View/Deshboard/DriverDeshboard/DriverDeshboard/controller/controller.dart';
import 'View/Deshboard/DriverDeshboard/controller/networkController.dart';
import 'View/firebase_config.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'notification.dart';
import 'View/Deshboard/job_Alert.dart';
import 'View/Deshboard/DriverDeshboard/Booking/FareMeter/fare_Controller.dart';


/// ============================================================
/// MAIN
/// ============================================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ============================================================
  // GET STORAGE
  // ============================================================

  try {
    await GetStorage.init();
  } catch (e) {
    debugPrint("GetStorage init error: $e");
  }

  // ============================================================
  // FIREBASE
  // ============================================================

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: ConfigFirebaseConfig.platformOptions,
      );
    }
  } catch (e) {
    debugPrint("Firebase init error: $e");
  }

  // ============================================================
  // NETWORK CONTROLLER
  // ============================================================

  Get.put(
    NetworkController(),
    permanent: true,
  );

  // ============================================================
  // FIREBASE BACKGROUND HANDLER
  // ============================================================

  try {
    FirebaseMessaging.onBackgroundMessage(
      firebaseMessagingBackgroundHandler,
    );
  } catch (e) {
    debugPrint("Firebase background handler error: $e");
  }

  // ============================================================
  // LOCAL NOTIFICATIONS INITIALIZATION
  // ============================================================

  try {
    await initNotifications();
  } catch (e) {
    debugPrint("initNotifications error: $e");
  }

  // ============================================================
  // FIREBASE NOTIFICATION PERMISSION
  // ============================================================

  try {
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  } catch (e) {
    debugPrint("Firebase messaging options error: $e");
  }

  // ============================================================
  // ORIENTATION
  // ============================================================

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // ============================================================
  // ENVIRONMENT
  // ============================================================

  const String environment = String.fromEnvironment(
    'ENVIRONMENT',
    defaultValue: Environment.production,
  );

  Environment().initConfig(environment);

  // ============================================================
  // GETX CONTROLLERS
  // ============================================================

  Get.put(ThemeController());
  Get.put(AmountController());
  Get.put(AuthController());
  Get.put(TimerController());

  // ============================================================
  // RUN APP
  // ============================================================

  runApp(const MyApp());
}


/// ============================================================
/// APP
/// ============================================================

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}


/// ============================================================
/// APP STATE
/// ============================================================

class _MyAppState extends State<MyApp> {

  /// ------------------------------------------------------------
  /// Duplicate notification blocker
  /// ------------------------------------------------------------

  final Set<String> _handledMessages = <String>{};

  @override
  void initState() {
    super.initState();

    _initNotifications();
  }


  /// ============================================================
  /// INITIALIZE NOTIFICATIONS
  /// ============================================================

  void _initNotifications() {

    // ==========================================================
    // LOCAL NOTIFICATION INITIALIZATION
    // ==========================================================

    flutterLocalNotificationsPlugin.initialize(
      initializationSettings,

      // Local notification tap
      onDidReceiveNotificationResponse:
      onSelectNotification,

      // Background local notification tap
      onDidReceiveBackgroundNotificationResponse:
      notificationTapBackground,
    );


    // ==========================================================
    // TERMINATED STATE
    // ==========================================================
    //
    // iOS:     iOS apna navigation khud handle karta hai via
    //           onSelectNotification (local notification payload).
    //           DO NOT CHANGE iOS behavior.
    //
    // Android: FCM system notification tap => getInitialMessage
    //           => navigate.
    //
    // ⚠️ TIMING FIX:
    // getInitialMessage() initState mein call hoti hai lekin
    // GetMaterialApp ka navigator abhi build nahi hua hota.
    // Isliye addPostFrameCallback + delay se ensure kiya ke
    // navigator ready ho jaye pehle navigation se.
    // ==========================================================

    WidgetsBinding.instance.addPostFrameCallback((_) {
      FirebaseMessaging.instance
          .getInitialMessage()
          .then((RemoteMessage? message) {

        if (message != null) {

          print(
            "🔥 APP OPENED FROM TERMINATED NOTIFICATION",
          );

          print(
            "🔥 Data: ${message.data}",
          );

          // Small delay to ensure GetMaterialApp router is mounted
          Future.delayed(const Duration(milliseconds: 500), () {
            _navigateIfNotHandled(message, isNotificationTap: true);
          });
        }
      });
    });


    // ==========================================================
    // FOREGROUND MESSAGE
    // ==========================================================
    //
    // Jab app already open hai aur notification aati hai.
    //
    // iOS:     setForegroundNotificationPresentationOptions se
    //           banner automatically show hota hai. noti() iOS
    //           par return kar deta hai (no duplicate banner).
    //           Navigation: _navigateIfNotHandled() — same as iOS.
    //
    // Android: Auto-navigate hoti hai. Local notification tray
    //           mein STORE NAHI karte (stale tap issue fix).
    //
    // ==========================================================F

    FirebaseMessaging.onMessage.listen(
          (RemoteMessage message) {

        print(
          "🔥 FOREGROUND NOTIFICATION RECEIVED",
        );

        print(
          "🔥 Data: ${message.data}",
        );


        // ======================================================
        // GET NOTIFICATION TYPE
        // ======================================================

        final String? notificationType =
        message.data['type']?.toString();


        print(
          "🔥 Foreground notification type: $notificationType",
        );


        // ======================================================
        // SHOW NOTIFICATION BANNER
        // ======================================================
        //
        // iOS:
        //   noti() returns early — APNs shows the system banner.
        //   iOS behavior is UNCHANGED.
        //
        // Android:
        //   ✅ noti() call karo — banner + sound show hoga.
        //
        //   Problem (pehle): noti() notification tray mein STORE
        //   karta tha. Driver job accept kare, purani notification
        //   tap kare → JobAlertScreen dobara khulti → "Go to Dashboard"
        //
        //   Fix (ab): noti() call karo (banner/sound ke liye) LEKIN
        //   8 seconds baad auto-cancel karo — tray se remove ho jaye.
        //   Yeh exactly iOS jaisa behavior hai:
        //   iOS APNs banner show hota hai phir dismiss ho jata hai.
        //   Android par bhi same karte hain.
        //

        noti(message.notification, message.data);

        // Android foreground: Banner show hone ke baad tray se remove
        // karo taake purani notification tap nahi ho sake.
        // iOS par noti() early return karta hai, cancelAll() noop hoga.
        if (Platform.isAndroid &&
            notificationType != 'SIN_BIN_UPDATE' &&
            notificationType != 'FORCED_LOGOUT_UPDATE' &&
            notificationType != 'END_BREAK_STATUS') {
          // 8 seconds: enough for banner to show + sound to play,
          // but removes it before user can tap it after accepting job.
          Future.delayed(const Duration(seconds: 8), () {
            flutterLocalNotificationsPlugin.cancelAll();
          });
        }


        // ======================================================
        // AUTOMATICALLY OPEN RELEVANT SCREEN
        // ======================================================
        //
        // iOS + Android: Auto-navigate to correct screen.
        //

        _navigateIfNotHandled(message, isNotificationTap: false);
      },
    );


    // ==========================================================
    // BACKGROUND NOTIFICATION TAP
    // ==========================================================
    //
    // iOS:     iOS tapped notifications go through
    //           onSelectNotification (local notification payload)
    //           which already handles navigation correctly.
    //           DO NOT add navigation here for iOS.
    //
    // Android: When app is in background and user taps the FCM
    //           system tray notification, onMessageOpenedApp fires.
    //           onSelectNotification does NOT fire for system
    //           FCM notifications on Android.
    //           Therefore, Android NEEDS navigation here.
    //
    // ==========================================================

    FirebaseMessaging.  onMessageOpenedApp.listen(
          (RemoteMessage message) {

        print(
          "🔥 BACKGROUND NOTIFICATION TAPPED",
        );

        print(
          "🔥 Data: ${message.data}",
        );


        // ======================================================
        // ANDROID-ONLY: Navigate on background notification tap
        // ======================================================
        //
        // iOS: Do nothing here — iOS handles tap navigation via
        //       onSelectNotification. Disturbing iOS is NOT allowed.
        //
        // Android: Navigate exactly like iOS onSelectNotification does.
        //

        if(Platform.isAndroid) {
          print(
            "🤖 Android background tap → navigating",
          );

          // ⚠️ TIMING FIX:
          // onMessageOpenedApp fires jab app background se resume
          // hoti hai. Is waqt GetMaterialApp navigator mount nahi
          // hota. Delay se ensure karo ke router ready ho.
          Future.delayed(const Duration(milliseconds: 500), () {
            _navigateIfNotHandled(message, isNotificationTap: true);
          });
        } else {
          print(
            "🍎 iOS background tap → handled by onSelectNotification. Skipping.",
          );
        }
      },
    );
  }


  /// ============================================================
  /// DUPLICATE MESSAGE GUARD
  /// ============================================================

  bool _isDuplicateMessage(RemoteMessage message) {

    // ==========================================================
    // FIRST PRIORITY = FIREBASE MESSAGE ID
    // ==========================================================

    String msgId = message.messageId ?? '';


    // ==========================================================
    // FALLBACK MESSAGE ID
    // ==========================================================

    if (msgId.isEmpty) {

      final String bookingId =
          message.data['booking_id']?.toString() ?? '';

      final String type =
          message.data['type']?.toString() ?? '';

      final String breakStatus =
          message.data['break_status']?.toString() ?? '';

      msgId =
      '$type-$bookingId-$breakStatus-${message.sentTime?.millisecondsSinceEpoch ?? ''}';
    }


    // ==========================================================
    // DUPLICATE CHECK
    // ==========================================================

    if (_handledMessages.contains(msgId)) {

      print(
        "⚠️ DUPLICATE NOTIFICATION BLOCKED: $msgId",
      );

      return true;
    }


    // ==========================================================
    // SAVE MESSAGE
    // ==========================================================

    _handledMessages.add(msgId);


    // ==========================================================
    // LIMIT MEMORY
    // ==========================================================

    if (_handledMessages.length > 100) {

      _handledMessages.remove(
        _handledMessages.first,
      );
    }


    print(
      "✅ NEW NOTIFICATION ACCEPTED: $msgId",
    );

    return false;
  }


  /// ============================================================
  /// NAVIGATION HANDLER
  /// ============================================================

  Future<void> _navigateIfNotHandled(
      RemoteMessage message, {
      bool isNotificationTap = false,
  }) async {

    print(
      "🔥 _navigateIfNotHandled TRIGGERED",
    );

    print(
      "🔥 Notification Data: ${message.data}",
    );


    // ==========================================================
    // DUPLICATE CHECK
    // ==========================================================

    if (_isDuplicateMessage(message)) {

      print(
        "⚠️ Navigation skipped because notification is duplicate",
      );

      return;
    }


    // ==========================================================
    // GET BOOKING ID (Supports booking_id, job_id, and id)
    // ==========================================================

    String? bookingId;

    final dynamic rawBookingId =
        message.data['booking_id'] ??
        message.data['job_id'] ??
        message.data['id'];

    if (rawBookingId != null) {

      bookingId =
          rawBookingId.toString();
    }


    // ==========================================================
    // BOOKING JSON FALLBACK
    // ==========================================================

    if ((bookingId == null || bookingId.isEmpty) &&
        message.data['booking'] != null) {

      try {

        final dynamic bookingData =
        message.data['booking'];

        dynamic decodedBooking;

        if (bookingData is String) {

          decodedBooking =
              jsonDecode(bookingData);

        } else {

          decodedBooking =
              bookingData;
        }


        if (decodedBooking is Map) {

          bookingId =
              decodedBooking['id']?.toString() ??
              decodedBooking['booking_id']?.toString() ??
              decodedBooking['job_id']?.toString();
        }

      } catch (e) {

        print(
          "❌ Error decoding booking JSON: $e",
        );
      }
    }


    // ==========================================================
    // OTHER DATA
    // ==========================================================

    final String? breakStatus =
    message.data['break_status']?.toString();

    final String? notificationType =
    message.data['type']?.toString();


    print(
      "🔥 bookingId: $bookingId",
    );

    print(
      "🔥 breakStatus: $breakStatus",
    );

    print(
      "🔥 notificationType: $notificationType",
    );

    print(
      "🔥 messageId: ${message.messageId}",
    );


    // ==========================================================
    // CONDITION 0
    // SIN_BIN_UPDATE
    // ==========================================================

    if (notificationType == "SIN_BIN_UPDATE") {
      print(
        "🚫 SIN_BIN_UPDATE notification received. Doing nothing.",
      );
      return;
    }

    if (notificationType == "DRIVER_NOPICKUP_BOOKING_REJECTED") {
      print(
        "🚫 DRIVER_NOPICKUP_BOOKING_REJECTED notification received. Doing nothing.",
      );
      return;
    }

    if (notificationType == "DRIVER_RECOVER_BOOKING_REJECTED") {
      print(
        "🚫 DRIVER_RECOVER_BOOKING_REJECTED notification received. Doing nothing.",
      );
      return;
    }

    if (notificationType == "NO_PICKUP_BOOKING") {
      print(
        "🚕 NO_PICKUP_BOOKING notification received. Checking FOB status before navigating.",
      );
      await checkDriverFobAndNavigate(
        fallbackBookingId: bookingId,
      );
      return;
    }


    if ((notificationType ?? '').toUpperCase().trim() == "NO_SHOW_UPDATE") {
      print(
        "🚫 NO_SHOW_UPDATE notification received. Navigating to Dashboard.",
      );
      handleNoShowUpdate();
      return;
    }

    if ((notificationType ?? '').toUpperCase().trim() == "COMPLETE_BOOKING_UPDATE") {
      print(
        "🏁 COMPLETE_BOOKING_UPDATE notification received. Navigating based on job type.",
      );
      await handleCompleteBookingUpdate(message.data);
      return;
    }

    if ((notificationType ?? '').toUpperCase().trim() == "BOOKING_PAYMENT_RECEIVED") {
      print(
        "💳 BOOKING_PAYMENT_RECEIVED notification received.",
      );
      handleBookingPaymentReceivedNotification(
        Map<String, dynamic>.from(message.data),
        fallbackBody: message.notification?.body,
      );
      return;
    }

    if ((notificationType ?? '').toUpperCase().trim() == "FORCED_LOGOUT_UPDATE") {
      print(
        "🔒 FORCED_LOGOUT_UPDATE notification received. Logging out automatically.",
      );
      await handleForcedLogout();
      return;
    }

    final bool isEndBreak = (notificationType ?? '').toUpperCase().trim() == "END_BREAK_STATUS" ||
        (breakStatus ?? '').toUpperCase().trim() == "END_BREAK_STATUS";

    if (isEndBreak) {
      print(
        "☕ END_BREAK_STATUS notification received. Ending break via endBreakApi.",
      );
      await handleEndBreakStatus();
      return;
    }

    if (notificationType == "RECOVER_BOOKING") {
      print(
        "🔄 RECOVER_BOOKING notification received. Checking FOB status before navigating.",
      );

      await checkDriverFobAndNavigate(
        fallbackBookingId: bookingId,
        showRecoveryDialogOnDashboard: true,
      );

      return;
    }
    //
    // ==========================================================
    // BOOKING_UPDATE / BOOKING_UPDATED
    // Refresh active ride screen (RideInfoScreen / RideInfoFareMeter / FareMeterScreen)
    // without navigating away to JobAlertScreenn!
    // ==========================================================

    final bool isBookingUpdate =
        (notificationType ?? '').toUpperCase().trim() == "BOOKING_UPDATE" ||
        (notificationType ?? '').toUpperCase().trim() == "BOOKING_UPDATED";

    if (isBookingUpdate) {
      print(
        "🔄 BOOKING_UPDATE notification received. Data: ${message.data}",
      );

      final String currentRoute = Get.currentRoute;
      final bool isOnFareMeterScreen =
          currentRoute == Routes.fareMeterScreen ||
          currentRoute.toLowerCase().contains('faremeterscreen');
      final bool isOnRideScreen = currentRoute == Routes.rideInfoScreen ||
          currentRoute == Routes.RideInfoFareMeter ||
          currentRoute.toLowerCase().contains('rideinfo') ||
          isOnFareMeterScreen;

      print(
        "🔄 BOOKING_UPDATE: currentRoute = $currentRoute, isOnRideScreen = $isOnRideScreen, isOnFareMeterScreen = $isOnFareMeterScreen",
      );

      if (isOnRideScreen) {
        if (Get.isRegistered<FareController>()) {
          final fareController = Get.find<FareController>();
          final String? activeBookingId =
              fareController.getNotificationJobModelById?.booking?.id?.toString();
          final String? targetId =
              (bookingId != null && bookingId.isNotEmpty) ? bookingId : activeBookingId;

          if (targetId != null && targetId.isNotEmpty) {
            if (isOnFareMeterScreen) {
              print(
                "🔄 BOOKING_UPDATE: Updating pickup/via/dropoff only on FareMeterScreen for bookingId: $targetId",
              );
              await fareController.refreshRouteLocationsOnly(targetId);
              BotToast.showText(
                text: "Route locations have been updated",
                duration: const Duration(seconds: 3),
              );
            } else {
              print(
                "🔄 BOOKING_UPDATE: Refreshing active ride screen for bookingId: $targetId",
              );
              await fareController.GetJobBYNotification(targetId);
              BotToast.showText(
                text: "Booking details has been  updated",
                duration: const Duration(seconds: 3),
              );
            }
          }
        }
        return;
      }

      // If NOT currently on ride info screen:
      if (isNotificationTap) {
        print(
          "🔄 BOOKING_UPDATE tapped outside ride screen -> Checking FOB and navigating to active ride",
        );
        await checkDriverFobAndNavigate(
          fallbackBookingId: bookingId,
        );
      } else {
        print(
          "🔄 BOOKING_UPDATE received in foreground outside ride screen -> Toast only, no navigation",
        );
        BotToast.showText(
          text: "Your Booking Detail Has Been Updated",
          duration: const Duration(seconds: 3),
        );
      }
      return;
    }


    // ==========================================================
    // CONDITION 2
    // BREAK ACCEPTED
    // ==========================================================

    if (breakStatus == "Accepted") {

      print(
        "🟢 Break Accepted notification received",
      );


      // --------------------------------------------------------
      // Already on BreakScreen?
      // --------------------------------------------------------

      if (Get.currentRoute == Routes.BreakScreen) {

        print(
          "⚠️ Already on BreakScreen",
        );

        return;
      }


      // --------------------------------------------------------
      // Open Break Screen
      // --------------------------------------------------------

      Get.toNamed(
        Routes.BreakScreen,
      );

      return;
    }


    // ==========================================================
    // CONDITION 3
    // NORMAL JOB
    // ==========================================================

    if (bookingId == null ||
        bookingId.isEmpty) {

      print(
        "⚠️ No bookingId found. Navigation cancelled.",
      );

      return;
    }


    // ==========================================================
    // CHECK IF ALREADY ON JOB ALERT SCREEN
    // ==========================================================

    if (Get.currentRoute ==
        "/JobAlertScreenn") {

      print(
        "⚠️ Already on JobAlertScreenn",
      );

      return;
    }


    // ==========================================================
    // OPEN JOB ALERT
    // ==========================================================

    print(
      "🚕 Opening JobAlertScreenn",
    );

    Get.to(
          () => const JobAlertScreenn(),
      arguments: {
        'booking_id': bookingId,
      },
    );
  }


  /// ============================================================
  /// BUILD
  /// ============================================================

  @override
  Widget build(
      BuildContext context,
      ) {

    final ThemeController controller =
    Get.find<ThemeController>();


    return Obx(
          () => GetMaterialApp(

        debugShowCheckedModeBanner: false,

        title: 'Driver App',

        theme: controller.theme,

        initialRoute: AppPages.initial,

        getPages: AppPages.routes,

        navigatorObservers: [
          BotToastNavigatorObserver(),
        ],

        builder: (
            BuildContext context,
            Widget? child,
            ) {

          child =
              BotToastInit()(
                context,
                child,
              );

          child =
              EasyLoading.init()(
                context,
                child,
              );


          return ScrollConfiguration(
            behavior: MyBehavior(),
            child: child!,
          );
        },
      ),
    );
  }
}


/// ============================================================
/// CUSTOM SCROLL BEHAVIOR
/// ============================================================

class MyBehavior extends ScrollBehavior {

  @override
  Widget buildOverscrollIndicator(
      BuildContext context,
      Widget child,
      ScrollableDetails details,
      ) {

    return child;
  }
}

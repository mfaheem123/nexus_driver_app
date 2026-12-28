// // ignore_for_file: unnecessary_new, unnecessary_brace_in_string_interps
// import 'dart:convert';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:get_storage/get_storage.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'Routes/app_pages.dart';
// import 'View/firebase_config.dart';
//
// const AndroidInitializationSettings initializationSettingsAndroid =
// AndroidInitializationSettings('ic_launcher');
//
// /// Note: permissions aren't requested here just to demonstrate that can be
// /// done later
// final DarwinInitializationSettings initializationSettingsIOS =
// DarwinInitializationSettings(
//   requestAlertPermission: false,
//   requestBadgePermission: false,
//   requestSoundPermission: false,
// );
//
// final InitializationSettings initializationSettings = InitializationSettings(
//   android: initializationSettingsAndroid,
//   iOS: initializationSettingsIOS,
// );
//
// @pragma('vm:entry-point')
// Future<void> firebaseMessagingBackgroundHandler(RemoteMessage? message) async {
//   print(message);
//   print('messageee');
//   // If you're going to use other Firebase services in the background, such as Firestore,
//   // make sure you call `initializeApp` before using other Firebase services.
//   WidgetsFlutterBinding.ensureInitialized();
//   await GetStorage.init();
//   await Firebase.initializeApp(
//     options: ConfigFirebaseConfig.platformOptions,
//   );
//
//   // if(message != null){
//   //   final de = message.data;
//   //   if (de['type'] == 'add_friend') {
//   //     Get.toNamed(Routes.viewOtherProfileScreen,
//   //         arguments: {'userId': int.parse(de['sender_id'])});
//   //   } else if (de['type'] == 'accept_friend') {
//   //     Get.toNamed(Routes.viewOtherProfileScreen,
//   //         arguments: {'userId': int.parse(de['sender_id'])});
//   //   } else if (de['type'] == 'post_comment') {
//   //     Get.to(CommentsScreen(
//   //       postData: int.parse(de['related_id']),
//   //       backButton: true,
//   //     ));
//   //   } else if (de['type'] == 'post_like') {
//   //     Get.toNamed(Routes.notificationPageShow, arguments: {
//   //       'postId': int.parse(de['related_id']),
//   //       "back": false,
//   //     });
//   //   } else if (de['type'] == 'share_post') {
//   //     Get.toNamed(Routes.notificationPageShow, arguments: {
//   //       'postId': int.parse(de['related_id']),
//   //       "back": false,
//   //     });
//   //   }
//   // }
// }
//
// /// Create a [AndroidNotificationChannel] for heads up notifications
// late AndroidNotificationChannel channel;
//
// /// Initialize the [FlutterLocalNotificationsPlugin] package.
// late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;
//
// void notificationTapBackground(
//     NotificationResponse notificationResponse) async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await GetStorage.init();
//   await Firebase.initializeApp(
//     options: ConfigFirebaseConfig.platformOptions,
//   );
//   if (notificationResponse.input?.isNotEmpty ?? false) {
//     // ignore: avoid_print
//     print('notification action tapped with input: ${notificationResponse.input}');
//   }
//   onTapBackground(notificationResponse);
//   // handle action
// }
//
// Future<dynamic> onTapBackground(NotificationResponse payload) async {
//   var de = json.decode(payload.payload!);
//   print(de);
// }
//
// // noti(notification, data) {
// //   flutterLocalNotificationsPlugin.show(
// //       notification.hashCode,
// //       notification.title,
// //       notification.body,
// //       NotificationDetails(
// //         android: AndroidNotificationDetails(
// //           channel.id,
// //           channel.name,
// //           priority: Priority.max,
// //           channelDescription: channel.description,
// //           playSound: true,
// //           enableVibration: true,
// //           // icon: 'ic_launcher',
// //         ),
// //       ),
// //     payload: data == null ? '' : (data is String ? data : jsonEncode(data)),
// //     // payload: action
// //   );
// // }
// noti(notification, data) {
//   flutterLocalNotificationsPlugin.show(
//     notification.hashCode,
//     notification.title ?? '',
//     notification.body ?? '',
//     NotificationDetails(
//       android: AndroidNotificationDetails(
//         channel.id,
//         channel.name,
//         channelDescription: channel.description,
//         priority: Priority.max,
//         playSound: true,
//         enableVibration: true,
//         icon: '@mipmap/ic_launcher', // Make sure this exists in Android
//       ),
//     ),
//     // payload must be a non-null String
//     payload: data == null ? '' : (data is String ? data : jsonEncode(data)),
//   );
// }
// Future<void> onSelectNotification(NotificationResponse response) async {
//   if (response.payload == null || response.payload!.isEmpty) return;
//
//   try {
//     final data = jsonDecode(response.payload!);
//
//     // booking ke andar id
//     final bookingId = data['booking'] != null
//         ? jsonDecode(data['booking'])['id']?.toString()
//         : null;
//
//     if (bookingId == null) {
//       debugPrint("❌ bookingId not found in payload");
//       return;
//     }
//
//     debugPrint("✅ bookingId: $bookingId");
//
//     Get.offAllNamed(Routes.  JobAlertScreenn, arguments: {'booking_id': bookingId});
//   } catch (e) {
//     debugPrint("Payload decode error: $e");
//   }
// }
//



// ignore_for_file: unnecessary_new, unnecessary_brace_in_string_interps
import 'dart:convert';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:http/http.dart' as http;
import 'package:driver_app_alpha/Component/Network/API.dart';
import 'package:driver_app_alpha/Component/Network/baseUrl.dart';
import 'Routes/app_pages.dart';
import 'View/firebase_config.dart';
import 'View/Deshboard/DriverDeshboard/Booking/FareMeter/fare_Controller.dart';
import 'View/Deshboard/DriverDeshboard/DriverDeshboard/controller/controller.dart';

/// 🔔 ANDROID INIT
const AndroidInitializationSettings initializationSettingsAndroid =
AndroidInitializationSettings('@mipmap/ic_launcher');

final DarwinInitializationSettings initializationSettingsIOS =
DarwinInitializationSettings(
  requestAlertPermission: true,
  requestBadgePermission: true,
  requestSoundPermission: true,
);

final InitializationSettings initializationSettings = InitializationSettings(
  android: initializationSettingsAndroid,
  iOS: initializationSettingsIOS,
);

/// 🔊 NOTIFICATION CHANNELS
late AndroidNotificationChannel soundChannel;
late AndroidNotificationChannel silentChannel;
late AndroidNotificationChannel channel; // Backward compatibility alias

/// 🔔 LOCAL NOTIFICATION PLUGIN
late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage? message) async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: ConfigFirebaseConfig.platformOptions,
    );
  }

  if (message?.notification != null) {
    noti(message!.notification, message.data);
  }
}

/// 🔔 INIT NOTIFICATIONS (CALL FROM main())
Future<void> initNotifications() async {
  flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  soundChannel = const AndroidNotificationChannel(
    'job_sound_channel_v2',
    'Job Sound Notifications',
    description: 'Used for new and FOB booking notifications with sound',
    importance: Importance.max,
    playSound: true,
    sound: RawResourceAndroidNotificationSound('notification_sound'),
  );

  silentChannel = const AndroidNotificationChannel(
    'silent_updates_channel_v2',
    'General Updates',
    description: 'Used for status updates and silent notifications',
    importance: Importance.high,
    playSound: false,
    enableVibration: false,
  );

  channel = soundChannel;

  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: onSelectNotification,
    onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
  );

  final androidImplementation = flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
      AndroidFlutterLocalNotificationsPlugin>();

  await androidImplementation?.createNotificationChannel(soundChannel);
  await androidImplementation?.createNotificationChannel(silentChannel);
}

/// 🔔 BACKGROUND TAP
void notificationTapBackground(
    NotificationResponse notificationResponse) async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: ConfigFirebaseConfig.platformOptions,
    );
  }
  onTapBackground(notificationResponse);
}

Future<dynamic> onTapBackground(NotificationResponse payload) async {
  if (payload.payload == null || payload.payload!.isEmpty) return;
  var de = json.decode(payload.payload!);
  debugPrint(de.toString());
}

/// 🔔 SHOW NOTIFICATION (WITH SOUND)
noti(notification, data) {
  String title = '';
  String body = '';

  if (notification != null) {
    title = notification.title ?? '';
    body = notification.body ?? '';
  }
  if (title.isEmpty && (data != null && data is Map)) {
    title = data['title']?.toString() ?? data['heading']?.toString() ?? '';
    body = data['body']?.toString() ?? data['message']?.toString() ?? '';
  }

  final String? notificationType = (data != null && data is Map) ? data['type']?.toString() : null;

  if (title.isEmpty && (notificationType ?? '').toUpperCase().trim() == 'BOOKING_UPDATE') {
    title = "Booking Updated";
    body = "Job details have been updated.";
  }

  int id = notification?.hashCode ?? DateTime.now().millisecondsSinceEpoch.remainder(100000);

  if ((notificationType ?? '').toUpperCase().trim() == 'FORCED_LOGOUT_UPDATE') {
    BotToast.showText(
      text: body.isNotEmpty
          ? body
          : (title.isNotEmpty ? title : "Your account has been logged out"),
      duration: const Duration(seconds: 4),
    );
    return;
  }

  final bool isEndBreak = (notificationType ?? '').toUpperCase().trim() == 'END_BREAK_STATUS' ||
      (data != null && data is Map && (data['break_status']?.toString() ?? '').toUpperCase().trim() == 'END_BREAK_STATUS');

  if (isEndBreak) {
    BotToast.showText(
      text: body.isNotEmpty
          ? body
          : (title.isNotEmpty ? title : "Break has ended"),
      duration: const Duration(seconds: 4),
    );
    return;
  }

  if (notificationType == 'SIN_BIN_UPDATE') {
    BotToast.showCustomNotification(
      duration: const Duration(seconds: 5),
      toastBuilder: (cancelFunc) {
        return SafeArea(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFDC2626),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                // Nothing happens when tapped on this notification banner
              },
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (title.isNotEmpty)
                          Text(
                            title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        if (body.isNotEmpty) ...[
                          if (title.isNotEmpty) const SizedBox(height: 4),
                          Text(
                            body,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    // ⚠️ Return here: SIN_BIN_UPDATE sirf BotToast dikhata hai.
    // Local notification tray mein store nahi karna — warna user
    // baad mein tap karey to wrong screen khulti hai.
    return;
  }

  if (Platform.isIOS) {
    // On iOS, APNs automatically presents the foreground notification banner
    // via setForegroundNotificationPresentationOptions.
    // Showing a local notification here creates a duplicate 2nd notification on iOS.
    return;
  }

  // ============================================================
  // SOUND CONTROL
  // ============================================================
  //
  // Sound aur vibration sirf NEW_BOOKING aur FOB_BOOKING ke liye.
  // Baaki sab types silent banner dikhate hain — koi sound nahi.
  //
  final bool shouldPlaySound =
      notificationType == 'NEW_BOOKING' ||
      notificationType == 'FOB_BOOKING';

  final AndroidNotificationChannel targetChannel =
      shouldPlaySound ? soundChannel : silentChannel;

  flutterLocalNotificationsPlugin.show(
    id,
    title,
    body,
    NotificationDetails(
      android: Platform.isAndroid
          ? AndroidNotificationDetails(
              targetChannel.id,
              targetChannel.name,
              channelDescription: targetChannel.description,
              importance: shouldPlaySound ? Importance.max : Importance.high,
              priority: shouldPlaySound ? Priority.high : Priority.defaultPriority,
              playSound: shouldPlaySound,
              enableVibration: shouldPlaySound,
              sound: shouldPlaySound
                  ? const RawResourceAndroidNotificationSound('notification_sound')
                  : null,
              icon: '@mipmap/ic_launcher',
            )
          : null,
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: shouldPlaySound,
      ),
    ),
    payload: data == null ? '' : jsonEncode(data),
  );
}


// noti(notification, data) {
//   // Check karein ke status 'fob' hai ya nahi (Aap apne backend ke key ke mutabiq 'status' change kar sakte hain)
//   bool isFob = data != null && data['booking_status'] == 'fob';
//
//   List<AndroidNotificationAction>? notificationActions;
//
//   if (isFob) {
//     notificationActions = [
//       const AndroidNotificationAction(
//         'accept_action',
//         'Accept',
//         showsUserInterface: true,
//       ),
//       const AndroidNotificationAction(
//         'reject_action',
//         'Reject',
//         showsUserInterface: true,
//       ),
//
//     ];
//   }
//
//   flutterLocalNotificationsPlugin.show(
//     notification.hashCode,
//     notification.title ?? '',
//     notification.body ?? '',
//     NotificationDetails(
//       android: AndroidNotificationDetails(
//         channel.id,
//         channel.name,
//         channelDescription: channel.description,
//         importance: Importance.max,
//         priority: Priority.high,
//         playSound: true,
//         enableVibration: true,
//         sound: const RawResourceAndroidNotificationSound('notification_sound'),
//         icon: '@mipmap/ic_launcher',
//         // Yahan actions add ho rahe hain
//         actions: notificationActions,
//       ),
//     ),
//     payload: data == null ? '' : jsonEncode(data),
//   );
// }
/// 🔔 ON TAP NOTIFICATION
Future<void> onSelectNotification(NotificationResponse response) async {
  if (response.payload == null || response.payload!.isEmpty) return;

  try {
    final data = jsonDecode(response.payload!);

    final String? notificationType = data['type']?.toString();
    if (notificationType == 'SIN_BIN_UPDATE') {
      debugPrint("🚫 SIN_BIN_UPDATE notification tapped. Doing nothing.");
      return;
    }

    if (notificationType == 'DRIVER_NOPICKUP_BOOKING_REJECTED') {
      debugPrint("🚫 DRIVER_NOPICKUP_BOOKING_REJECTED notification tapped. Doing nothing.");
      return;
    }

    if (notificationType == 'DRIVER_RECOVER_BOOKING_REJECTED') {
      debugPrint("🚫 DRIVER_RECOVER_BOOKING_REJECTED notification tapped. Doing nothing.");
      return;
    }

    if (notificationType == 'NO_PICKUP_BOOKING') {
      debugPrint("🚕 NO_PICKUP_BOOKING notification tapped. Checking FOB status before navigating.");
      await checkDriverFobAndNavigate(
        fallbackBookingId: data['booking_id']?.toString(),
      );
      return;
    }

    if (notificationType == 'RECOVER_BOOKING') {
      debugPrint("🔄 RECOVER_BOOKING notification tapped. Checking FOB status before navigating.");
      await checkDriverFobAndNavigate(
        fallbackBookingId: data['booking_id']?.toString(),
        showRecoveryDialogOnDashboard: true,
      );
      return;
    }

    if ((notificationType ?? '').toUpperCase().trim() == 'NO_SHOW_UPDATE') {
      debugPrint("🚫 NO_SHOW_UPDATE notification tapped. Navigating to Dashboard.");
      handleNoShowUpdate();
      return;
    }

    if ((notificationType ?? '').toUpperCase().trim() == 'COMPLETE_BOOKING_UPDATE') {
      debugPrint("🏁 COMPLETE_BOOKING_UPDATE notification tapped. Handling navigation.");
      await handleCompleteBookingUpdate(data);
      return;
    }

    if ((notificationType ?? '').toUpperCase().trim() == 'BOOKING_PAYMENT_RECEIVED') {
      debugPrint("💳 BOOKING_PAYMENT_RECEIVED notification tapped.");
      handleBookingPaymentReceivedNotification(
        Map<String, dynamic>.from(data),
      );
      return;
    }

    if ((notificationType ?? '').toUpperCase().trim() == 'FORCED_LOGOUT_UPDATE') {
      debugPrint("🔒 FORCED_LOGOUT_UPDATE notification tapped. Handling forced logout.");
      await handleForcedLogout();
      return;
    }

    final bool isEndBreak = (notificationType ?? '').toUpperCase().trim() == 'END_BREAK_STATUS' ||
        (data['break_status']?.toString() ?? '').toUpperCase().trim() == 'END_BREAK_STATUS';

    if (isEndBreak) {
      debugPrint("☕ END_BREAK_STATUS notification tapped. Calling endBreakApi.");
      await handleEndBreakStatus();
      return;
    }

    final bool isBookingUpdate = (notificationType ?? '').toUpperCase().trim() == 'BOOKING_UPDATE' ||
        (notificationType ?? '').toUpperCase().trim() == 'BOOKING_UPDATED';

    if (isBookingUpdate) {
      debugPrint("🔄 BOOKING_UPDATE notification tapped. Data: $data");
      final String currentRoute = Get.currentRoute;
      final bool isOnFareMeterScreen =
          currentRoute == Routes.fareMeterScreen ||
          currentRoute.toLowerCase().contains('faremeterscreen');
      final bool isOnRideScreen = currentRoute == Routes.rideInfoScreen ||
          currentRoute == Routes.RideInfoFareMeter ||
          currentRoute.toLowerCase().contains('rideinfo') ||
          isOnFareMeterScreen;

      String? targetBookingId = data['booking_id']?.toString() ??
          data['job_id']?.toString() ??
          data['id']?.toString();

      if ((targetBookingId == null || targetBookingId.isEmpty) && data['booking'] != null) {
        try {
          final dynamic b = data['booking'] is String ? jsonDecode(data['booking']) : data['booking'];
          if (b is Map) {
            targetBookingId = b['id']?.toString() ?? b['booking_id']?.toString() ?? b['job_id']?.toString();
          }
        } catch (_) {}
      }

      if (isOnRideScreen) {
        if (Get.isRegistered<FareController>()) {
          final fareController = Get.find<FareController>();
          final String? activeBookingId =
              fareController.getNotificationJobModelById?.booking?.id?.toString();
          final String? targetId =
              (targetBookingId != null && targetBookingId.isNotEmpty)
                  ? targetBookingId
                  : activeBookingId;

          if (targetId != null && targetId.isNotEmpty) {
            if (isOnFareMeterScreen) {
              debugPrint("🔄 BOOKING_UPDATE: Updating pickup/via/dropoff only on FareMeterScreen for bookingId: $targetId");
              await fareController.refreshRouteLocationsOnly(targetId);
              BotToast.showText(
                text: "Route locations have been updated",
                duration: const Duration(seconds: 3),
              );
            } else {
              debugPrint("🔄 BOOKING_UPDATE: Refreshing active ride screen for bookingId: $targetId");
              await fareController.GetJobBYNotification(targetId);
              BotToast.showText(
                text: "Booking has been Updated updated",
                duration: const Duration(seconds: 3),
              );
            }
          }
        }
        return;
      }

      debugPrint("🔄 BOOKING_UPDATE tapped outside ride screen -> Checking FOB and navigating");
      await checkDriverFobAndNavigate(fallbackBookingId: targetBookingId);
      return;
    }

    String? bookingId = data['booking_id']?.toString() ??
        data['job_id']?.toString() ??
        data['id']?.toString();
    if ((bookingId == null || bookingId.isEmpty) && data['booking'] != null) {
      try {
        final dynamic b = data['booking'] is String ? jsonDecode(data['booking']) : data['booking'];
        if (b is Map) {
          bookingId = b['id']?.toString() ?? b['booking_id']?.toString() ?? b['job_id']?.toString();
        }
      } catch (_) {}
    }

    if (bookingId == null) {
      debugPrint("❌ bookingId not found in payload");
      return;
    }

    debugPrint("✅ bookingId: $bookingId");

    Get.offAllNamed(
      Routes.JobAlertScreenn,
      arguments: {'booking_id': bookingId},
      );
  } catch (e) {
    debugPrint("Payload decode error: $e");
  }
}

/// 🔒 Handle FORCED_LOGOUT_UPDATE notification: Stop running meter, close dialogs, and log out automatically via logOutConfirmation
Future<void> handleForcedLogout() async {
  debugPrint("🔒 handleForcedLogout triggered -> logging out automatically via logOutConfirmation");

  // 1. Cancel active notifications from system tray
  try {
    await flutterLocalNotificationsPlugin.cancelAll();
  } catch (e) {
    debugPrint("Error canceling notifications in handleForcedLogout: $e");
  }

  // 2. Stop any running fare meter and clear state
  try {
    if (Get.isRegistered<FareController>()) {
      final fareController = Get.find<FareController>();
      fareController.stopMeter();
      fareController.clearMeterState();
    }
  } catch (e) {
    debugPrint("Error stopping meter in handleForcedLogout: $e");
  }

  // 3. Dismiss any open dialogs / bottom sheets
  try {
    if (Get.isDialogOpen == true) {
      Get.back();
    }
    if (Get.isBottomSheetOpen == true) {
      Get.back();
    }
  } catch (e) {
    debugPrint("Error dismissing dialogs/bottom sheets in handleForcedLogout: $e");
  }

  // 4. Resolve Deshboard controller and call logOutConfirmation()
  try {
    if (!Get.isRegistered<TimerController>()) {
      Get.put(TimerController());
    }

    final Deshboard deshboardController = Get.isRegistered<Deshboard>()
        ? Get.find<Deshboard>()
        : Get.put(Deshboard());

    await deshboardController.logOutConfirmation();
  } catch (e, stackTrace) {
    debugPrint("❌ Error in logOutConfirmation during handleForcedLogout: $e\n$stackTrace");
  } finally {
    // 5. Fallback safeguard: if driver is still not redirected to login screen or token is still present, clean up local session
    if (Get.currentRoute != Routes.loginScreen || Api().sp.read('token') != null) {
      try {
        Api().sp.remove('token');
        Api().sp.remove('id');
        Api().sp.write('NTG', true);
        if (Get.isRegistered<TimerController>()) {
          Get.find<TimerController>().logoutReset();
        }
      } catch (_) {}
      Get.offAllNamed(Routes.loginScreen);
    }
  }
}

/// ☕ Handle END_BREAK_STATUS notification: Stop countdown timer and call endBreakApi()
Future<void> handleEndBreakStatus() async {
  debugPrint("☕ handleEndBreakStatus triggered -> calling endBreakApi()");

  // 1. Dismiss any open dialogs / bottom sheets
  try {
    if (Get.isDialogOpen == true) {
      Get.back();
    }
    if (Get.isBottomSheetOpen == true) {
      Get.back();
    }
  } catch (e) {
    debugPrint("Error dismissing dialogs in handleEndBreakStatus: $e");
  }

  // 2. Resolve Deshboard controller and execute endBreakApi()
  try {
    if (!Get.isRegistered<TimerController>()) {
      Get.put(TimerController());
    }

    final Deshboard deshboardController = Get.isRegistered<Deshboard>()
        ? Get.find<Deshboard>()
        : Get.put(Deshboard());

    deshboardController.countdownTimer?.cancel();
    await deshboardController.endBreakApi();
  } catch (e, stackTrace) {
    debugPrint("❌ Error calling endBreakApi during handleEndBreakStatus: $e\n$stackTrace");
  } finally {
    // 3. Fallback safeguard: if driver is still on BreakScreen, ensure return to dashboard
    if (Get.currentRoute == Routes.BreakScreen) {
      Get.offAllNamed(Routes.driverDashboard);
    }
  }
}

/// 🔥 Handle NO_SHOW_UPDATE notification: Stop any running meter & navigate to Dashboard
void handleNoShowUpdate() {
  debugPrint("🚫 handleNoShowUpdate triggered -> navigating to Driver Dashboard");
  try {
    if (Get.isRegistered<FareController>()) {
      final fareController = Get.find<FareController>();
      fareController.stopMeter();
      fareController.clearMeterState();
    }
  } catch (e) {
    debugPrint("Error stopping meter in handleNoShowUpdate: $e");
  }

  // Dismiss any open dialogs/bottom sheets
  if (Get.isDialogOpen == true) {
    Get.back();
  }
  if (Get.isBottomSheetOpen == true) {
    Get.back();
  }

  Get.offAllNamed(Routes.driverDashboard);
}

/// Extracts `booking_id` / `job_id` / `id` (or nested `booking.id`) from notification payloads.
String? extractNotificationBookingId(Map<String, dynamic> data) {
  String? bookingId = data['booking_id']?.toString() ??
      data['job_id']?.toString() ??
      data['id']?.toString();
  if ((bookingId == null || bookingId.isEmpty) && data['booking'] != null) {
    try {
      final rawBooking = data['booking'];
      final dynamic decodedBooking =
          rawBooking is String ? jsonDecode(rawBooking) : rawBooking;
      if (decodedBooking is Map) {
        bookingId = decodedBooking['id']?.toString() ??
            decodedBooking['booking_id']?.toString() ??
            decodedBooking['job_id']?.toString();
      }
    } catch (e) {
      debugPrint("Error extracting booking ID: $e");
    }
  }
  return bookingId;
}

/// Marks Credit Card payment as received so the Submit button reappears without
/// navigating away from the fare collection screen.
void handleBookingPaymentReceivedNotification(
  Map<String, dynamic> data, {
  String? fallbackBody,
}) {
  final String? notificationBookingId = extractNotificationBookingId(data);

  if (Get.isRegistered<FareController>()) {
    Get.find<FareController>()
        .markCreditCardPaymentReceived(notificationBookingId);
  }

  final String rawBody = (data['body']?.toString() ?? fallbackBody ?? '').trim();
  final String rawMessage = data['message']?.toString().trim() ?? '';
  final String toastText = rawBody.isNotEmpty
      ? rawBody
      : (rawMessage.isNotEmpty
          ? rawMessage
          : 'Payment received. You can now submit.');

  BotToast.showText(
    text: toastText,
    duration: const Duration(seconds: 4),
  );
}

/// 🔥 Handle COMPLETE_BOOKING_UPDATE notification regardless of screen or running meter
Future<void> handleCompleteBookingUpdate(Map<String, dynamic> data) async {
  try {
    debugPrint("🚀 handleCompleteBookingUpdate triggered with data: $data");

    // 1. Extract Booking ID
    String? bookingId = data['booking_id']?.toString();
    if ((bookingId == null || bookingId.isEmpty) && data['booking'] != null) {
      try {
        final rawBooking = data['booking'];
        final dynamic decodedBooking =
            rawBooking is String ? jsonDecode(rawBooking) : rawBooking;
        if (decodedBooking is Map) {
          bookingId = decodedBooking['id']?.toString();
        }
      } catch (e) {
        debugPrint("Error extracting booking ID: $e");
      }
    }

    if (bookingId == null || bookingId.isEmpty) {
      debugPrint("❌ COMPLETE_BOOKING_UPDATE received without valid booking_id");
      return;
    }

    debugPrint("🎯 Processing COMPLETE_BOOKING_UPDATE for bookingId: $bookingId");

    // Dismiss any open dialogs/bottom sheets cleanly
    if (Get.isDialogOpen == true) {
      Get.back();
    }
    if (Get.isBottomSheetOpen == true) {
      Get.back();
    }

    // Guard: If already on final amount screen for this booking, avoid redundant re-navigation
    if ((Get.currentRoute == Routes.FareMeterShowAmount || Get.currentRoute == Routes.ShowAmount) &&
        Get.arguments is Map &&
        Get.arguments['booking_id']?.toString() == bookingId) {
      debugPrint("⚠️ Already on final amount screen for booking $bookingId. Skipping redundant navigation.");
      return;
    }

    // 2. Access FareController
    FareController fareController;
    if (Get.isRegistered<FareController>()) {
      fareController = Get.find<FareController>();
    } else {
      fareController = Get.put(FareController());
    }

    final box = GetStorage();
    final savedMeterBookingId = box.read<String?>('fm_booking_id');
    final activeModelBookingId =
        fareController.getNotificationJobModelById?.booking?.id?.toString();
    final bool isThisJobMeterActive =
        (activeModelBookingId == bookingId) || (savedMeterBookingId == bookingId);

    // 3. Determine if job is Meter-based or Fixed-price
    bool? isMeterBased;

    // Check payload flags first
    if (data['fare_meter'] != null) {
      final fm = data['fare_meter'];
      isMeterBased = (fm == true ||
          fm.toString().toLowerCase() == 'true' ||
          fm == 1 ||
          fm == '1');
    } else if (data['fare_meter_status'] != null) {
      final fms = data['fare_meter_status'];
      isMeterBased = (fms == true ||
          fms.toString().toLowerCase() == 'true' ||
          fms == 1 ||
          fms == '1');
    } else if (data['is_fare_meter'] != null) {
      final ifm = data['is_fare_meter'];
      isMeterBased = (ifm == true ||
          ifm.toString().toLowerCase() == 'true' ||
          ifm == 1 ||
          ifm == '1');
    }

    // If active or saved on this device as meter
    if (isMeterBased == null && (fareController.hasSavedState(bookingId) || isThisJobMeterActive)) {
      isMeterBased = true;
    }

    // Fetch booking details if needed
    dynamic bookingObj;
    try {
      final String currentApiUrl = Environment().config.apiUrl;
      final String bookingApiUrl =
          "${currentApiUrl}bookings/get-driver-customer-by-id/$bookingId";
      final response = await http.get(
        Uri.parse(bookingApiUrl),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer ${Api().sp.read('token')}",
        },
      );
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        bookingObj = body['booking'] ?? body;
        if (isMeterBased == null && bookingObj is Map) {
          final fm = bookingObj['fare_meter'] ?? bookingObj['fare_meter_status'];
          if (fm != null) {
            isMeterBased = (fm == true ||
                fm.toString().toLowerCase() == 'true' ||
                fm == 1 ||
                fm == '1');
          }
        }
      }
    } catch (e) {
      debugPrint("Error fetching booking details for COMPLETE_BOOKING_UPDATE: $e");
    }

    // Default to false (fixed-price) if still indeterminate
    isMeterBased ??= false;
    debugPrint("📊 Job type determined: ${isMeterBased ? 'METER-BASED' : 'FIXED-PRICE'}");

    if (isMeterBased) {
      // ============================================================
      // METER-BASED JOB
      // ============================================================

      // Restore meter state if saved for this booking and not already in memory
      if (fareController.hasSavedState(bookingId) && fareController.distance <= 0) {
        fareController.restoreMeterState(bookingId);
      }

      // Get distance already covered by the fare meter
      double coveredDistance = 0.0;
      if (isThisJobMeterActive && fareController.distance > 0) {
        coveredDistance = fareController.distance;
      } else if (fareController.hasSavedState(bookingId)) {
        coveredDistance = (box.read<double?>('fm_distance') ?? fareController.distance);
      } else if (fareController.distance > 0) {
        coveredDistance = fareController.distance;
      } else {
        // Fallback: check payload / booking response
        final rawDist = data['covered_distance'] ??
            data['meter_distance'] ??
            data['distance'] ??
            bookingObj?['covered_distance'] ??
            bookingObj?['meter_distance'];
        if (rawDist != null) {
          coveredDistance = double.tryParse(rawDist.toString()) ?? 0.0;
        }
      }

      // Waiting metrics
      double waitCharge = fareController.currentWaitingCharges;
      int waitCount = fareController.chargeIntervalCount;
      String waitTime = fareController.totalWaitingTimeFormatted;

      if (waitCharge == 0 && data['waitCharge'] != null) {
        waitCharge = double.tryParse(data['waitCharge'].toString()) ?? 0.0;
      }
      if (data['waiting_time'] != null && (waitTime.isEmpty || waitTime == "00:00")) {
        waitTime = data['waiting_time'].toString();
      }

      // Fetch fare meter config if not already loaded
      final vehicleTypeId = bookingObj?['vehicle_type_id']?.toString() ??
          data['vehicle_type_id']?.toString() ??
          fareController.getNotificationJobModelById?.booking?.vehicleTypeId?.toString();

      if (fareController.fareMeterConfigModel == null &&
          vehicleTypeId != null &&
          vehicleTypeId.isNotEmpty) {
        try {
          await fareController.GetfareMeterConfig(vehicleTypeId);
        } catch (e) {
          debugPrint("Error fetching fare meter config: $e");
        }
      }

      // Calculate fare based strictly on the distance already covered
      fareController.distance = coveredDistance;
      fareController.calculateFare();
      double finalMeterFare = fareController.totalFare;

      if (finalMeterFare <= 0 && data['meter_fare'] != null) {
        finalMeterFare = double.tryParse(data['meter_fare'].toString()) ?? finalMeterFare;
      }

      debugPrint("📏 Covered Distance: $coveredDistance miles | Calculated Fare: £$finalMeterFare");

      // Stop and wipe meter state
      fareController.stopMeter();
      fareController.clearMeterState();

      // Navigate to fareMeterShowAmount.dart
      Get.offAllNamed(
        Routes.FareMeterShowAmount,
        arguments: {
          'booking_id': bookingId,
          'meter_fare': finalMeterFare,
          'waitCharge': waitCharge,
          'waiting_interval_count': waitCount,
          'waiting_time': waitTime,
          'distance': coveredDistance,
        },
      );
    } else {
      // ============================================================
      // FIXED-PRICE JOB
      // ============================================================

      // Stop any running meter regardless of what job it belonged to
      fareController.stopMeter();
      fareController.clearMeterState();

      // Extract fixed fare amount
      dynamic rawFare = data['fixed_fare'] ??
          data['fares'] ??
          data['fare'] ??
          data['total_charges'] ??
          data['amount'] ??
          bookingObj?['fares'] ??
          bookingObj?['total_charges'] ??
          bookingObj?['company_price'];

      double fixedFare = 0.0;
      if (rawFare != null) {
        fixedFare = double.tryParse(rawFare.toString()) ?? 0.0;
      }

      if (fixedFare == 0 && bookingObj == null) {
        try {
          final String currentApiUrl = Environment().config.apiUrl;
          final String bookingApiUrl =
              "${currentApiUrl}bookings/get-driver-customer-by-id/$bookingId";
          final response = await http.get(
            Uri.parse(bookingApiUrl),
            headers: {
              "Content-Type": "application/json",
              "Authorization": "Bearer ${Api().sp.read('token')}",
            },
          );
          if (response.statusCode == 200) {
            final body = jsonDecode(response.body);
            final bObj = body['booking'] ?? body;
            final f = bObj['fares'] ?? bObj['total_charges'] ?? bObj['company_price'];
            if (f != null) {
              fixedFare = double.tryParse(f.toString()) ?? fixedFare;
            }
          }
        } catch (e) {
          debugPrint("Error fetching fixed fare from booking API: $e");
        }
      }

      debugPrint("💵 Fixed Fare Amount: £$fixedFare");

      // Navigate to showamount.dart
      Get.offAllNamed(
        Routes.ShowAmount,
        arguments: {
          'booking_id': bookingId,
          'fixed_fare': fixedFare,
          'fares': fixedFare,
        },
      );
    }
  } catch (e, stackTrace) {
    debugPrint("❌ Error in handleCompleteBookingUpdate: $e\n$stackTrace");
  }
}

/// 🔥 Check whether driver has an FOB booking before navigating to Driver Dashboard
Future<void> checkDriverFobAndNavigate({
  String? fallbackBookingId,
  bool showRecoveryDialogOnDashboard = false,
}) async {
  try {
    var storedId = Api().sp.read('id');
    int driverId = int.tryParse(storedId.toString()) ?? 0;

    final String currentApiUrl = Environment().config.apiUrl;
    final String apiUrl = "${currentApiUrl}bookings/driver-fob/$driverId";
    debugPrint("CALLING FOB API URL =====> $apiUrl");

    final response = await http.get(
      Uri.parse(apiUrl),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer ${Api().sp.read('token')}",
      },
    );

    debugPrint("FOB API Response Status: ${response.statusCode}");
    debugPrint("FOB API Response Body: ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      // ✅ Check if fob is true (Boolean ya String dono formats safe handle kiye hain)
      if (data['fob'] == true || data['fob'].toString().toLowerCase() == 'true') {
        debugPrint("FOB is TRUE -> Checking Fare Meter Applicability");
        final targetBookingId = (data['booking_id'] != null && data['booking_id'].toString().isNotEmpty)
            ? data['booking_id'].toString()
            : (fallbackBookingId ?? "");

        bool isFareMeter = false;

        // 1. Check if fare_meter info is in FOB API response
        if (data['fare_meter'] != null) {
          final fm = data['fare_meter'];
          isFareMeter = (fm == true || fm.toString().toLowerCase() == 'true' || fm == 1 || fm == '1');
        } else if (data['fare_meter_status'] != null) {
          final fms = data['fare_meter_status'];
          isFareMeter = (fms == true || fms.toString().toLowerCase() == 'true' || fms == 1 || fms == '1');
        } else if (targetBookingId.isNotEmpty) {
          // 2. Fetch booking details to check fare meter applicability if not present in FOB response
          try {
            final String bookingApiUrl = "${currentApiUrl}bookings/get-driver-customer-by-id/$targetBookingId";
            final bookingResponse = await http.get(
              Uri.parse(bookingApiUrl),
              headers: {
                "Content-Type": "application/json",
                "Authorization": "Bearer ${Api().sp.read('token')}",
              },
            );
            if (bookingResponse.statusCode == 200) {
              final bookingData = jsonDecode(bookingResponse.body);
              final bookingObj = bookingData['booking'];
              final fm = bookingObj != null ? bookingObj['fare_meter'] : bookingData['fare_meter'];
              isFareMeter = (fm == true || fm.toString().toLowerCase() == 'true' || fm == 1 || fm == '1');
            }
          } catch (e) {
            debugPrint("Error fetching booking details for fare meter check: $e");
          }
        }

        if (isFareMeter) {
          debugPrint("Fare Meter is APPLICABLE -> Navigating to RideInfoFareMeter");
          Get.offAllNamed(
            Routes.RideInfoFareMeter,
            arguments: {
              'booking_id': targetBookingId,
            },
          );
        } else {
          debugPrint("Fare Meter is NOT APPLICABLE -> Navigating to RideInfo");
          Get.offAllNamed(
            Routes.rideInfoScreen,
            arguments: {
              'booking_id': targetBookingId,
            },
          );
        }
        return;
      } else {
        debugPrint("FOB is FALSE -> Going to Driver Dashboard");
        _navigateToDashboard(showRecoveryDialog: showRecoveryDialogOnDashboard);
        return;
      }
    } else {
      debugPrint("API Error, navigating to default dashboard");
      _navigateToDashboard(showRecoveryDialog: showRecoveryDialogOnDashboard);
      return;
    }
  } catch (e) {
    debugPrint("Exception occurs while calling FOB API: $e");
    _navigateToDashboard(showRecoveryDialog: showRecoveryDialogOnDashboard);
  }
}

void _navigateToDashboard({bool showRecoveryDialog = false}) {
  Get.offAllNamed(Routes.driverDashboard);
  if (showRecoveryDialog) {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (Get.isDialogOpen != true) {
        Get.defaultDialog(
          title: "Booking Recovered",
          middleText: "Your booking has been recovered.",
          textConfirm: "OK",
          confirmTextColor: Colors.white,
          buttonColor: Colors.blue,
          onConfirm: () {
            Get.back();
          },
        );
      }
    });
  }
}

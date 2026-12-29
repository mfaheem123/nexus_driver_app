// import 'dart:async';
// import 'package:driver_app_alpha/Component/Network/API.dart';
import 'package:driver_app_alpha/Component/Network/baseUrl.dart';
// import 'package:driver_app_alpha/Routes/app_pages.dart';
// import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/models/declined_booking_model.dart';
// import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/models/missed_booking_model.dart';
// import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/DriverDeshboard/model/GetDriverFeatureModel.dart';
// import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/DriverDeshboard/model/driver_detail_model.dart';
// import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/DriverDeshboard/model/totalEarningModel.dart';
// import 'package:flutter/material.dart';
// import 'package:geocoding/geocoding.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:get/get.dart';
// import 'package:get_storage/get_storage.dart';
// import '../../Booking/Booking_Widget/declined.dart';
// import '../../Booking/Booking_Widget/missed.dart';
// import '../../Booking/Booking_Widget/past.dart';
// import '../../Booking/models/pass_booking_model.dart';
// import '../model/jobStatusCheckModel.dart' show JobStatusCheckModel;
//
// class Deshboard extends GetxController {
//   final timerController = Get.find<TimerController>();
//
//   RxBool LogoutLoader = false.obs;
//
// // ❌ lastLogoutPress remove kar diya
//
//   logOutConfirmation() async {
//     try {
//       LogoutLoader.value = true;
//
//       await logOut();
//       timerController.stopTimer();
//
//     } catch (e) {
//       Get.snackbar(
//         "Error",
//         "Logout failed",
//         backgroundColor: Colors.red,
//         colorText: Colors.white,
//         snackPosition: SnackPosition.BOTTOM,
//       );
//     } finally {
//       LogoutLoader.value = false;
//     }
//   }
//
//
//   // RxBool LogoutLoader = false.obs;
//   // DateTime? lastLogoutPress; // <-- New variable
//   // logOutConfirmation() async {
//   //   DateTime now = DateTime.now();
//   //   if (lastLogoutPress == null ||
//   //       now.difference(lastLogoutPress!) > Duration(seconds: 2)) {
//   //     lastLogoutPress = now;
//   //     Get.snackbar(
//   //       "Logout",
//   //       "Again tap to logout",
//   //       backgroundColor: Color.fromARGB(255, 91, 19, 128),
//   //       colorText: Colors.white,
//   //       snackPosition: SnackPosition.BOTTOM,
//   //       duration: Duration(seconds: 2),
//   //     );
//   //   } else {
//   //     await logOut();
//   //     timerController.stopTimer();
//   //   }
//   // }
//
//
//   // logOut() async {
//   //   LogoutLoader.value = true;
//   //   var formData = {
//   //     // "latitude" : latitude,
//   //     // "longitude" : longitude
//   //   };
//   //   var response = await Api().post(
//   //     formData,
//   //     "drivers/logout/${Api().sp.read('id')}",
//   //     auth: true,
//   //   );
//   //   if (response.statusCode == 200) {
//   //     // bool ntgValue = Api().sp.read('NTG')??true;
//   //
//   //     Api().sp.erase();
//   //    Api().sp.write('NTG', true);
//   //
//   //     print(Api().sp.read('NTG'));
//   //
//   //     Get.offAllNamed(Routes.loginScreen);
//   //     print("Sending ID: ${Api().sp.read('id')}");
//   //     print("Logout Success: ${response.data}");
//   //   } else {
//   //     print("Logout Failed: ${response.statusCode}");
//   //   }
//   // }
//   logOut() async {
//     LogoutLoader.value = true;
//
//     var formData = {};
//
//     var response = await Api().post(
//       formData,
//       "drivers/logout/${Api().sp.read('id')}",
//       auth: true,
//     );
//
//     if (response.statusCode == 200) {
//
//       // 🔹 pura storage clear
//       Api().sp.erase();
//
//       // 🔹 NTG dobara save
//       Api().sp.write('NTG', true);
//
//       // 🔹 session_status response se nikalna
//       String sessionStatus = response.data['session_status'];
//
//       // 🔹 usay save karna
//       Api().sp.write('session_status', sessionStatus);
//
//       print("Session Status: ${Api().sp.read('session_status')}");
//
//       Get.offAllNamed(Routes.loginScreen);
//
//       print("Logout Success: ${response.data}");
//     } else {
//       print("Logout Failed: ${response.statusCode}");
//     }
//   }
//   DriverDetailsModel? driverDetailsModel;
//   RxBool getDriverLoader = false.obs;
//
//   driverDetail() async {
//     getDriverLoader(true);
//     var response = await Api().get(
//       'drivers/getbyid/${Api().sp.read('id')}',
//       auth: true,
//     );
//     if (response.statusCode == 200) {
//       driverDetailsModel = DriverDetailsModel.fromJson(response.data);
//       getDriverLoader(false);
//       update();
//     }
//   }
//
//
//   DriverAppFeatureModel? getDriverFeatureModel;
//   RxBool GetDriverFeatureLoader = false.obs;
//   GetDriverFeature() async {
//     GetDriverFeatureLoader(true);
//     var response = await Api().get('drivers-app/app_features?driver_id=${Api().sp.read('id')}',
//       auth: true,
//     );
//     if (response.statusCode == 200) {
//       getDriverFeatureModel = DriverAppFeatureModel.fromJson(response.data);
//       GetDriverFeatureLoader(false);
//       update();
//     }
//   }
//
//
//
// //========================================  BREAK ON
//   Future<void> onBreakApi() async {
//
//     var formData = {
//       "driver_id": Api().sp.read('id'),
//       "on_break": true
//     };
//
//     var response = await Api().post(
//       formData,
//       'drivers/on-break',
//       auth: true,
//     );
//
//     if (response.statusCode == 200) {
//       Get.toNamed(Routes.BreakScreen);
//     }
//   }
//
//   //=================================  BREAK END
//   Timer? countdownTimer;
//   Future<void> endBreakApi() async {
//
//     var formData = {
//       "driver_id": Api().sp.read('id'),
//       "on_break": false
//     };
//
//     var response = await Api().post(
//       formData,
//       'drivers/on-break',
//       auth: true,
//     );
//
//     if (response.statusCode == 200) {
//       countdownTimer?.cancel();
//       Get.offAllNamed(Routes.driverDashboard);
//     }
//   }
// //=============================================      PANIC
//   Future<void> panicApi(bool panicStatus) async {
//
//     var formData = {
//       "driver_id": Api().sp.read('id'),
//       "panic": panicStatus
//     };
//
//     var response = await Api().post(
//       formData,
//       'drivers/panic',
//       auth: true,
//     );
//
//     if (response.statusCode == 200) {
//       print("Panic status updated: $panicStatus");
//     }
//   }
//
//
//
//
//   JobStatusCheckModel? jobStatusCheckModel;
//   RxBool jobStatusCheckLoader = false.obs;
//   jobStatusCheck() async {
//     jobStatusCheckLoader(true);
//     var response = await Api().get('bookings/check-active-booking?driver_id=${Api().sp.read('id')}',
//       auth: true,
//     );
//     if (response.statusCode == 200) {
//       jobStatusCheckModel = JobStatusCheckModel.fromJson(response.data);
//       jobStatusCheckLoader(false);
//       update();
//     }
//   }
//
// //=============================================================  MISSED BOOKING
// MissedBookingModel? missedBookingModel;
//   RxBool missBookingLoader = false.obs;
//
//
//   getMissBooking() async {
//     missBookingLoader(true);
//
//     var formData = {
//       "driver_id": Api().sp.read('id'),
//       "booking_status_id": 4
//     };
//
//     var response = await Api().post(
//       formData,
//       'bookings/booking-history-driver',
//       auth: true,
//     );
//     print("Status Code: ${response.statusCode}");
//       print("Response Data: ${response.data}");
//     if (response.statusCode == 200) {
//       missedBookingModel =MissedBookingModel.fromJson(response.data);
//        Get.to(() => MissedScreen());
//       missBookingLoader(false);
//       update();
//     } else {
//       missBookingLoader(false);
//     }
//   }
//
//
//   ///
//   //===============================================  declined booking
//   DeclinedBookingModel? declinedBookingModel;
//     RxBool declinedBookingLoader = false.obs;
//   //
//   //
//     declinedMissBooking() async {
//       declinedBookingLoader(true);
//
//       var formData = {
//         "driver_id": Api().sp.read('id'),
//         "booking_status_id": 5
//       };
//
//       var response = await Api().post(
//         formData,
//         'bookings/booking-history-driver',
//         auth: true,
//       );
//       print("Status Code: ${response.statusCode}");
//         print("Response Data: ${response.data}");
//       if (response.statusCode == 200) {
//         declinedBookingModel =DeclinedBookingModel.fromJson(response.data);
//         Get.to(() =>  DeclinedScreen());
//         declinedBookingLoader(false);
//         update();
//       } else {
//         declinedBookingLoader(false);
//       }
//     }
//
//   //===================================================  PAST BOOKING
//
//   PassBookingModel? passBookingModel;
//   RxBool passBookingLoader = false.obs;
//   GetPassBookings() async {
//     passBookingLoader(true);
//
//     var response = await Api().get(
//       'bookings/getbydriverid/${Api().sp.read('id')}',
//       auth: true,
//     );
//     print("Status Code: ${response.statusCode}");
//      print("Response Data: ${response.data}");
//     if (response.statusCode == 200) {
//       passBookingModel = PassBookingModel.fromJson(response.data);
//       Get.to(() => PastScreen());
//       passBookingLoader(false);
//       update();
//     }
//   }
//
//
//
//   TotalEarningModel? totalEarningModel;
//   RxBool totalEarningLoader = false.obs;
//   GetotalEarning() async {
//     totalEarningLoader(true);
//     var response = await Api().get('bookings/driver-total-earning/${Api().sp.read('id')}',
//       auth: true,
//     );
//     if (response.statusCode == 200) {
//       totalEarningModel = TotalEarningModel.fromJson(response.data);
//       totalEarningLoader(false);
//       update();
//     }
//   }
//
//
//
//
//
//
//
//
//
//
// }
//
//
//
// class TimerController extends GetxController with WidgetsBindingObserver {
//   var seconds = 0.obs;
//   Timer? timer;
//   final box = GetStorage();
//
//   @override
//   void onInit() {
//     super.onInit();
//     WidgetsBinding.instance.addObserver(this);
//
//     bool wasRunning = box.read("running") ?? false;
//
//     int lastOpen = box.read("lastOpen") ?? 0;
//     int now = DateTime.now().millisecondsSinceEpoch;
//
//     // Agar app 15 seconds se zyada band rahi → RESET
//     if (now - lastOpen > 1500) {
//       seconds.value = 0;
//       box.write("timer", 0);
//     } else {
//       seconds.value = box.read("timer") ?? 0;
//     startTimer();
//     }
//     startTimer();
//   }
//
//
//   void startTimer() {
//     timer?.cancel();
//     box.write("running", true);   // IMPORTANT
//     timer = Timer.periodic(Duration(seconds: 1), (_) {
//       seconds.value++;
//       box.write("timer", seconds.value);
//     });
//   }
//
//
//   void pauseTimer() {
//     timer?.cancel();
//   }
//
//   void stopTimer() {
//     timer?.cancel();
//     seconds.value = 0;
//     box.write("timer", 0);
//     box.write("running", false);
//   }
//
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//
//     // Jab app inactive ya paused ho (background me jaye)
//     if (state == AppLifecycleState.inactive ||
//         state == AppLifecycleState.paused) {
//       pauseTimer();
//       print("----------------------------------Paused/Inactive Timer");
//     }
//
//     // Jab app bilkul close hone ke qareeb ho (UI detach ho jaye)
//     if (state == AppLifecycleState.detached) {
//       stopTimer();
//       print("----------------------------------Detached: Timer Stopped Completely");
//     }
//
//     // Jab app dubara active ho (foreground me aye)
//     if (state == AppLifecycleState.resumed) {
//       startTimer();
//       print("-----------------------------------------------------Start Timer");
//     }
//   }
//
//   @override
//   void onClose() {
//     // 🔥 App kill = RESET TIMER
//     box.write("running", false);
//     box.write("timer", 0);
//     pauseTimer();
//     WidgetsBinding.instance.removeObserver(this);
//     super.onClose();
//   }
//
//   String formatTime(int sec) {
//     int hours = sec ~/ 3600;
//     int minutes = (sec % 3600) ~/ 60;
//     int secs = sec % 60;
//
//     return '${hours}hr , ${minutes} mins . ${secs} sec';
//   }
// }

import 'dart:async';
import 'dart:convert'; // JSON encoding ke liye
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/DriverDeshboard/model/fobhistoryModel.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as status;
import 'package:driver_app_alpha/Component/Network/API.dart';
import 'package:driver_app_alpha/Component/location_disclosure_dialog.dart';
import 'package:driver_app_alpha/Component/notification_disclosure_dialog.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/FareMeter/fare_Controller.dart';
import 'package:driver_app_alpha/Routes/app_pages.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/models/declined_booking_model.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/models/missed_booking_model.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/DriverDeshboard/model/GetDriverFeatureModel.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/DriverDeshboard/model/driver_detail_model.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/DriverDeshboard/model/totalEarningModel.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_storage/get_storage.dart';
import '../../Booking/Booking_Widget/declined.dart';
import '../../Booking/Booking_Widget/missed.dart';
import '../../Booking/Booking_Widget/past.dart';
import '../../Booking/models/pass_booking_model.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../model/jobStatusCheckModel.dart' show JobStatusCheckModel;
import '../model/todayEarningModel.dart';

class Deshboard extends GetxController {
  final timerController = Get.find<TimerController>();

  RxBool LogoutLoader = false.obs;
  Timer? countdownTimer;

  logOutConfirmation() async {
    try {
      LogoutLoader.value = true;

      // 🔹 Socket aur Timer dono ko stop karna
      timerController.stopSocket();
      timerController.stopTimer();

      await logOut();

    } catch (e) {
      Get.snackbar(
        "Error",
        "Logout failed",
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      LogoutLoader.value = false;
      // Logout failed: the driver is still online, so resume live tracking.
      timerController.resumeTrackingIfOnline();
    }
  }

  // logOut() async {
  //   LogoutLoader.value = true;
  //   var formData = {
  //     "latitude":
  //     "longitude":
  //   };
  //   var response = await Api().post(
  //     formData,
  //     "drivers/logout/${Api().sp.read('id')}",
  //     auth: true,
  //   );
  //
  //   if (response.statusCode == 200) {
  //     // Api().sp.erase();
  //     Api().sp.remove('token');
  //     Api().sp.remove('id');
  //     Api().sp.write('NTG', true);
  //     String sessionStatus = response.data['session_status'] ?? "";
  //     Api().sp.write('session_status', sessionStatus);
  //     Get.find<TimerController>().logoutReset();
  //
  //
  //     Get.offAllNamed(Routes.loginScreen);
  //   } else {
  //     print("Logout Failed: ${response.statusCode}");
  //   }
  // }
  logOut() async {
    LogoutLoader.value = true;

    // 1. Current position fetch karein
    double lat = 0.0;
    double lng = 0.0;

    try {
      // Location permission aur settings check karna zaroori hai
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      lat = position.latitude;
      lng = position.longitude;
    } catch (e) {
      print("Location fetch karne mein masla aya: $e");
      // Agar location nahi milti toh default 0.0 jayega ya aap error handle kar sakte hain
    }

    // 2. Data ko formData mein add karein
    var formData = {
      "latitude": lat.toString(),
      "longitude": lng.toString(),
    };

    var response = await Api().post(
      formData,
      "drivers/logout/${Api().sp.read('id')}",
      auth: true,
    );

    if (response.statusCode == 200) {
      Api().sp.remove('token');
      Api().sp.remove('id');
      Api().sp.remove(_kCachedDriverFeaturesKey);
      Api().sp.write('NTG', true);

      driverDetailsModel = null;
      todayEarningModel = null;
      totalEarningModel = null;
      jobStatusCheckModel = null;
      getDriverFeatureModel = null;
      if (Get.isRegistered<FareController>()) {
        final fareCtrl = Get.find<FareController>();
        fareCtrl.getNotificationJobModelById = null;
        fareCtrl.fareMeterConfigModel = null;
        fareCtrl.clearStripePaymentQr();
      }

      String sessionStatus = response.data['session_status'] ?? "";
      Api().sp.write('session_status', sessionStatus);

      Get.find<TimerController>().logoutReset();
      Get.offAllNamed(Routes.loginScreen);
    } else {
      print("Logout Failed: ${response.statusCode}");
      LogoutLoader.value = false; // Loader ko stop karna mat bhooliye
    }
  }
  // --- Baki API methods (driverDetail, panicApi, etc.) same rahenge ---
  DriverDetailsModel? driverDetailsModel;
  RxBool getDriverLoader = false.obs;

  driverDetail() async {
    getDriverLoader(true);
    try {
      var response = await Api().get(
        'drivers/getbyid/${Api().sp.read('id')}',
        auth: true,
      );
      if (response != null && response.statusCode == 200) {
        driverDetailsModel = DriverDetailsModel.fromJson(response.data);
      }
    } finally {
      getDriverLoader(false);
      update();
    }
  }





  FobHistoryModel? fobHistoryModel;
  RxBool fobHistoryLoader = false.obs;

  fobHistory() async {
    fobHistoryLoader(true);
    var response = await Api().get(
      'bookings/fob-history/${Api().sp.read('id')}',
      auth: true,
    );
    if (response.statusCode == 200) {
      fobHistoryModel = FobHistoryModel.fromJson(response.data);
      fobHistoryLoader(false);
      update();
    }
  }








  static const String _kCachedDriverFeaturesKey = 'cached_driver_app_features';

  DriverAppFeatureModel? getDriverFeatureModel;
  RxBool GetDriverFeatureLoader = false.obs;

  Features? get currentFeatures {
    final appFeatures = getDriverFeatureModel?.appFeatures;
    if (appFeatures != null && appFeatures.isNotEmpty) {
      return appFeatures.first.features;
    }
    return null;
  }

  @override
  void onInit() {
    super.onInit();
    loadCachedDriverFeatures();
  }

  void loadCachedDriverFeatures() {
    if (getDriverFeatureModel != null) return;
    try {
      final dynamic cached = Api().sp.read(_kCachedDriverFeaturesKey);
      if (cached is String && cached.isNotEmpty) {
        final decoded = jsonDecode(cached);
        if (decoded is Map<String, dynamic>) {
          getDriverFeatureModel = DriverAppFeatureModel.fromJson(decoded);
        }
      } else if (cached is Map) {
        getDriverFeatureModel = DriverAppFeatureModel.fromJson(Map<String, dynamic>.from(cached));
      }
    } catch (e) {
      print("loadCachedDriverFeatures Error: $e");
    }
  }

  void _saveCachedDriverFeatures() {
    if (getDriverFeatureModel == null) return;
    try {
      Api().sp.write(_kCachedDriverFeaturesKey, jsonEncode(getDriverFeatureModel!.toJson()));
    } catch (e) {
      print("_saveCachedDriverFeatures Error: $e");
    }
  }

  void updateFeaturesFromSocket(Map<String, dynamic> data) {
    loadCachedDriverFeatures();
    getDriverFeatureModel ??= DriverAppFeatureModel(
      status: true,
      appFeatures: [AppFeature(features: Features())],
    );
    if (getDriverFeatureModel!.appFeatures == null || getDriverFeatureModel!.appFeatures!.isEmpty) {
      getDriverFeatureModel!.appFeatures = [AppFeature(features: Features())];
    }
    getDriverFeatureModel!.appFeatures!.first.features ??= Features();
    final f = getDriverFeatureModel!.appFeatures!.first.features!;

    if (data['hide_recover'] != null) f.hideRecover = data['hide_recover'] == true;
    if (data['enable_customer_call'] != null) f.enableCustomerCall = data['enable_customer_call'] == true;
    if (data['hide_no_pickup'] != null) f.hideNoPickup = data['hide_no_pickup'] == true;
    if (data['show_fare'] != null) f.showFare = data['show_fare'] == true;
    if (data['hide_pickup'] != null) f.hidePickup = data['hide_pickup'] == true;
    if (data['hide_dropoff'] != null) f.hideDropoff = data['hide_dropoff'] == true;
    if (data['show_customer_number'] != null) f.showCustomerNumber = data['show_customer_number'] == true;
    if (data['show_sta_near_500_yards'] != null) f.showStaNear500Yards = data['show_sta_near_500_yards'] == true;
    if (data['hide_break'] != null) f.hideBreak = data['hide_break'] == true;
    if (data['disable_panic_buton'] != null) f.disablePanicButon = data['disable_panic_buton'] == true;
    if (data['hide_decline'] != null) f.hideDecline = data['hide_decline'] == true;
    if (data['fare_meter'] != null) f.fareMeter = data['fare_meter'] == true;
    if (data['fare_meter_waiting_charges'] != null) f.fareMeterWaitingCharges = data['fare_meter_waiting_charges'] == true;
    if (data['pay_by_card'] != null) {
      final dynamic raw = data['pay_by_card'];
      f.payByCard =
          raw == true || raw == 1 || raw.toString().toLowerCase() == 'true';
    }

    _saveCachedDriverFeatures();
    update();
  }

  /// Connects to the `driver-app-features` WebSocket and keeps cached features synced.
  WebSocketChannel? connectFeaturesSocket({VoidCallback? onUpdated}) {
    final driverId = Api().sp.read('id');
    if (driverId == null) return null;

    final String baseApi = Environment().config.apiUrl;
    final String wsBase = baseApi
        .replaceFirst('https://', 'wss://')
        .replaceFirst('http://', 'ws://')
        .replaceFirst(RegExp(r'api/?$'), '');
    final String wsUrl =
        '${wsBase}websocket/driver-app-features?driver_id=$driverId';

    try {
      final channel = WebSocketChannel.connect(Uri.parse(wsUrl));
      channel.stream.listen(
        (message) {
          try {
            final Map<String, dynamic> response =
                message is String ? jsonDecode(message) : Map<String, dynamic>.from(message as Map);
            if (response['event'] == 'driver_app_features_updated' &&
                response['data'] is Map) {
              updateFeaturesFromSocket(
                Map<String, dynamic>.from(response['data'] as Map),
              );
              onUpdated?.call();
            }
          } catch (e) {
            debugPrint('Error parsing Features Socket JSON: $e');
          }
        },
        onError: (error) {
          debugPrint('Features WebSocket Error: $error');
        },
      );
      return channel;
    } catch (e) {
      debugPrint('Features WebSocket Exception: $e');
      return null;
    }
  }

  GetDriverFeature() async {
    loadCachedDriverFeatures();
    if (getDriverFeatureModel == null) {
      GetDriverFeatureLoader(true);
    }
    try {
      final driverId = Api().sp.read('id');
      final companyId = Api().sp.read('company_id') ?? Api().sp.read('selected_company_id');
      var response = await Api().get(
        'drivers-app/app_features?driver_id=$driverId&company_id=$companyId',
        auth: true,
      );
      if (response != null && response.statusCode == 200 && response.data != null) {
        getDriverFeatureModel = DriverAppFeatureModel.fromJson(response.data);
        _saveCachedDriverFeatures();
        GetDriverFeatureLoader(false);
      }
    } catch (e) {
      print("GetDriverFeature Error: $e");
    } finally {
      GetDriverFeatureLoader(false);
      update();
    }
  }

  TodayEarningModel?todayEarningModel;
  RxBool todayEarningLoader = false.obs;
  GettodayEarning() async {
    todayEarningLoader(true);
    try {
      var response = await Api().get('bookings/driver-today-earning/${Api().sp.read('id')}',
        auth: true,
      );
      if (response != null && response.statusCode == 200) {
        todayEarningModel = TodayEarningModel.fromJson(response.data);
      }
    } finally {
      todayEarningLoader(false);
      update();
    }
  }

  Future<void> onBreakApi() async {
    var formData = {"driver_id": Api().sp.read('id'), "on_break": true};
    var response = await Api().post(formData, 'drivers/on-break', auth: true);
    if (response.statusCode == 200) {
      // Get.toNamed(Routes.BreakScreen);
    }
  }

  // Future<void> endBreakApi() async {
  //   var formData = {"driver_id": Api().sp.read('id'), "on_break": false};
  //   var response = await Api().post(formData, 'drivers/on-break', auth: true);
  //   if (response.statusCode == 200) {
  //     Get.offAllNamed(Routes.driverDashboard);
  //   }
  // }
  Future<void> endBreakApi() async {
    // Driver ID ko read karke variable me save kiya
    var driverId = Api().sp.read('id');

    // URL ke sath query parameter append kar diya
    var endpoint = 'drivers/end-break?driver_id=$driverId';

    // Ab body data (empty map {}) khali bhejenge kyunki data URL me ja raha hai
    var response = await Api().post({}, endpoint, auth: true);

    if (response.statusCode == 200) {
      Get.offAllNamed(Routes.driverDashboard);
    }
  }

  Future<void> panicApi(bool panicStatus) async {
    var formData = {"driver_id": Api().sp.read('id'), "panic": panicStatus};
    var response = await Api().post(formData, 'drivers/panic', auth: true);
    if (response.statusCode == 200) {
      print("Panic status updated: $panicStatus");
    }
  }

  JobStatusCheckModel? jobStatusCheckModel;
  RxBool jobStatusCheckLoader = false.obs;
  jobStatusCheck() async {
    jobStatusCheckLoader(true);
    try {
      var response = await Api().get(
        'bookings/check-active-booking?driver_id=${Api().sp.read('id')}',
        auth: true,
      );
      if (response != null && response.statusCode == 200) {
        jobStatusCheckModel = JobStatusCheckModel.fromJson(response.data);
      }
    } finally {
      jobStatusCheckLoader(false);
      update();
    }
  }

  MissedBookingModel? missedBookingModel;
  RxBool missBookingLoader = false.obs;
  getMissBooking({bool navigate = true}) async {
    missBookingLoader(true);
    var formData = {"driver_id": Api().sp.read('id'), "booking_status_id": 4};
    var response = await Api().post(formData, 'bookings/booking-history-driver', auth: true);
    if (response.statusCode == 200) {
      missedBookingModel = MissedBookingModel.fromJson(response.data);
      if (navigate) Get.to(() => MissedScreen());
      missBookingLoader(false);
      update();
    } else {
      missBookingLoader(false);
    }
  }

  DeclinedBookingModel? declinedBookingModel;
  RxBool declinedBookingLoader = false.obs;
  declinedMissBooking({bool navigate = true}) async {
    declinedBookingLoader(true);
    var formData = {"driver_id": Api().sp.read('id'), "booking_status_id": 5};
    var response = await Api().post(formData, 'bookings/booking-history-driver', auth: true);
    if (response.statusCode == 200) {
      declinedBookingModel = DeclinedBookingModel.fromJson(response.data);
      if (navigate) Get.to(() => DeclinedScreen());
      declinedBookingLoader(false);
      update();
    } else {
      declinedBookingLoader(false);
    }
  }

  PassBookingModel? passBookingModel;
  RxBool passBookingLoader = false.obs;
  GetPassBookings({bool navigate = true}) async {
    passBookingLoader(true);
    var response = await Api().get('bookings/getbydriverid/${Api().sp.read('id')}', auth: true);
    if (response.statusCode == 200) {
      passBookingModel = PassBookingModel.fromJson(response.data);
      if (navigate) Get.to(() => PastScreen());
      passBookingLoader(false);
      update();
    } else {
      passBookingLoader(false);
    }
  }

  TotalEarningModel? totalEarningModel;
  RxBool totalEarningLoader = false.obs;
  GetotalEarning() async {
    totalEarningLoader(true);
    try {
      var response = await Api().get(
        'bookings/driver-total-earning/${Api().sp.read('id')}',
        auth: true,
      );
      if (response != null && response.statusCode == 200) {
        totalEarningModel = TotalEarningModel.fromJson(response.data);
      }
    } finally {
      totalEarningLoader(false);
      update();
    }
  }
}

class TimerController extends GetxController with WidgetsBindingObserver {
  var seconds = 0.obs;

  Timer? timer;
  Timer? socketTimer;

  WebSocketChannel? _channel;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  StreamSubscription<Position>? _positionStreamSubscription;

  final box = GetStorage();

  String currentZone = "";
  double? _lastGeocodedLat;
  double? _lastGeocodedLng;
  DateTime? _lastGeocodeTime;
  bool _isGeocoding = false;
  Position? _latestPosition;
  DateTime? _lastSentAt;
  Timer? _reconnectTimer;
  bool _isSocketConnected = false;
  bool _shouldKeepSocketAlive = false;
  bool _isSendingLocation = false;

  // final String socketUrl = "ws://158.220.92.206:5000/websocket/driver-tracking";
  final String socketUrl = "wss://www.nexustechnologys.com/websocket/driver-tracking";

  static const String _kDriverOnlineKey = 'driver_online';

  /// True only after the driver logs in, taps "Go Online" or accepts/starts a job.
  /// The location foreground service must never run while this is false.
  final RxBool isOnline = false.obs;
  final RxBool isChangingOnlineStatus = false.obs;

  bool get _isTrackingAllowed => _isLoggedIn && isOnline.value;

  bool get _isLoggedIn {
    final token = box.read('token');
    final driverId = box.read('id');
    return token != null && token.toString().isNotEmpty && driverId != null;
  }

  LocationSettings _buildBackgroundLocationSettings() {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 0,
        intervalDuration: const Duration(seconds: 5),
        foregroundNotificationConfig: const ForegroundNotificationConfig(
          notificationTitle: 'You are online',
          notificationText:
              'Sharing your live location with dispatch to receive jobs. Open the app to go offline.',
          notificationChannelName: 'Driver Live Tracking',
          enableWakeLock: true,
          setOngoing: true,
        ),
      );
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return AppleSettings(
        accuracy: LocationAccuracy.high,
        activityType: ActivityType.automotiveNavigation,
        distanceFilter: 5,
        pauseLocationUpdatesAutomatically: false,
        showBackgroundLocationIndicator: true,
        allowBackgroundLocationUpdates: true,
      );
    }
    return const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5,
    );
  }

  // ================= INIT =================
  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);

    currentZone = box.read('last_known_zone') ?? "";

    WakelockPlus.enable();

    monitorInternet();

    /// Resume timer & tracking whenever driver is logged in
    if (box.read("running") == true) {
      startTimer();
    }
    isOnline.value = _isLoggedIn && box.read(_kDriverOnlineKey) == true;
    resumeTrackingIfOnline();
  }

  // ================= ONLINE / OFFLINE =================
  void _setOnline(bool value) {
    isOnline.value = value;
    box.write(_kDriverOnlineKey, value);
  }

  void resumeTrackingIfOnline() {
    if (_isTrackingAllowed) startSocketSession();
  }

  /// Called when the driver logs in or taps "Go Online". Returns true if online.
  /// [askNotification] is false at login: the dashboard asks for it itself.
  Future<bool> goOnline({bool askNotification = true}) async {
    if (isOnline.value) {
      resumeTrackingIfOnline();
      return true;
    }
    if (!_isLoggedIn || isChangingOnlineStatus.value) return false;

    isChangingOnlineStatus.value = true;
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        Get.snackbar(
          "Location Off",
          "Please turn on GPS / Location Services to go online.",
          snackPosition: SnackPosition.BOTTOM,
        );
        return false;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        if (!await showLocationDisclosureDialog()) return false;
        permission = await Geolocator.requestPermission();
      }
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        Get.snackbar(
          "Permission Required",
          "Please allow location permission to go online and receive jobs.",
          snackPosition: SnackPosition.BOTTOM,
          mainButton: TextButton(
            onPressed: () => Geolocator.openAppSettings(),
            child: const Text("SETTINGS"),
          ),
        );
        return false;
      }

      // The ongoing "You are online" notification must be visible to the driver.
      if (askNotification) await showNotificationDisclosureDialog();

      if (!_isLoggedIn) return false;
      _setOnline(true);
      startSocketSession();
      return true;
    } catch (e) {
      print("⚠️ goOnline error: $e");
      return false;
    } finally {
      isChangingOnlineStatus.value = false;
    }
  }

  /// Accepting a job or starting the meter puts the driver on duty.
  /// Awaits the tracking stream so it is opened before any other GPS listener:
  /// geolocator shares one stream, and the first listener's settings win.
  Future<void> goOnlineForJob() async {
    if (!_isLoggedIn) return;
    if (!isOnline.value) {
      _setOnline(true);
      startSocketSession();
    }
    await ensureBackgroundTrackingStarted();
  }

  /// Called when the driver taps "Go Offline". Stops the foreground service.
  bool goOffline() {
    if (Get.isRegistered<FareController>() &&
        Get.find<FareController>().positionStream != null) {
      Get.snackbar(
        "Ride in progress",
        "Please complete the current ride before going offline.",
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
    _setOnline(false);
    stopSocket();
    return true;
  }

  /// Latest tracked position, or a one-off fix when there is no recent one.
  Future<Position?> currentPosition() async {
    final latest = _latestPosition;
    if (latest != null &&
        DateTime.now().difference(latest.timestamp).inSeconds <= 15) {
      return latest;
    }
    try {
      return _latestPosition = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 4),
        ),
      );
    } catch (_) {
      try {
        return _latestPosition ?? await Geolocator.getLastKnownPosition();
      } catch (_) {
        return null;
      }
    }
  }

  // ================= LOGIN =================
  void startSessionTimer() {
    int now = DateTime.now().millisecondsSinceEpoch;

    box.write("startTime", now);
    box.write("running", true);

    startTimer();
  }

  /// Starts live tracking. Only runs while the driver is online.
  void startSocketSession() {
    if (!_isTrackingAllowed) return;
    print("=== START SOCKET SESSION ===");

    _shouldKeepSocketAlive = true;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;

    connectToSocket();
    ensureBackgroundTrackingStarted();
    startSocketTimer();
  }

  Future<void> ensureBackgroundTrackingStarted() async {
    if (!_shouldKeepSocketAlive || !_isTrackingAllowed) return;
    if (_positionStreamSubscription != null) return;

    try {
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      final LocationPermission permission = await Geolocator.checkPermission();
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        return;
      }

      // Re-check: the driver may have gone offline during the awaits above.
      if (!_shouldKeepSocketAlive || !_isTrackingAllowed) return;
      if (_positionStreamSubscription != null) return;

      _positionStreamSubscription = Geolocator.getPositionStream(
        locationSettings: _buildBackgroundLocationSettings(),
      ).listen(
        (Position position) {
          if (position.latitude == 0.0 && position.longitude == 0.0) return;
          _latestPosition = position;
          final now = DateTime.now();
          if (_lastSentAt == null || now.difference(_lastSentAt!).inSeconds >= 3) {
            _sendPosition(position);
          }
        },
        onError: (e) {
          print("⚠️ Background location stream error: $e");
          _positionStreamSubscription?.cancel();
          _positionStreamSubscription = null;
        },
      );
    } catch (e) {
      print("⚠️ ensureBackgroundTrackingStarted error: $e");
    }
  }

  // ================= TIMER =================
  void startTimer() {
    timer?.cancel();

    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (box.read("running") != true) return;

      int? start = box.read("startTime");

      if (start != null) {
        int now = DateTime.now().millisecondsSinceEpoch;
        seconds.value = (now - start) ~/ 1000;
      }
    });
  }

  void pauseTimer() {
    timer?.cancel();
  }

  void stopTimer() {
    timer?.cancel();
    seconds.value = 0;

    box.remove("startTime");
    box.write("running", false);
  }

  // ================= LOGOUT =================
  void logoutReset() {
    _setOnline(false);
    stopTimer();
    stopSocket();
  }

  // ================= INTERNET =================
  // void monitorInternet() {
  //   _connectivitySubscription =
  //       Connectivity().onConnectivityChanged.listen((result) {
  //         if (result.contains(ConnectivityResult.mobile) ||
  //             result.contains(ConnectivityResult.wifi)) {
  //           print("🌐 Internet Back → Reconnect Socket");
  //           connectToSocket();
  //         }
  //       });
  // }
  void monitorInternet() {
    _connectivitySubscription?.cancel();
    _connectivitySubscription =
        Connectivity().onConnectivityChanged.listen((result) {
          if (result.contains(ConnectivityResult.mobile) ||
              result.contains(ConnectivityResult.wifi)) {
            if (_isTrackingAllowed) {
              print("🌐 Internet Back → Reconnect Tracking Socket");
              _shouldKeepSocketAlive = true;
              if (!_isSocketConnected || _channel == null || _channel!.closeCode != null) {
                connectToSocket();
              }
              ensureBackgroundTrackingStarted();
              if (socketTimer == null || !socketTimer!.isActive) {
                startSocketTimer();
              }
            }
          }
        });
  }

  void _scheduleReconnect() {
    if (!_shouldKeepSocketAlive || !_isLoggedIn) return;
    if (_reconnectTimer?.isActive == true) return;
    _reconnectTimer = Timer(const Duration(seconds: 3), () {
      if (_shouldKeepSocketAlive && _isLoggedIn && !_isSocketConnected) {
        print("🔁 Auto-reconnecting tracking socket...");
        connectToSocket();
      }
    });
  }

  // ================= SOCKET =================
  void connectToSocket() {
    if (!_shouldKeepSocketAlive || !_isLoggedIn) return;
    try {
      _reconnectTimer?.cancel();
      _reconnectTimer = null;
      _isSocketConnected = false;

      try {
        _channel?.sink.close();
      } catch (_) {}
      _channel = null;

      final channel = WebSocketChannel.connect(Uri.parse(socketUrl));
      _channel = channel;

      // Ignore late events from a socket that was already closed or replaced,
      // e.g. when the driver goes offline and straight back online.
      channel.ready.then((_) {
        if (!identical(_channel, channel)) return;
        _isSocketConnected = true;
        print("✅ Socket Connected");
        if (_latestPosition != null) {
          _sendPosition(_latestPosition!);
        }
      }).catchError((error) {
        if (!identical(_channel, channel)) return;
        _isSocketConnected = false;
        print("Socket Handshake Error: $error");
        _scheduleReconnect();
      });

      channel.stream.listen(
        (message) => print("Socket Response: $message"),
        onError: (error) {
          if (!identical(_channel, channel)) return;
          _isSocketConnected = false;
          _channel = null;
          print("Socket Error: $error");
          _scheduleReconnect();
        },
        onDone: () {
          if (!identical(_channel, channel)) return;
          _isSocketConnected = false;
          _channel = null;
          print("Socket Closed");
          _scheduleReconnect();
        },
        cancelOnError: true,
      );
    } catch (e) {
      _isSocketConnected = false;
      print("❌ Socket Connection Error: $e");
      _scheduleReconnect();
    }
  }

  /// 🔥 5 SECOND TIMER
  void startSocketTimer() {
    socketTimer?.cancel();

    socketTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      sendLocationUpdate();
    });
  }

  Future<String> _resolvePostcode(double lat, double lng) async {
    // 1. Native Geocoding
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng)
          .timeout(const Duration(seconds: 4));
      for (var place in placemarks) {
        if (place.postalCode != null && place.postalCode!.trim().isNotEmpty) {
          return place.postalCode!.trim();
        }
      }
    } catch (_) {}

    // 2. Nominatim HTTP Fallback
    try {
      final dio = Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 4),
        receiveTimeout: const Duration(seconds: 4),
        headers: {'User-Agent': 'NexusDriverApp/1.0'},
      ));
      final response = await dio.get(
        'https://nominatim.openstreetmap.org/reverse',
        queryParameters: {
          'format': 'jsonv2',
          'lat': lat,
          'lon': lng,
          'addressdetails': '1',
        },
      );
      if (response.statusCode == 200 && response.data != null) {
        final address = response.data['address'];
        if (address != null && address['postcode'] != null) {
          final pc = address['postcode'].toString().trim();
          if (pc.isNotEmpty) return pc;
        }
      }
    } catch (_) {}

    return "";
  }

  void _updateZoneIfMoved(double lat, double lng) {
    if (_isGeocoding) return;

    if (_lastGeocodedLat != null && _lastGeocodedLng != null && _lastGeocodeTime != null) {
      double distance = Geolocator.distanceBetween(_lastGeocodedLat!, _lastGeocodedLng!, lat, lng);
      int secondsPassed = DateTime.now().difference(_lastGeocodeTime!).inSeconds;
      if (distance < 150 && secondsPassed < 25 && currentZone.isNotEmpty) {
        return;
      }
    }

    _isGeocoding = true;
    _resolvePostcode(lat, lng).then((resolved) {
      if (resolved.isNotEmpty) {
        currentZone = resolved;
        box.write('last_known_zone', resolved);
        _lastGeocodedLat = lat;
        _lastGeocodedLng = lng;
        _lastGeocodeTime = DateTime.now();
        print("📮 [TimerController] Zone updated: $currentZone");
      }
    }).catchError((e) {
      print("⚠️ [TimerController] Zone error: $e");
    }).whenComplete(() {
      _isGeocoding = false;
    });
  }

  Future<void> _sendPosition(Position position) async {
    try {
      if (!_shouldKeepSocketAlive || !_isLoggedIn) return;
      if (position.latitude == 0.0 && position.longitude == 0.0) {
        print("❌ Invalid Location (0,0)");
        return;
      }

      var connectivity = await Connectivity().checkConnectivity();
      if (connectivity.contains(ConnectivityResult.none)) {
        print("❌ No Internet → Skip");
        return;
      }

      var driverId = box.read('id');
      if (driverId == null) return;

      if (currentZone.isEmpty) {
        currentZone = box.read('last_known_zone') ?? "";
      }
      _updateZoneIfMoved(position.latitude, position.longitude);

      final data = jsonEncode({
        "driverId": driverId,
        "lat": position.latitude,
        "lng": position.longitude,
        "zone": currentZone,
      });

      if (_channel == null || _channel!.closeCode != null || !_isSocketConnected) {
        print("🔁 Reconnecting Socket...");
        connectToSocket();
        return;
      }

      _channel!.sink.add(data);
      _lastSentAt = DateTime.now();
      print("📡 Sent: $data");
    } catch (e) {
      _isSocketConnected = false;
      print("❌ Location/Socket Error: $e");
      _scheduleReconnect();
    }
  }

  Future<void> sendLocationUpdate() async {
    if (!_shouldKeepSocketAlive || !_isLoggedIn || _isSendingLocation) return;
    _isSendingLocation = true;
    try {
      await ensureBackgroundTrackingStarted();

      final Position? pos = await currentPosition();
      if (pos != null) {
        await _sendPosition(pos);
      }
    } catch (e) {
      print("❌ Location/Socket Error: $e");
    } finally {
      _isSendingLocation = false;
    }
  }

  void stopSocket() {
    print("=== STOP SOCKET ===");

    _shouldKeepSocketAlive = false;
    _isSocketConnected = false;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;

    socketTimer?.cancel();
    socketTimer = null;

    _positionStreamSubscription?.cancel();
    _positionStreamSubscription = null;

    try {
      // Clients may only send 1000 or 3000-4999; 1001 (goingAway) throws.
      _channel?.sink.close(status.normalClosure);
    } catch (_) {}

    _channel = null;
  }

  // ================= LIFECYCLE =================
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      pauseTimer();
    }

    if (state == AppLifecycleState.resumed) {
      if (box.read("running") == true) {
        startTimer();
      }

      if (_isTrackingAllowed) {
        _shouldKeepSocketAlive = true;
        if (!_isSocketConnected || _channel == null || _channel!.closeCode != null) {
          connectToSocket();
        }
        ensureBackgroundTrackingStarted();
        if (socketTimer == null || !socketTimer!.isActive) {
          startSocketTimer();
        }
      }
    }

    if (state == AppLifecycleState.detached) {
      stopSocket();
    }
  }

  @override
  void onClose() {
    _connectivitySubscription?.cancel();
    _connectivitySubscription = null;
    stopSocket();
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  // ================= FORMAT =================
  String formatTime(int sec) {
    int hours = sec ~/ 3600;
    int minutes = (sec % 3600) ~/ 60;
    int secs = sec % 60;

    return '${hours}hr ${minutes}min ${secs}sec';
  }
}
///==========================================
// class TimerController extends GetxController with WidgetsBindingObserver {
//   var seconds = 0.obs;
//   Timer? timer;
//   Timer? socketTimer;
//   WebSocketChannel? _channel;
//   StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
//   final box = GetStorage();
//
//   // 🔹 Socket URL
//   // final String socketUrl = "ws://192.168.110.5:5000/websocket/driver-tracking";
//   final String socketUrl = "ws://158.220.92.206:5000/websocket/driver-tracking";
//   final String socketUrl = "wss://www.nexustechnologys.com/websocket/driver-tracking";
//
//   @override
//   void onInit() {
//     super.onInit();
//     WidgetsBinding.instance.addObserver(this);
//
//     // 1. Screen off mode fix
//     WakelockPlus.enable();
//
//     // 2. Initial Connect
//     connectToSocket();
//
//     // 3. Start Har 13 Sec wala timer
//     startSocketTimer();
//
//     // 4. Internet monitoring start karein
//     monitorInternet();
//
//     // 5. Purana timer logic
//     int lastOpen = box.read("lastOpen") ?? 0;
//     int now = DateTime.now().millisecondsSinceEpoch;
//     if (now - lastOpen > 1500) {
//       seconds.value = 0;
//       box.write("timer", 0);
//     } else {
//       seconds.value = box.read("timer") ?? 0;
//     }
//     startTimer();
//   }
//
//   // 🔹 Internet Monitoring: Net on hotay hi trigger hoga
//   void monitorInternet() {
//     _connectivitySubscription = Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> result) {
//       if (result.contains(ConnectivityResult.mobile) || result.contains(ConnectivityResult.wifi)) {
//         print("--- Internet Connected: Reconnecting Socket ---");
//         connectToSocket();
//       } else {
//         print("--- Internet Disconnected ---");
//       }
//     });
//   }
//
//   // 🔹 Socket Connection Logic
//   void connectToSocket() {
//     try {
//       _channel?.sink.close(); // Purana close karein
//       _channel = WebSocketChannel.connect(Uri.parse(socketUrl));
//       _channel!.stream.listen(
//             (message) => print("Socket Response: $message"),
//         onError: (error) {
//           print("Socket Error: $error");
//           // Reconnect logic is handled by timer and connectivity
//         },
//         onDone: () => print("Socket Stream Closed"),
//       );
//       print("--- WebSocket Attempting Connection ---");
//     } catch (e) {
//       print("--- Socket Connection Error: $e ---");
//     }
//   }
//
//   // 🔹 13 Second Periodic Timer
//   void startSocketTimer() {
//     socketTimer?.cancel();
//     socketTimer = Timer.periodic(Duration(seconds: 13), (t) {
//       sendLocationUpdate();
//     });
//   }
//
//   // 🔹 Location fetch aur socket hit
//   Future<void> sendLocationUpdate() async {
//     try {
//       // Check internet before location fetch
//       var connectivityResult = await (Connectivity().checkConnectivity());
//       if (connectivityResult.contains(ConnectivityResult.none)) {
//         print("--- No Internet: Skipping Socket Hit ---");
//         return;
//       }
//
//       Position position = await Geolocator.getCurrentPosition(
//           desiredAccuracy: LocationAccuracy.high
//       );
//
//       var driverId = box.read('id');
//
//       if (driverId != null) {
//         final data = jsonEncode({
//           "driverId": driverId,
//           "lat": position.latitude,
//           "lng": position.longitude
//         });
//
//         // Agar channel disconnect hai to reconnect karein
//         if (_channel == null || _channel!.closeCode != null) {
//           connectToSocket();
//         }
//
//         _channel!.sink.add(data);
//         print("--- Socket Sent: $data ---");
//       }
//     } catch (e) {
//       print("--- Error in sendLocationUpdate: $e ---");
//     }
//   }
//
//   void stopSocket() {
//     WakelockPlus.disable();
//     _connectivitySubscription?.cancel();
//     socketTimer?.cancel();
//     _channel?.sink.close(status.goingAway);
//     _channel = null;
//     print("--- WebSocket & Monitoring Stopped ---");
//   }
//
//   // --- Standard Timer Logic ---
//   void startTimer() {
//     timer?.cancel();
//     box.write("running", true);
//     timer = Timer.periodic(Duration(seconds: 1), (_) {
//       seconds.value++;
//       box.write("timer", seconds.value);
//       box.write("lastOpen", DateTime.now().millisecondsSinceEpoch);
//     });
//   }
//   ////======================
//   // void startTimer() {
//   //   timer?.cancel();
//   //   box.write("running", true);
//   //
//   //   // Agar pehle se start time nahi hai to abhi ka save karein
//   //   if (box.read("startTime") == null) {
//   //     box.write("startTime", DateTime.now().millisecondsSinceEpoch);
//   //   }
//   //
//   //   timer = Timer.periodic(Duration(seconds: 1), (_) {
//   //     // Current time se difference nikalen taake background gap cover ho jaye
//   //     int start = box.read("startTime");
//   //     int now = DateTime.now().millisecondsSinceEpoch;
//   //     seconds.value = (now - start) ~/ 1000;
//   //
//   //     box.write("timer", seconds.value);
//   //   });
//   // }
//
//   void pauseTimer() { timer?.cancel(); }
//
//   void stopTimer() {
//     timer?.cancel();
//     seconds.value = 0;
//     box.write("timer", 0);
//     box.write("running", false);
//   }
//
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
//       pauseTimer();
//     }
//     if (state == AppLifecycleState.detached) {
//       stopTimer();
//       stopSocket();
//     }
//     if (state == AppLifecycleState.resumed) {
//       startTimer();
//       // Resume par check karein connection
//       connectToSocket();
//     }
//   }
//
//   @override
//   void onClose() {
//     stopSocket();
//     WidgetsBinding.instance.removeObserver(this);
//     super.onClose();
//   }
//
//   String formatTime(int sec) {
//     int hours = sec ~/ 3600;
//     int minutes = (sec % 3600) ~/ 60;
//     int secs = sec % 60;
//     return '${hours}hr , ${minutes} mins . ${secs} sec';
//   }
// }
//=====================================
// class TimerController extends GetxController with WidgetsBindingObserver {
//   var seconds = 0.obs;
//   Timer? timer;
//   Timer? socketTimer;
//   WebSocketChannel? _channel;
//   final box = GetStorage();
//
//   final String socketUrl = "ws://192.168.110.5:5000/websocket/driver-tracking";
//
//   @override
//   void onInit() {
//     super.onInit();
//     WidgetsBinding.instance.addObserver(this);
//
//     // 🔹 Screen off hone par CPU ko active rakhne ke liye
//     WakelockPlus.enable();
//
//     connectToSocket();
//     startSocketTimer();
//
//     int lastOpen = box.read("lastOpen") ?? 0;
//     int now = DateTime.now().millisecondsSinceEpoch;
//     if (now - lastOpen > 1500) {
//       seconds.value = 0;
//       box.write("timer", 0);
//     } else {
//       seconds.value = box.read("timer") ?? 0;
//     }
//     startTimer();
//   }
//
//   void connectToSocket() {
//     try {
//       // Purane connection ko saf karein
//       _channel?.sink.close();
//
//       _channel = WebSocketChannel.connect(Uri.parse(socketUrl));
//
//       // 🔹 Listen karna zaroori hai warna socket connect nahi hota kuch cases mein
//       _channel!.stream.listen(
//             (message) => print("Socket Response: $message"),
//         onError: (error) {
//           print("Socket Stream Error: $error");
//           reconnect();
//         },
//         onDone: () {
//           print("Socket Closed by Server");
//           reconnect();
//         },
//       );
//       print("--- WebSocket Attempting Connection ---");
//     } catch (e) {
//       print("--- Socket Connection Error: $e ---");
//     }
//   }
//
//   void reconnect() {
//     Future.delayed(Duration(seconds: 5), () => connectToSocket());
//   }
//
//   void startSocketTimer() {
//     socketTimer?.cancel();
//     socketTimer = Timer.periodic(Duration(seconds: 13), (t) {
//       sendLocationUpdate();
//     });
//   }
//
//   Future<void> sendLocationUpdate() async {
//     try {
//       Position position = await Geolocator.getCurrentPosition(
//           desiredAccuracy: LocationAccuracy.high
//       );
//
//       var driverId = box.read('id');
//
//       if (driverId != null) {
//         final data = jsonEncode({
//           "driverId": driverId,
//           "lat": position.latitude,
//           "lng": position.longitude
//         });
//
//         if (_channel != null) {
//           _channel!.sink.add(data);
//           print("--- Socket Sent: $data ---");
//         } else {
//           print("--- Socket Null, Reconnecting... ---");
//           connectToSocket();
//         }
//       }
//     } catch (e) {
//       print("--- Error in Location/Socket: $e ---");
//     }
//   }
//
//   void stopSocket() {
//     WakelockPlus.disable(); // Battery bachane ke liye disable karein
//     socketTimer?.cancel();
//     _channel?.sink.close(status.goingAway);
//     _channel = null;
//     print("--- WebSocket Stopped ---");
//   }
//
//   // --- Baki methods same raheinge ---
//
//   void startTimer() {
//     timer?.cancel();
//     box.write("running", true);
//     timer = Timer.periodic(Duration(seconds: 1), (_) {
//       seconds.value++;
//       box.write("timer", seconds.value);
//       box.write("lastOpen", DateTime.now().millisecondsSinceEpoch);
//     });
//   }
//
//   void pauseTimer() { timer?.cancel(); }
//
//   void stopTimer() {
//     timer?.cancel();
//     seconds.value = 0;
//     box.write("timer", 0);
//     box.write("running", false);
//   }
//
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     // Background mein timer pause karein lekin socket chalta rahega Wakelock ki wajah se
//     if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
//       pauseTimer();
//     }
//     if (state == AppLifecycleState.detached) {
//       stopTimer();
//       stopSocket();
//     }
//     if (state == AppLifecycleState.resumed) {
//       startTimer();
//       if (_channel == null) connectToSocket();
//     }
//   }
//
//   @override
//   void onClose() {
//     stopSocket();
//     WidgetsBinding.instance.removeObserver(this);
//     super.onClose();
//   }
//
//   String formatTime(int sec) {
//     int hours = sec ~/ 3600;
//     int minutes = (sec % 3600) ~/ 60;
//     int secs = sec % 60;
//     return '${hours}hr , ${minutes} mins . ${secs} sec';
//   }
// }
/////////////////////
// class TimerController extends GetxController with WidgetsBindingObserver {
//   var seconds = 0.obs;
//   Timer? timer;
//   Timer? socketTimer; // 🔹 Har 5 sec wala timer
//   WebSocketChannel? _channel;
//   final box = GetStorage();
//
//   // 🔹 Socket URL (Apna real URL yahan dalein)
//   final String socketUrl = "ws://192.168.110.5:5000/websocket/driver-tracking";
//   // final String socketUrl = "ws://158.220.92.206:5000/websocket/driver-tracking";
//
//   @override
//   void onInit() {
//     super.onInit();
//     WidgetsBinding.instance.addObserver(this);
//
//     // 🔹 Socket Connect aur Periodic update start karein
//     connectToSocket();
//     startSocketTimer();
//
//     int lastOpen = box.read("lastOpen") ?? 0;
//     int now = DateTime.now().millisecondsSinceEpoch;
//
//     if (now - lastOpen > 1500) {
//       seconds.value = 0;
//       box.write("timer", 0);
//     } else {
//       seconds.value = box.read("timer") ?? 0;
//     }
//     startTimer();
//   }
//
//   // 🔹 Socket Connection Logic
//   void connectToSocket() {
//     try {
//       _channel = WebSocketChannel.connect(Uri.parse(socketUrl));
//       print("--- WebSocket Connected ---");
//     } catch (e) {
//       print("--- Socket Connection Error: $e ---");
//     }
//   }
//
//   // 🔹 5 Second Timer Logic
//   void startSocketTimer() {
//     socketTimer?.cancel();
//     socketTimer = Timer.periodic(Duration(seconds: 13), (t) {
//       sendLocationUpdate();
//     });
//   }
//
//   // 🔹 Location Fetch aur Socket par Send karna
//   Future<void> sendLocationUpdate() async {
//     try {
//       // Current location hasil karein
//       Position position = await Geolocator.getCurrentPosition(
//           desiredAccuracy: LocationAccuracy.high
//       );
//
//       var driverId = box.read('id');
//
//       if (driverId != null && _channel != null) {
//         final data = jsonEncode({
//           "driverId": driverId,
//           "lat": position.latitude,
//           "lng": position.longitude
//         });
//
//         _channel!.sink.add(data);
//         print("--- Socket Sent: $data ---");
//       }
//     } catch (e) {
//       print("--- Socket Error or Location Error: $e ---");
//       // Reconnect if fails
//       if (_channel == null) connectToSocket();
//     }
//   }
//
//   // 🔹 Logout par socket band karne ka method
//   void stopSocket() {
//     socketTimer?.cancel();
//     _channel?.sink.close(status.goingAway);
//     _channel = null;
//     print("--- WebSocket Stopped ---");
//   }
//
//   void startTimer() {
//     timer?.cancel();
//     box.write("running", true);
//     timer = Timer.periodic(Duration(seconds: 1), (_) {
//       seconds.value++;
//       box.write("timer", seconds.value);
//       box.write("lastOpen", DateTime.now().millisecondsSinceEpoch);
//     });
//   }
//
//   void pauseTimer() {
//     timer?.cancel();
//   }
//
//   void stopTimer() {
//     timer?.cancel();
//     seconds.value = 0;
//     box.write("timer", 0);
//     box.write("running", false);
//   }
//
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
//       pauseTimer();
//     }
//     if (state == AppLifecycleState.detached) {
//       stopTimer();
//       stopSocket(); // 🔹 App kill hone par socket bhi band
//     }
//     if (state == AppLifecycleState.resumed) {
//       startTimer();
//       if (_channel == null) connectToSocket(); // 🔹 Reconnect on resume
//     }
//   }
//
//   @override
//   void onClose() {
//     stopSocket();
//     box.write("running", false);
//     box.write("timer", 0);
//     pauseTimer();
//     WidgetsBinding.instance.removeObserver(this);
//     super.onClose();
//   }
//
//   String formatTime(int sec) {
//     int hours = sec ~/ 3600;
//     int minutes = (sec % 3600) ~/ 60;
//     int secs = sec % 60;
//     return '${hours}hr , ${minutes} mins . ${secs} sec';
//   }
// }
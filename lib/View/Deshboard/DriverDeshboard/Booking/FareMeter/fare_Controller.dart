// import 'package:driver_app_alpha/Component/Network/API.dart';
// import 'package:driver_app_alpha/View/Deshboard/getNotificationModelByID.dart';
// import 'package:get/get.dart';
// import 'package:get/get_state_manager/src/simple/get_controllers.dart';
// import '../../../../../routes/app_pages.dart';
// import 'fareMeterConfigModel.dart';
//
// class FareController extends GetxController {
//   GetNotificationJobModelById? getNotificationJobModelById;
//
//   bool isLoading = false;
//
//   Future<void> GetJobBYNotification(String id) async {
//
//     isLoading = true;
//
//     update();
//
//     final response = await Api().get("bookings/getbyid/$id");
//
//     if (response.statusCode == 200) {
//       getNotificationJobModelById = GetNotificationJobModelById.fromJson(response.data);
//     }
//
//     isLoading = false;
//     update();
//   }
//
//
//
//
//   FareMeterConfigModel? fareMeterConfigModel;
//
//
//   Future<void> GetfareMeterConfig(String id) async {
//
//
//
//     final response = await Api().get("fare-meter/details?vehicle_type_id=$id");
//
//     if (response.statusCode == 200) {
//       fareMeterConfigModel = FareMeterConfigModel.fromJson(response.data);
//     }
//
//
//     update();
//   }
//
//
//
//   RxBool JobStatusLoader = false.obs;
//
//   JobStatus(int statusId, String jobId) async {
//     JobStatusLoader.value = true;
//
//     final formData = {
//       "booking_status_id": statusId,
//     };
//
//     final response = await Api().post(
//       formData,
//       "bookings/status/$jobId",
//       auth: false,
//     );
//
//     if (response.statusCode == 200) {
//       print("✅ Job status updated successfully");
//
//       /// 👇 ACCEPT
//       if (statusId == 11) {
//         Get.offAllNamed(
//           Routes.ShowAmount,
//           arguments: {
//             'booking_id': jobId,
//           },
//         );
//       }
//
//       // /// 👇 REJECT
//       // else if (statusId == 5) {
//       //   Get.offAllNamed(Routes.driverDashboard);
//       // }
//     }
//
//     JobStatusLoader.value = false;
//   }
//
//
//   RxBool TotalFareLoader = false.obs;
//
//   PostTotalFare(double fare,double extraDropC,double waitingC,double parkingC,double Tfare, String jobId) async {
//     TotalFareLoader.value = true;
//
//     final formData = {
//       "total_charges": Tfare,
//       "parking_charges": parkingC,
//       "waiting_charges": waitingC,
//       "extra_drop_charges": extraDropC,
//       "fares": fare,
//     };
//
//     final response = await Api().post(
//       formData,
//       "bookings/fares/$jobId",
//       auth: false,
//     );
//
//     if (response.statusCode == 200) {
//       print("✅ Job status updated successfully");
//         Get.offAllNamed(
//           Routes.driverDashboard,
//
//         );
//       /// 👇 ACCEPT
//       // if (statusId == 11) {
//       //   Get.offAllNamed(
//       //     Routes.ShowAmount,
//       //     arguments: {
//       //       'booking_id': jobId,
//       //     },
//       //   );
//       // }
//
//       // /// 👇 REJECT
//       // else if (statusId == 5) {
//       //   Get.offAllNamed(Routes.driverDashboard);
//       // }
//     }
//
//     TotalFareLoader.value = false;
//   }
//
// }

import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart' as dio;
import 'package:driver_app_alpha/Component/Network/API.dart';
import 'package:driver_app_alpha/View/Deshboard/getNotificationModelByID.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../../routes/app_pages.dart';
import '../../DriverDeshboard/controller/controller.dart';
import 'ShowAmount/fareMeterShowAmount.dart';
import 'fareMeterConfigModel.dart';

/// Keys used for persisting fare meter state across app restarts.
const String _kFareMeterBookingId    = 'fm_booking_id';
const String _kFareMeterDistance     = 'fm_distance';
const String _kFareMeterTotalFare    = 'fm_total_fare';
const String _kFareMeterWaitCharges  = 'fm_wait_charges';
const String _kFareMeterWaitCount    = 'fm_wait_count';
const String _kFareMeterWaitSeconds  = 'fm_wait_seconds';
const String _kFareMeterRateMile     = 'fm_rate_mile';
const String _kFareMeterRateFare     = 'fm_rate_fare';
/// ISO-8601 timestamp of when the app was paused while waiting was active.
const String _kFareMeterWaitPausedAt = 'fm_wait_paused_at';

class FareController extends GetxController with WidgetsBindingObserver {
  GetNotificationJobModelById? getNotificationJobModelById;

  bool isLoading = false;

  /// -------------------- Payment Types & Stripe QR --------------------
  static const String stripePublishableKey =
      'pk_test_51UfNm7R9cppYgllSu7vKFSmA8sd6CPL7pL2MneIIMH6A1vPTXzXDebHpEjOTLbucZke34UdHMvF3gRuP2z5gLpYk00cRrHZHEO';

  List<Map<String, dynamic>> paymentTypes = [];
  bool isLoadingPaymentTypes = false;
  String? stripePaymentUrl;
  double? stripePaymentFare;
  bool isLoadingStripePayment = false;
  String? stripePaymentError;
  bool isCreditCardPaymentReceived = false;
  String? activeStripeBookingId;

  void clearStripePaymentQr() {
    stripePaymentUrl = null;
    stripePaymentFare = null;
    stripePaymentError = null;
    isLoadingStripePayment = false;
    isCreditCardPaymentReceived = false;
  }

  /// Marks the active Credit Card QR payment as received so Submit becomes visible.
  void markCreditCardPaymentReceived([String? notificationBookingId]) {
    final String? targetId =
        (activeStripeBookingId != null && activeStripeBookingId!.isNotEmpty)
            ? activeStripeBookingId
            : getNotificationJobModelById?.booking?.id?.toString();

    if (notificationBookingId != null &&
        notificationBookingId.trim().isNotEmpty &&
        targetId != null &&
        targetId.trim().isNotEmpty &&
        notificationBookingId.trim() != targetId.trim()) {
      print('⚠️ BOOKING_PAYMENT_RECEIVED ignored for booking '
          '$notificationBookingId (active: $targetId)');
      return;
    }

    isCreditCardPaymentReceived = true;
    update();
    print('✅ Credit card payment received for booking '
        '${targetId ?? notificationBookingId ?? ''}');
  }

  Future<void> createStripePaymentLink({
    required String bookingId,
    required double totalFare,
  }) async {
    isLoadingStripePayment = true;
    stripePaymentError = null;
    isCreditCardPaymentReceived = false;
    if (bookingId.trim().isNotEmpty) {
      activeStripeBookingId = bookingId.trim();
    }
    update();

    try {
      final booking = getNotificationJobModelById?.booking;
      final String email = (booking?.email != null && booking!.email!.trim().isNotEmpty)
          ? booking.email!.trim()
          : (booking?.subsidiary?.email?.trim() ?? '');
      final String mobile = (booking?.mobile != null && booking!.mobile!.trim().isNotEmpty)
          ? booking.mobile!.trim()
          : (booking?.telephone?.trim() ?? '');
      final String companyId =
          (Api().sp.read('company_id') ?? Api().sp.read('selected_company_id') ?? '').toString();
      final String subsidiaryId =
          (booking?.subsidiaryId ?? booking?.subsidiary?.id ?? '').toString();
      final String resolvedBookingId =
          (booking?.id != null && booking!.id!.trim().isNotEmpty)
              ? booking.id!.trim()
              : bookingId;

      final formData = dio.FormData.fromMap({
        'email': email,
        'fare': totalFare.toStringAsFixed(2),
        'mobile': mobile,
        'company_id': companyId,
        'subsidiary_id': subsidiaryId,
        'booking_id': resolvedBookingId,
      });

      final response = await Api().post(
        formData,
        'service/pay',
        auth: false,
        multiPart: true,
        isProgressShow: true,
      );

      if (response != null && response.data != null) {
        final dynamic raw = response.data is String
            ? jsonDecode(response.data as String)
            : response.data;
        if (raw is Map && raw['url'] != null && raw['url'].toString().trim().isNotEmpty) {
          stripePaymentUrl = raw['url'].toString().trim();
          stripePaymentFare = totalFare;
          stripePaymentError = null;
          return;
        }
        stripePaymentError = (raw is Map && raw['message'] != null)
            ? raw['message'].toString()
            : 'Unable to generate payment QR.';
      } else {
        stripePaymentError = 'Unable to generate payment QR.';
      }
    } catch (e) {
      print('createStripePaymentLink Error: $e');
      stripePaymentError = 'Failed to generate payment QR.';
    } finally {
      isLoadingStripePayment = false;
      update();
    }
  }

  Future<void> fetchPaymentTypes() async {
    try {
      isLoadingPaymentTypes = true;
      update();

      final response = await Api().get("enumerations/payment-types/");
      final List<Map<String, dynamic>> loadedTypes = [];

      if (response != null && response.data != null) {
        final dynamic raw = response.data is String
            ? jsonDecode(response.data as String)
            : response.data;
        if (raw is Map && raw['payment_types'] is List) {
          for (final item in (raw['payment_types'] as List)) {
            if (item is Map) {
              loadedTypes.add({
                'id': item['id']?.toString() ?? '',
                'name': item['name']?.toString() ?? '',
                'service': item['service'],
                'background_color': item['background_color'],
                'foreground_color': item['foreground_color'],
              });
            }
          }
        }
      }
      paymentTypes = loadedTypes;
    } catch (e) {
      print("fetchPaymentTypes Error: $e");
    } finally {
      isLoadingPaymentTypes = false;
      update();
    }
  }

  /// -------------------- Fare Meter --------------------
  FareMeterConfigModel? fareMeterConfigModel;

  double distance = 0.0; // in miles
  double totalFare = 10.0;
  double rateCutMile = 0.9;
  double rateCutFare = 2;

  StreamSubscription<Position>? positionStream;
  Position? lastPosition;
  int _meterSessionId = 0;
  Timer? _waitingTimer;
  DateTime? _waitStartTime;
  int _baseWaitingSeconds = 0;
  bool isWaiting = false;
  double currentWaitingCharges = 0.0; // Yeh sirf wait ke charges hain
  int waitButtonClickCount = 0;
  int chargeIntervalCount = 0;
  int totalWaitingSeconds = 0;
  String totalWaitingTimeFormatted = "00:00";

  // ── Persistence helpers ───────────────────────────────────────────────────
  final _box = GetStorage();

  /// Persist current meter state so it survives an app restart.
  void _saveMeterState(String bookingId) {
    _box.write(_kFareMeterBookingId,   bookingId);
    _box.write(_kFareMeterDistance,    distance);
    _box.write(_kFareMeterTotalFare,   totalFare);
    _box.write(_kFareMeterWaitCharges, currentWaitingCharges);
    _box.write(_kFareMeterWaitCount,   chargeIntervalCount);
    _box.write(_kFareMeterWaitSeconds, totalWaitingSeconds);
    _box.write(_kFareMeterRateMile,    rateCutMile);
    _box.write(_kFareMeterRateFare,    rateCutFare);
    // If waiting was active when the app was paused, record the timestamp so
    // elapsed wait time can be recovered on the next launch.
    if (isWaiting && _waitStartTime != null) {
      _box.write(_kFareMeterWaitPausedAt, _waitStartTime!.toIso8601String());
    } else {
      _box.remove(_kFareMeterWaitPausedAt);
    }
  }

  /// Remove all persisted fare meter data (called after ride is completed).
  void clearMeterState() {
    _box.remove(_kFareMeterBookingId);
    _box.remove(_kFareMeterDistance);
    _box.remove(_kFareMeterTotalFare);
    _box.remove(_kFareMeterWaitCharges);
    _box.remove(_kFareMeterWaitCount);
    _box.remove(_kFareMeterWaitSeconds);
    _box.remove(_kFareMeterRateMile);
    _box.remove(_kFareMeterRateFare);
    _box.remove(_kFareMeterWaitPausedAt);
  }

  /// Returns `true` if there is persisted state for the given booking.
  bool hasSavedState(String bookingId) {
    final saved = _box.read<String?>(_kFareMeterBookingId);
    return saved != null && saved == bookingId;
  }

  /// Restore persisted meter state for [bookingId].
  /// When the Android background service was running while the app was killed,
  /// it continuously updated GetStorage with the latest GPS-based values — so
  /// reading from storage here gives us the most up-to-date data automatically.
  void restoreMeterState(String bookingId) {
    // Always read latest values; the background service may have updated them.
    distance              = (_box.read<double?>(_kFareMeterDistance)    ?? 0.0);
    totalFare             = (_box.read<double?>(_kFareMeterTotalFare)   ?? 10.0);
    currentWaitingCharges = (_box.read<double?>(_kFareMeterWaitCharges) ?? 0.0);
    chargeIntervalCount   = (_box.read<int?>(_kFareMeterWaitCount)      ?? 0);
    totalWaitingSeconds   = (_box.read<int?>(_kFareMeterWaitSeconds)    ?? 0);
    rateCutMile           = (_box.read<double?>(_kFareMeterRateMile)    ?? 0.9);
    rateCutFare           = (_box.read<double?>(_kFareMeterRateFare)    ?? 2.0);

    // Fallback: if the background service wasn't running (or for waiting),
    // use the saved paused-at timestamp to estimate missed seconds.
    final pausedAtStr = _box.read<String?>(_kFareMeterWaitPausedAt);
    if (pausedAtStr != null) {
      final pausedAt = DateTime.tryParse(pausedAtStr);
      if (pausedAt != null) {
        final secondsMissed = DateTime.now().difference(pausedAt).inSeconds;
        totalWaitingSeconds += secondsMissed;

        final fareMeter = fareMeterConfigModel?.data?.fareMeter?.first;
        if (fareMeter != null) {
          int intervalSeconds = fareMeter.waitingIntervals ?? 10;
          var firstChargeEntry = fareMeter.waitingCharges?.first;
          double chargePerInterval = 0.0;
          if (firstChargeEntry != null) {
            chargePerInterval =
                double.tryParse(firstChargeEntry['charge'].toString()) ?? 0.0;
          }
          if (intervalSeconds > 0) {
            chargeIntervalCount   = totalWaitingSeconds ~/ intervalSeconds;
            currentWaitingCharges = chargeIntervalCount * chargePerInterval;
          }
        }
      }
      // Clear the marker so it isn't applied twice.
      _box.remove(_kFareMeterWaitPausedAt);
    }

    _updateWaitingTimeFormatted();
    update();
    print('✅ Fare meter state restored for booking $bookingId: '
        'distance=${distance.toStringAsFixed(2)} mi, '
        'fare=£${totalFare.toStringAsFixed(2)}, '
        'waitSecs=$totalWaitingSeconds');
  }

  void _updateWaitingTimeFormatted() {
    int m = totalWaitingSeconds ~/ 60;
    int s = totalWaitingSeconds % 60;
    totalWaitingTimeFormatted =
        '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _waitingTimer?.cancel();
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached ||
        state == AppLifecycleState.inactive) {
      // Snapshot current state so it survives an app kill.
      final bookingId =
          getNotificationJobModelById?.booking?.id?.toString() ?? '';
      if (bookingId.isNotEmpty) {
        _saveMeterState(bookingId);
        print('💾 Fare meter state saved for booking $bookingId');
      }
    } else if (state == AppLifecycleState.resumed && isWaiting) {
      _updateWaitingMetrics();
    }
  }

  void _updateWaitingMetrics() {
    if (!isWaiting || _waitStartTime == null) return;

    final fareMeter = fareMeterConfigModel?.data?.fareMeter?.first;
    if (fareMeter == null) return;

    int intervalSeconds = fareMeter.waitingIntervals ?? 10;
    var firstChargeEntry = fareMeter.waitingCharges?.first;
    double chargePerInterval = 0.0;
    if (firstChargeEntry != null) {
      chargePerInterval = double.tryParse(firstChargeEntry['charge'].toString()) ?? 0.0;
    }

    int elapsedSeconds = DateTime.now().difference(_waitStartTime!).inSeconds;
    totalWaitingSeconds = _baseWaitingSeconds + elapsedSeconds;

    int minutes = totalWaitingSeconds ~/ 60;
    int seconds = totalWaitingSeconds % 60;
    totalWaitingTimeFormatted = "${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}";

    if (intervalSeconds > 0) {
      chargeIntervalCount = totalWaitingSeconds ~/ intervalSeconds;
      currentWaitingCharges = chargeIntervalCount * chargePerInterval;
    }

    // Persist updated waiting state so an app kill doesn't lose progress.
    final bookingId =
        getNotificationJobModelById?.booking?.id?.toString() ?? '';
    if (bookingId.isNotEmpty) _saveMeterState(bookingId);

    update();
  }

  void handleWaitToggle() {
    final fareMeter = fareMeterConfigModel?.data?.fareMeter?.first;
    if (fareMeter == null) return;

    if (!isWaiting) {
      isWaiting = true;
      _waitStartTime = DateTime.now();
      _baseWaitingSeconds = totalWaitingSeconds;

      _waitingTimer?.cancel();
      _waitingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        _updateWaitingMetrics();
      });
    } else {
      isWaiting = false;
      _waitingTimer?.cancel();
      _updateWaitingMetrics();
      _waitStartTime = null;
    }
    update();
  }
  ///==================================
  // void handleWaitToggle() {
  //   final fareMeter = fareMeterConfigModel?.data?.fareMeter?.first;
  //   if (fareMeter == null) return;
  //
  //   int interval = fareMeter.waitingIntervals ?? 10;
  //
  //   // ❌ Galti yahan thi: fareMeter.waitingCharges?.first.charge
  //   // ✅ Sahi Tareeka: Map se value nikalna
  //
  //   var firstChargeEntry = fareMeter.waitingCharges?.first;
  //   double chargePerInterval = 0.0;
  //
  //   if (firstChargeEntry != null) {
  //     // Agar firstChargeEntry ek Map hai (jo ke error se confirm ho raha hai)
  //     // To hum square brackets [] use karenge
  //     chargePerInterval = double.tryParse(firstChargeEntry['charge'].toString()) ?? 0.0;
  //   }
  //
  //   if (!isWaiting) {
  //     isWaiting = true;
  //     waitButtonClickCount++;
  //
  //     _waitingTimer = Timer.periodic(Duration(seconds: interval), (timer) {
  //       currentWaitingCharges += chargePerInterval;
  //       update();
  //     });
  //   } else {
  //     isWaiting = false;
  //     _waitingTimer?.cancel();
  //   }
  //   update();
  // }




  void toggleWaiting() {
    final fareMeter = fareMeterConfigModel?.data?.fareMeter?.first;
    if (fareMeter == null) return;

    int interval = fareMeter.waitingIntervals ?? 10;
    double chargePerInterval = double.tryParse(fareMeter.waitingCharges?.first.charge ?? "0.0") ?? 0.0;

    if (!isWaiting) {
      isWaiting = true;
      waitButtonClickCount++; // Button click count badhayein

      _waitingTimer = Timer.periodic(Duration(seconds: interval), (timer) {
        currentWaitingCharges += chargePerInterval; // Sirf waiting mein add ho raha hai
        update();
      });
    } else {
      isWaiting = false;
      _waitingTimer?.cancel();
    }
    update();
  }

  // Jab driver "Swipe to Clear" karega tab ye call hoga
  Future<void> finalizeFare(int nextStatus, String bookingId) async {
    if (nextStatus == 11) { // 11 is Clear/Completed
      totalFare = totalFare ; // Final merge
    }
    await JobStatusFareMeter(nextStatus, bookingId);
    update();
  }


  bool permissions = true;
  bool hitPermission = false;

  /// -------------------- Fetch Job --------------------
  Future<void> GetJobBYNotification(String id) async {
    try {
      hitPermission = false;
      final response = await Api().get("bookings/get-driver-customer-by-id/$id");

      if (response != null && response.statusCode == 200) {
        final Deshboard deshboardController = Get.isRegistered<Deshboard>()
            ? Get.find<Deshboard>()
            : Get.put(Deshboard());
        if (hitPermission == false) {
          await deshboardController.GetDriverFeature();
          permissions = deshboardController.currentFeatures?.fareMeter ?? permissions;
          hitPermission = true;
        }
        getNotificationJobModelById =
            GetNotificationJobModelById.fromJson(response.data);
      }
    } catch (e) {
      print("GetJobBYNotification Error: $e");
    } finally {
      isLoading = false;
      update();
    }
  }

  /// Updates only pickup, via points, and dropoff fields on the active booking
  /// (used on FareMeterScreen so no other booking fields or features change).
  Future<void> refreshRouteLocationsOnly(String id) async {
    try {
      final currentBooking = getNotificationJobModelById?.booking;
      if (currentBooking == null) {
        await GetJobBYNotification(id);
        return;
      }

      final response =
          await Api().get("bookings/get-driver-customer-by-id/$id");
      if (response != null && response.statusCode == 200) {
        final updatedBooking =
            GetNotificationJobModelById.fromJson(response.data).booking;
        if (updatedBooking != null) {
          currentBooking.pickup = updatedBooking.pickup;
          currentBooking.pickupLatitude = updatedBooking.pickupLatitude;
          currentBooking.pickupLongitude = updatedBooking.pickupLongitude;
          currentBooking.viapoints = updatedBooking.viapoints;
          currentBooking.dropoff = updatedBooking.dropoff;
          currentBooking.dropoffLatitude = updatedBooking.dropoffLatitude;
          currentBooking.dropoffLongitude = updatedBooking.dropoffLongitude;
          update();
        }
      }
    } catch (e) {
      print("refreshRouteLocationsOnly Error: $e");
    }
  }

  /// -------------------- Fetch Fare Config --------------------
  // Future<void> GetfareMeterConfig(String id) async {
  //   final response = await Api().get("fare-meter/details?vehicle_type_id=$id");
  //
  //   if (response.statusCode == 200) {
  //     fareMeterConfigModel = FareMeterConfigModel.fromJson(response.data);
  //     // startMeter();
  //   }
  //
  //   update();
  // }
  /// -------------------- Fetch Fare Config (Fixed) --------------------
  Future<void> GetfareMeterConfig(String id) async {
    final response = await Api().get("fare-meter/details?vehicle_type_id=$id");

    if (response.statusCode == 200) {
      fareMeterConfigModel = FareMeterConfigModel.fromJson(response.data);

      // ✅ Yahan minimum fare ko set karein taake UI pe show ho jaye
      if (fareMeterConfigModel?.data?.fareConfigurations != null &&
          fareMeterConfigModel!.data!.fareConfigurations!.isNotEmpty) {
        totalFare = fareMeterConfigModel!.data!.fareConfigurations![0].minimumFares ?? 10.0;
        rateCutMile = fareMeterConfigModel!.data!.fareConfigurations![0].minimumMiles ?? 9.0;
        rateCutFare = fareMeterConfigModel!.data!.fareConfigurations![0].perMileFares ?? 2;
      }
    }

    update(); // UI ko batayein ke data aa gaya hai
  }
  /// -------------------- Job Status Update --------------------
  RxBool JobStatusLoader = false.obs;

  JobStatus(int statusId, String jobId) async {
    JobStatusLoader.value = true;
    try {
      final formData = {
        "booking_status_id": statusId,
      };

      final response = await Api().post(
        formData,
        "bookings/status/$jobId",
        auth: false,
      );

      if (response != null && (response.statusCode == 200 || response.statusCode == 201)) {
        print("✅ Job status updated successfully");

        if (statusId == 3 || statusId == 9) {
          await startMeter(bookingId: jobId);
        }

        if (statusId == 11) {
          stopMeter();

          Get.offAllNamed(
            Routes.ShowAmount,
            arguments: {
              'booking_id': jobId,
            },
          );
        }
      }
    } finally {
      JobStatusLoader.value = false;
    }
  }


  JobStatusFareMeter(int statusId, String jobId) async {
    JobStatusLoader.value = true;
    try {
      final formData = {
        "booking_status_id": statusId,
      };

      final response = await Api().post(
        formData,
        "bookings/status/$jobId",
        auth: false,
      );

      if (response != null && (response.statusCode == 200 || response.statusCode == 201)) {
        print("✅ Job status updated successfully");

        if (statusId == 9 || statusId == 3) {
          await startMeter(bookingId: jobId);
        }

        if (statusId == 11) {
          stopMeter();
          clearMeterState(); // ✅ Wipe persisted state now that ride is done
          Get.offAllNamed(
            Routes.FareMeterShowAmount,
            arguments: {
              'booking_id': jobId,
              'meter_fare': totalFare,
              'waitCharge': currentWaitingCharges,
              "waiting_interval_count": chargeIntervalCount,
              'waiting_time': totalWaitingTimeFormatted,
            },
          );
        }
      } else {
        print("❌ JobStatusFareMeter failed: statusCode=${response?.statusCode}");
      }
    } finally {
      JobStatusLoader.value = false;
    }
  }


  RxBool RecoverJOBLoader = false.obs;
  RecoverJOB( int jobId) async {
    RecoverJOBLoader.value = true;
    final response = await Api().post(
      {},
      "bookings/recover-driver-booking/$jobId",
      auth: false,
    );

    if (response.statusCode == 200) {
      print("✅ Job status updated successfully");


    }

    RecoverJOBLoader.value = false;
  }

  RxBool nopickupJOBLoader = false.obs;
  nopickup( int jobId) async {
    nopickupJOBLoader.value = true;
    final response = await Api().post(
      {},
      "bookings/no-pickup-driver-booking/$jobId",
      auth: false,
    );

    if (response.statusCode == 200) {
      print("✅ Job status updated successfully");


    }

    nopickupJOBLoader.value = false;
  }
  /// -------------------- START Fare Meter --------------------

  Future<void> startMeter({bool resume = false, String? bookingId}) async {
    final int sessionId = ++_meterSessionId;

    // Cancel any previous GPS subscription before starting a new one.
    await positionStream?.cancel();
    positionStream = null;

    if (!resume) {
      // Fresh start – reset all values
      distance = 0.0;

      final configs = fareMeterConfigModel?.data?.fareConfigurations;
      if (configs != null && configs.isNotEmpty) {
        totalFare   = configs[0].minimumFares ?? 10.0;
        rateCutMile = configs[0].minimumMiles ?? 9.0;
        rateCutFare = configs[0].perMileFares ?? 2;
      } else {
        totalFare   = 10.0;
        rateCutMile = 9.0;
        rateCutFare = 2;
      }
    }
    // If resume == true, distance/fare/wait values were already restored by
    // restoreMeterState() before startMeter() was called; we just reconnect GPS.

    lastPosition = null;

    final String activeBookingId = (bookingId != null && bookingId.isNotEmpty)
        ? bookingId
        : (getNotificationJobModelById?.booking?.id?.toString() ?? '');
    if (activeBookingId.isNotEmpty) {
      _saveMeterState(activeBookingId);
    }
    update();

    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      print("❌ Location services are disabled — fare meter cannot start");
      Get.snackbar(
        "Location Off",
        "Please turn on GPS / Location Services to run the fare meter.",
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      print("❌ Location permission denied — fare meter cannot start");
      Get.snackbar(
        "Permission Required",
        "Please allow location permission to run the fare meter.",
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (sessionId != _meterSessionId) return;

    await Get.find<TimerController>().goOnlineForJob();
    if (sessionId != _meterSessionId) return;

    final LocationSettings locationSettings = defaultTargetPlatform == TargetPlatform.android
        ? AndroidSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 5,
            intervalDuration: const Duration(seconds: 5),
            foregroundNotificationConfig: const ForegroundNotificationConfig(
              notificationTitle: 'Ride in progress',
              notificationText: 'Tracking your location to calculate the fare.',
              notificationChannelName: 'Driver Live Tracking',
              enableWakeLock: true,
              setOngoing: true,
            ),
          )
        : (defaultTargetPlatform == TargetPlatform.iOS
            ? AppleSettings(
                accuracy: LocationAccuracy.high,
                activityType: ActivityType.automotiveNavigation,
                distanceFilter: 5,
                pauseLocationUpdatesAutomatically: false,
                showBackgroundLocationIndicator: true,
                allowBackgroundLocationUpdates: true,
              )
            : const LocationSettings(
                accuracy: LocationAccuracy.high,
                distanceFilter: 5,
              ));

    positionStream = Geolocator.getPositionStream(locationSettings: locationSettings)
        .listen(
      (Position position) {
        if (position.accuracy > 100) return;

        if (lastPosition == null) {
          lastPosition = position;
          return;
        }

        double d = Geolocator.distanceBetween(
          lastPosition!.latitude,
          lastPosition!.longitude,
          position.latitude,
          position.longitude,
        );

        if (d > 5) {
          distance += d / 1609.34; // Meters to Miles exact
          calculateFare(); // Fare calculate karein
          // Persist distance/fare on every GPS update so app kill loses min data.
          final currentBookingId = activeBookingId.isNotEmpty
              ? activeBookingId
              : (getNotificationJobModelById?.booking?.id?.toString() ?? '');
          if (currentBookingId.isNotEmpty) _saveMeterState(currentBookingId);
          update(); // UI update karein
          lastPosition = position;
        }
      },
      onError: (error) {
        print("❌ Fare meter GPS stream error: $error");
      },
    );
  }
  /// -------------------- STOP Fare Meter --------------------
  void stopMeter() {
    _meterSessionId++;
    positionStream?.cancel();
    positionStream = null;
    _waitingTimer?.cancel();
    _waitingTimer = null;
    isWaiting = false;
  }

  /// -------------------- CALCULATE FARE --------------------


  // void calculateFare() {
  //   double baseFare = 10.0;
  //   if (fareMeterConfigModel != null) {
  //     baseFare = fareMeterConfigModel!.data!.fareConfigurations![0].minimumFares ?? 10.0;
  //   }
  //
  //   if (distance < 0.9) {
  //     // 0.9 miles se kam par sirf minimum fare
  //     totalFare = baseFare;
  //   } else {
  //     // Pehla jump 0.9 par lag gaya (Base + 2)
  //     // Uske baad jitna distance bacha, usay 1.0 mile se divide karenge
  //     double remainingDistance = distance - 0.9;
  //
  //     // (remainingDistance / 1.0).floor() har 1 mile baad jump dega
  //     int extraJumps = (remainingDistance / 1.0).floor();
  //
  //     // Total Fare = Base + Pehla Jump (2.0) + Baqi Jumps
  //     totalFare = baseFare + 2.0 + (extraJumps * 2.0);
  //   }
  //
  //   print("Distance: ${distance.toStringAsFixed(2)} | Total Fare: $totalFare");
  //   update();
  // }
  void calculateFare() {
    double baseFare = 10.0;
    double pricePerMile = 2;

    final configs = fareMeterConfigModel?.data?.fareConfigurations;
    if (configs != null && configs.isNotEmpty) {
      baseFare = configs[0].minimumFares ?? 10.0;
      pricePerMile = configs[0].perMileFares ?? 10.0;
    }

    // 1. Agar distance 0.9 mile tak hai, to sirf base fare (£10) dikhao
    if (distance <= rateCutMile) {
      totalFare = baseFare;
    }
    else {
      // 2. 0.9 mile ke baad ka bacha hua distance nikalen
      double remainingDistance = distance - rateCutMile;

      // 3. Har 0.1 mile (ya yards) ke interval ki price (£0.20)
      double interval = 0.1;
      double pricePerInterval = pricePerMile * interval; // £2.0 / 10 = £0.20

      /* 4. Kitne intervals cross ho chuke hain?
       Hum 'ceil' use karenge taake jaise hi 0.91 ho, agla step (£0.20) add ho jaye.
       Agar aap chahte hain ke 1.0 mile pura hone par barhay, to   'floor' use karen.
    */
      int steps = (remainingDistance / interval).ceil();

      // Total fare = Base Fare + (steps * 0.20)
      totalFare = baseFare + (steps * pricePerInterval);
    }

    print("Distance: ${distance.toStringAsFixed(2)} mi | Total Fare: £${totalFare.toStringAsFixed(2)}");
    update();
  }
  /// -------------------- Post Total Fare --------------------
  RxBool TotalFareLoader = false.obs;

  Future<bool> PostTotalFaree(
      double fare,
      double extraDropC,
      double waitingC,
      double parkingC,
      double Tfare,
      String jobId) async {

    TotalFareLoader.value = true;

    final formData = {
      "total_charges": Tfare,
      "parking_charges": parkingC,
      "waiting_charges": waitingC,
      "extra_drop_charges": extraDropC,
      "fares": fare,
    };

    try {
      final response = await Api().post(
        formData,
        "bookings/fares/$jobId",
        auth: false,
      );

      if (response.statusCode == 200) {
        print("✅ Fare posted successfully");
        return true;
      }
      return false;
    } catch (e) {
      print("PostTotalFaree Error: $e");
      return false;
    } finally {
      TotalFareLoader.value = false;
    }
  }

  Future<void> PostTotalFare({
    required double fare,
    required double extraDropC,
    required double waitingC,
    required double parkingC,
    required double Tfare,
    required String jobId,
    required bool isFob,
    String? newBookingId,
  }) async {
    TotalFareLoader.value = true;

    final formData = {
      "total_charges": Tfare,
      "parking_charges": parkingC,
      "waiting_charges": waitingC,
      "extra_drop_charges": extraDropC,
      "fares": fare,
    };

    try {
      final response = await Api().post(
        formData,
        "bookings/fares/$jobId",
        auth: false,
      );

      if (response.statusCode == 200) {
        print("✅ Fare posted successfully");

        if (isFob == true) {
          final targetBookingId = (newBookingId != null && newBookingId.isNotEmpty)
              ? newBookingId
              : jobId;

          Get.offAllNamed(
            Routes.RideInfoFareMeter,
            arguments: {'booking_id': targetBookingId},
          );
        } else {
          Get.offAllNamed(Routes.driverDashboard);
        }
      }
    } catch (e) {
      print("Fare Post Error: $e");
    } finally {
      TotalFareLoader.value = false;
    }
  }

  Future<Map<String, dynamic>> GetFobStatus(int driverId) async {
    try {
      var response = await Api().get("bookings/driver-fob/$driverId");

      if (response.statusCode == 200) {
        bool isFob = response.data['fob'] ?? false;
        String? newBookingId = response.data['booking_id']?.toString();

        return {
          "isFob": isFob,
          "booking_id": newBookingId,
        };
      }
    } catch (e) {
      print("FOB Check Error: $e");
    }

    return {
      "isFob": false,
      "booking_id": null,
    };
  }
}
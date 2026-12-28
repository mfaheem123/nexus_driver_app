import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/FareMeter/fare_Controller.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/DriverDeshboard/controller/controller.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/PlotScreen/controller/plot_controller.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Statistics/Controller/statistics_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Compact, high-visibility spinner shown directly inside buttons/cards before navigation.
class ButtonLoadingSpinner extends StatelessWidget {
  final Color color;
  final double size;
  final double strokeWidth;

  const ButtonLoadingSpinner({
    super.key,
    this.color = Colors.white,
    this.size = 24,
    this.strokeWidth = 2.6,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        color: color,
        strokeWidth: strokeWidth,
      ),
    );
  }
}

/// Preloads ride booking details, driver features, and optionally fare meter config
/// in parallel before navigating so the next screen renders without a white loader.
Future<void> preloadBookingForRide(
  String bookingId, {
  bool loadMeterConfig = false,
  String vehicleTypeId = '',
}) async {
  final fareController = Get.isRegistered<FareController>()
      ? Get.find<FareController>()
      : Get.put(FareController(), permanent: true);
  final dashboardController = Get.isRegistered<Deshboard>()
      ? Get.find<Deshboard>()
      : Get.put(Deshboard(), permanent: true);

  dashboardController.loadCachedDriverFeatures();

  final tasks = <Future<void>>[
    if (bookingId.isNotEmpty) fareController.GetJobBYNotification(bookingId),
    if (dashboardController.currentFeatures == null)
      () async {
        await dashboardController.GetDriverFeature();
      }(),
    if (loadMeterConfig) fareController.GetfareMeterConfig(vehicleTypeId),
  ];

  if (tasks.isNotEmpty) {
    await Future.wait(tasks);
  }
}

/// Preloads core Driver Dashboard data in parallel so the dashboard opens directly
/// without showing a loading spinner after login or token verification.
Future<void> preloadDashboardData() async {
  final dashboard = Get.isRegistered<Deshboard>()
      ? Get.find<Deshboard>()
      : Get.put(Deshboard(), permanent: true);

  Future<void> safeCall(Future<dynamic> Function() fn) async {
    try {
      await fn();
    } catch (e) {
      debugPrint('preloadDashboardData task error: $e');
    }
  }

  await Future.wait([
    safeCall(() async => await dashboard.driverDetail()),
    safeCall(() async => await dashboard.GettodayEarning()),
    safeCall(() async => await dashboard.GetotalEarning()),
    safeCall(() async => await dashboard.jobStatusCheck()),
    safeCall(() async => await dashboard.GetDriverFeature()),
  ]);
}

/// Preloads Statistics payment types and summary in parallel before opening StatisticsScreen.
Future<void> preloadStatisticsData() async {
  final statsCtrl = Get.isRegistered<StatisticsController>()
      ? Get.find<StatisticsController>()
      : Get.put(StatisticsController());
  await statsCtrl.ensureLoaded();
}

/// Preloads Plot zone availability before opening PlotScreen.
Future<void> preloadPlotData() async {
  final plotCtrl = Get.isRegistered<PlotController>()
      ? Get.find<PlotController>()
      : Get.put(PlotController());
  await plotCtrl.ensureLoaded();
}

import 'package:driver_app_alpha/Component/location_disclosure_dialog.dart';
import 'package:driver_app_alpha/Component/notification_disclosure_dialog.dart';
import 'package:driver_app_alpha/Location/location_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/route_manager.dart';
import 'package:location/location.dart';
import 'package:permission_handler/permission_handler.dart' as handler;

class LocationService {
  LocationService.init();
  static LocationService instance = LocationService.init();

  final Location _location = Location();
  Future<bool> checkForServiceAvailability() async {
    bool isEnabled = await _location.serviceEnabled();
    if (isEnabled) {
      return Future.value(true);
    }

    isEnabled = await _location.requestService();

    if (isEnabled) {
      return Future.value(true);
    }

    return Future.value(false);
  }

  Future<bool> checkForPermission() async {
    PermissionStatus status = await _location.hasPermission();

    if (status == PermissionStatus.denied) {
      final bool agreed = await showLocationDisclosureDialog();
      if (!agreed) {
        return false;
      }
      status = await _location.requestPermission();
      if (status == PermissionStatus.granted) {
        await showNotificationDisclosureDialog();
        return true;
      }
      return false;
    }
    if (status == PermissionStatus.deniedForever) {
      Get.snackbar("Permission Needed",
          "We use permission to get your location in order to give your service",
          onTap: (snack) async {
        await handler.openAppSettings();
      }).show();
      return false;
    }

    await showNotificationDisclosureDialog();
    return Future.value(true);
  }

  Future<void> getUserLocation({required LocationController controller}) async {
    controller.updateIsAccessingLocation(true);
    try {
      if (!(await checkForServiceAvailability())) {
        controller.errorDescription.value = "Service not enabled";
        return;
      }
      if (!(await checkForPermission())) {
        controller.errorDescription.value = "Permission not given";
        return;
      }

      final LocationData data = await _location.getLocation().timeout(
        const Duration(seconds: 10),
      );
      controller.errorDescription.value = ""; 
      controller.updateUserLocation(data);
    } catch (e) {
      debugPrint("Error getting location: $e");
      controller.errorDescription.value = "Could not fetch location. Please tap Retry.";
    } finally {
      controller.updateIsAccessingLocation(false);
    }
  }
}




// class nam extends StatefulWidget {
//   const nam({super.key});

//   @override
//   State<nam> createState() => _namState();
// }

// class _namState extends State<nam> {
//   @override
//   Widget build(BuildContext context) {
//       final LocationController locationController =
//       Get.put<LocationController>(LocationController());
//   @override
//   void initState() {
//     LocationService.instance.getUserLocation(controller: locationController);
//     super.initState();
//   }

//     return Scaffold(
//       body: Center(
//         child: Obx(() {
//           return locationController.isAccessingLocation.value
//               ? const Column(
//                   children: [
//                     CircularProgressIndicator(),
//                     Text("Accessing Location")
//                   ],
//                 )
//               : locationController.errorDescription.value.isNotEmpty ||
//                       locationController.userLocation.value == null
//                   ? Column(
//                       children: [
//                         Text(locationController.errorDescription.value),
//                       ],
//                     )
//                   : 
//         }
//         ),
//       ),
//      // This trailing comma makes auto-formatting nicer for build methods.
//     );
  

//   }
// }
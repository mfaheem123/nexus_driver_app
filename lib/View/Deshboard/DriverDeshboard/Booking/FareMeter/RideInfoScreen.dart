
//
// import 'package:driver_app_alpha/Component/textStyle.dart';
// import 'package:driver_app_alpha/Routes/app_pages.dart';
// import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/FareMeter/fare_Controller.dart';
// import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/DriverDeshboard/controller/controller.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:wakelock_plus/wakelock_plus.dart';
// import 'package:geolocator/geolocator.dart';
//
// /// ---------------- STEP ENUM ----------------
// enum RideStep {
//   arrived,
//   start,
//   soonToClear,
//   clear,
// }
//
// /// ---------------- MAIN SCREEN ----------------
// class RideInfoScreen extends StatefulWidget {
//   const RideInfoScreen({super.key});
//
//   @override
//   State<RideInfoScreen> createState() => _RideInfoScreenState();
// }
//
// class _RideInfoScreenState extends State<RideInfoScreen> {
//   final FareController controller = Get.put(FareController());
//   final Deshboard deshboardController = Get.put(Deshboard());
//
//   // Distance check karne ke liye variables
//   double? distanceToPickupInMeters;
//   bool isWithinRange = false;
//   final double allowedDistanceInMeters = 457.2; // 500 Yards = 457.2 Meters
//
//   @override
//   void initState() {
//     super.initState();
//     WakelockPlus.enable();
//     _checkLocationPermissionAndTrack();
//
//     // API Call to fetch driver features when screen initializes
//     deshboardController.GetDriverFeature();
//   }
//
//   // ================= LOCATION TRACKING =================
//   void _checkLocationPermissionAndTrack() async {
//     LocationPermission permission = await Geolocator.checkPermission();
//     if (permission == LocationPermission.denied) {
//       permission = await Geolocator.requestPermission();
//       if (permission == LocationPermission.deniedForever) return;
//     }
//
//     // Live location track karne ke liye stream listen ki
//     Geolocator.getPositionStream(
//       locationSettings: const LocationSettings(
//         accuracy: LocationAccuracy.high,
//         distanceFilter: 10, // Har 10 meter bad update hoga
//       ),
//     ).listen((Position position) {
//       _calculateDistance(position);
//     });
//   }
//
//   void _calculateDistance(Position driverPos) {
//     final booking = controller.getNotificationJobModelById?.booking;
//     if (booking == null) return;
//
//     // Lat/Lng ko double me parse karna
//     final double? pickupLat = double.tryParse(booking.pickupLatitude ?? '');
//     final double? pickupLng = double.tryParse(booking.pickupLongitude ?? '');
//
//     if (pickupLat != null && pickupLng != null) {
//       // Driver aur Pickup ke beech ka distance calculate ho raha hai
//       double distance = Geolocator.distanceBetween(
//         driverPos.latitude,
//         driverPos.longitude,
//         pickupLat,
//         pickupLng,
//       );
//
//       setState(() {
//         distanceToPickupInMeters = distance;
//         isWithinRange = distance <= allowedDistanceInMeters;
//       });
//     }
//   }
//
//   // ================= GOOGLE MAP LAUNCH =================
//   Future<void> openMap(String? lat, String? lng) async {
//     if (lat == null || lng == null || lat.isEmpty || lng.isEmpty) {
//       print("Latitude or longitude is null or empty");
//       return;
//     }
//
//     final url = Uri.parse("https://www.google.com/maps/search/?api=1&query=$lat,$lng");
//
//     try {
//       if (await canLaunchUrl(url)) {
//         await launchUrl(url, mode: LaunchMode.externalApplication);
//       } else {
//         print("Cannot launch URL: $url");
//       }
//     } catch (e) {
//       print("Error launching map: $e");
//     }
//   }
//
//   // ================= CALL PASSENGER =================
//   Future<void> callPassenger(String? number) async {
//     if (number == null || number.isEmpty) return;
//     final url = Uri.parse("tel:$number");
//     try {
//       if (await canLaunchUrl(url)) {
//         await launchUrl(url);
//       } else {
//         print("Cannot launch dialer for $number");
//       }
//     } catch (e) {
//       print("Error launching dialer: $e");
//     }
//   }
//
//   // ================= STEP TEXT =================
//   String getStepText(int statusId) {
//     switch (statusId) {
//       case 15:
//         return "Swipe to Arrive";
//       case 6:
//         return "Swipe to Start Ride";
//       case 3:
//         return "Soon to Clear";
//       case 10:
//         return "Swipe to Clear";
//       default:
//         return "Processing...";
//     }
//   }
//
//   // ================= NEXT STATUS =================
//   int getNextStatusId(int currentStatus) {
//     switch (currentStatus) {
//       case 15:
//         return 6;
//       case 6:
//         return 3;
//       case 3:
//         return 10;
//       case 10:
//         return 11;
//       default:
//         return currentStatus;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final heights = MediaQuery.of(context).size.height;
//     final widths = MediaQuery.of(context).size.width;
//
//     final String bookingId = Get.arguments?['booking_id'] ?? '';
//
//     // 🔥 NESTING FIX: Pehle Deshboard controller ka loader wrap kiya jo flow ensure karega
//     return GetBuilder<Deshboard>(
//       builder: (dashController) {
//         // Agar feature API load ho rahi hai, toh loader block chalega
//         if (dashController.GetDriverFeatureLoader.value) {
//           return const Scaffold(
//             body: Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   CircularProgressIndicator(),
//                   SizedBox(height: 15),
//                   Text(
//                     "Checking app configuration...",
//                     style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//                   ),
//                 ],
//               ),
//             ),
//           );
//         }
//
//         // Jab config verify ho jaye tab hi real body load hogi
//         return GetBuilder<FareController>(
//           initState: (_) {
//             if (bookingId.isNotEmpty) {
//               controller.GetJobBYNotification(bookingId);
//             }
//           },
//           builder: (_controller) {
//             final booking = _controller.getNotificationJobModelById?.booking;
//
//             if (booking == null) {
//               return const Scaffold(
//                 body: Center(child: CircularProgressIndicator()),
//               );
//             }
//
//             final status = booking.bookingStatusId ?? 0;
//
//             /// --- DYNAMIC CONFIGURATION LOGIC ---
//             final dashboardFeatures = dashController.getDriverFeatureModel?.appFeatures;
//
//             // Default hum false set kar rahe hain taaki shuru se hi restriction check pass rahe jab tak true response explicitly na mile
//             final bool showStaNear500YardsFlag = (dashboardFeatures != null && dashboardFeatures.isNotEmpty)
//                 ? (dashboardFeatures.first.features?.showStaNear500Yards ?? false)
//                 : false;
//
//             // Feature flag true hai aur status 15 hai tabhi constraint apply hogi, warna direct allow hoga
//             final bool isArriveButtonLocked = (status == 15 && showStaNear500YardsFlag && !isWithinRange);
//
//             return Scaffold(
//               backgroundColor: theme.bannerTheme.backgroundColor,
//               body: SingleChildScrollView(
//                 child: Column(
//                   children: [
//                     const SizedBox(height: 10),
//                     const Text(
//                       "Job Invitation",
//                       style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 35,
//                           fontWeight: FontWeight.bold),
//                     ),
//                     const SizedBox(height: 10),
//                     Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 10),
//                       child: Container(
//                         width: widths,
//                         decoration: BoxDecoration(
//                           color: theme.canvasColor,
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 18),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               const SizedBox(height: 20),
//
//                               /// DRIVER NAME
//                               Center(
//                                 child: Text(
//                                   booking.driver?.name ?? '',
//                                   style: TextStyle(
//                                     color: theme.textTheme.bodyMedium!.color,
//                                     fontSize: 32,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ),
//
//                               Center(
//                                 child: Text(
//                                   "Now your passenger is waiting.",
//                                   style: TextStyle(
//                                     color: theme.textTheme.bodyMedium!.color,
//                                     fontSize: 20,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ),
//
//                               SizedBox(height: heights / 20),
//                               const Text("Ride Info",
//                                   style: TextStyle(
//                                       fontSize: 27, fontWeight: FontWeight.bold)),
//                               const SizedBox(height: 15),
//
//                               /// CUSTOMER
//                               Row(
//                                 children: [
//                                   const Icon(Icons.person,
//                                       color: Color(0xff2D1264)),
//                                   const SizedBox(width: 10),
//                                   Expanded(
//                                     child: Text(
//                                       booking.name ?? '',
//                                       style: const TextStyle(
//                                           fontSize: 23,
//                                           fontWeight: FontWeight.bold),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                               const SizedBox(height: 15),
//
//                               // ================= PICKUP =================
//                               Row(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   const Icon(Icons.location_pin,
//                                       color: Color(0xff2D1264)),
//                                   const SizedBox(width: 10),
//                                   Expanded(
//                                     child: Column(
//                                       crossAxisAlignment:
//                                       CrossAxisAlignment.start,
//                                       children: [
//                                         const Text("Pick up location",
//                                             style: TextStyle(
//                                                 fontSize: 23,
//                                                 fontWeight: FontWeight.bold)),
//                                         Text(booking.pickup ?? '',
//                                             style:
//                                             const TextStyle(fontSize: 20)),
//                                       ],
//                                     ),
//                                   ),
//                                   IconButton(
//                                     icon:
//                                     const Icon(Icons.location_on_sharp, color: Colors.green),
//                                     onPressed: () {
//                                       openMap(
//                                         booking.pickupLatitude,
//                                         booking.pickupLongitude,
//                                       );
//                                     },
//                                   ),
//                                 ],
//                               ),
//                               const SizedBox(height: 20),
//
//                               // ================= DROPOFF =================
//                               Row(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   const Icon(Icons.location_pin,
//                                       color: Color(0xff2D1264)),
//                                   const SizedBox(width: 10),
//                                   Expanded(
//                                     child: Column(
//                                       crossAxisAlignment:
//                                       CrossAxisAlignment.start,
//                                       children: [
//                                         const Text("Drop off location",
//                                             style: TextStyle(
//                                                 fontSize: 23,
//                                                 fontWeight: FontWeight.bold)),
//                                         Text(booking.dropoff ?? '',
//                                             style:
//                                             const TextStyle(fontSize: 20)),
//                                       ],
//                                     ),
//                                   ),
//                                   IconButton(
//                                     icon: const Icon(Icons.location_on_sharp,
//                                         color: Colors.red),
//                                     onPressed: () {
//                                       openMap(
//                                         booking.dropoffLatitude,
//                                         booking.dropoffLongitude,
//                                       );
//                                     },
//                                   ),
//                                 ],
//                               ),
//
//                               /// ================= FIXED BOOKING NOTES LIST =================
//                               Row(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   const Icon(Icons.note_alt_rounded, color: Color(0xff2D1264)),
//                                   const SizedBox(width: 10),
//                                   Expanded(
//                                     child: Column(
//                                       crossAxisAlignment: CrossAxisAlignment.start,
//                                       children: [
//                                         const Text(
//                                           "Booking Notes",
//                                           style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
//                                         ),
//                                         const SizedBox(height: 8),
//
//                                         Padding(
//                                           padding: const EdgeInsets.only(bottom: 8.0),
//                                           child: Text(
//                                             "• Pickup Note: ${booking.pickupDoorNumber ?? ''}",
//                                             style: const TextStyle(
//                                               fontSize: 19,
//                                               fontWeight: FontWeight.w500,
//                                               color: Colors.black87,
//                                             ),
//                                           ),
//                                         ),
//
//                                         Padding(
//                                           padding: const EdgeInsets.only(bottom: 4.0),
//                                           child: Text(
//                                             "• Dropoff Note: ${booking.dropoffDoorNumber ?? ''}",
//                                             style: const TextStyle(
//                                               fontSize: 19,
//                                               fontWeight: FontWeight.w500,
//                                               color: Colors.black87,
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                               const SizedBox(height: 20),
//
//                               /// FARE + CALL BUTTON
//                               Row(
//                                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Text(
//                                     "Fare: £${booking.fares ?? ''}",
//                                     style: TextStyle(
//                                       color: theme.textTheme.bodyMedium!.color,
//                                       fontSize: 40,
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                   GestureDetector(
//                                     onTap: () {
//                                       callPassenger('01424202020');
//                                     },
//                                     child: const CircleAvatar(
//                                       radius: 28,
//                                       backgroundColor: Colors.green,
//                                       child: Icon(
//                                         Icons.call,
//                                         color: Colors.white,
//                                         size: 28,
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//
//                               const SizedBox(height: 30),
//
//                               // ================= SWIPE BUTTON WITH DISTANCE LOGIC =================
//                               if (status != 11) ...[
//                                 // Warning text sirf tab dikhega jab restriction actual me lock ho
//                                 if (isArriveButtonLocked && distanceToPickupInMeters != null)
//                                   Padding(
//                                     padding: const EdgeInsets.only(bottom: 10),
//                                     child: Center(
//                                       child: Text(
//                                         "Pickup point is ${(distanceToPickupInMeters! * 1.09361).toStringAsFixed(0)} yards away.\nGet within 500 yards to Arrive.",
//                                         textAlign: TextAlign.center,
//                                         style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
//                                       ),
//                                     ),
//                                   ),
//
//                                 SwipeActionButton(
//                                   text: getStepText(status),
//                                   isLocked: isArriveButtonLocked,
//                                   onComplete: () async {
//                                     final nextStatus = getNextStatusId(status);
//                                     await controller.JobStatus(
//                                       nextStatus,
//                                       booking.id.toString(),
//                                     );
//                                     await controller.GetJobBYNotification(
//                                         booking.id.toString());
//                                   },
//                                 ),
//                               ],
//
//                               if (status == 11)
//                                 const Center(
//                                   child: Text(
//                                     "Ride Completed ✅",
//                                     style: TextStyle(
//                                         fontSize: 22,
//                                         fontWeight: FontWeight.bold,
//                                         color: Colors.green),
//                                   ),
//                                 ),
//                               const SizedBox(height: 30),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 30),
//                   ],
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
// }
//
// /// ---------------- SWIPE BUTTON ----------------
// class SwipeActionButton extends StatefulWidget {
//   final String text;
//   final VoidCallback onComplete;
//   final bool isLocked;
//
//   const SwipeActionButton({
//     super.key,
//     required this.text,
//     required this.onComplete,
//     this.isLocked = false,
//   });
//
//   @override
//   State<SwipeActionButton> createState() => _SwipeActionButtonState();
// }
//
// class _SwipeActionButtonState extends State<SwipeActionButton> {
//   double dragX = 0;
//
//   @override
//   Widget build(BuildContext context) {
//     final maxWidth = MediaQuery.of(context).size.width - 140;
//
//     return Container(
//       height: 60,
//       decoration: BoxDecoration(
//         color: widget.isLocked ? Colors.grey.shade400 : Colors.grey.shade300,
//         borderRadius: BorderRadius.circular(40),
//       ),
//       child: Stack(
//         children: [
//           Center(
//             child: Text(
//               widget.isLocked ? "Too Far From Pickup" : widget.text,
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//                 color: widget.isLocked ? Colors.black45 : Colors.black87,
//               ),
//             ),
//           ),
//           GestureDetector(
//             onHorizontalDragUpdate: (details) {
//               if (widget.isLocked) return;
//               setState(() {
//                 dragX += details.delta.dx;
//                 if (dragX < 0) dragX = 0;
//                 if (dragX >= maxWidth) {
//                   widget.onComplete();
//                   dragX = 0;
//                 }
//               });
//             },
//             onHorizontalDragEnd: (_) {
//               setState(() => dragX = 0);
//             },
//             child: Transform.translate(
//               offset: Offset(dragX, 0),
//               child: Container(
//                 width: 60,
//                 height: 60,
//                 decoration: BoxDecoration(
//                   color: widget.isLocked
//                       ? Colors.grey
//                       : const Color.fromARGB(255, 91, 19, 128),
//                   shape: BoxShape.circle,
//                 ),
//                 child: const Icon(
//                   Icons.arrow_forward_ios,
//                   color: Colors.white,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
///=====
// import 'package:driver_app_alpha/Component/textStyle.dart';
// import 'package:driver_app_alpha/Routes/app_pages.dart';
// import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/FareMeter/fare_Controller.dart';
// import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/DriverDeshboard/controller/controller.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:intl/intl.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:wakelock_plus/wakelock_plus.dart';
// import 'package:geolocator/geolocator.dart';
//
// /// ---------------- STEP ENUM ----------------
// enum RideStep {
//   arrived,
//   start,
//   soonToClear,
//   clear,
// }
//
// /// ---------------- MAIN SCREEN ----------------
// class RideInfoScreen extends StatefulWidget {
//   const RideInfoScreen({super.key});
//
//   @override
//   State<RideInfoScreen> createState() => _RideInfoScreenState();
// }
//
// class _RideInfoScreenState extends State<RideInfoScreen> {
//   final FareController controller = Get.put(FareController());
//   final Deshboard deshboardController = Get.put(Deshboard());
//
//   double? distanceToPickupInMeters;
//   bool isWithinRange = false;
//   final double allowedDistanceInMeters = 457.2; // 500 Yards = 457.2 Meters
//
//   @override
//   void initState() {
//     super.initState();
//     WakelockPlus.enable();
//     _checkLocationPermissionAndTrack();
//     deshboardController.GetDriverFeature();
//   }
//
//   // ================= LOCATION TRACKING =================
//   void _checkLocationPermissionAndTrack() async {
//     LocationPermission permission = await Geolocator.checkPermission();
//     if (permission == LocationPermission.denied) {
//       permission = await Geolocator.requestPermission();
//       if (permission == LocationPermission.deniedForever) return;
//     }
//
//     Geolocator.getPositionStream(
//       locationSettings: const LocationSettings(
//         accuracy: LocationAccuracy.high,
//         distanceFilter: 10,
//       ),
//     ).listen((Position position) {
//       _calculateDistance(position);
//     });
//   }
//
//   void _calculateDistance(Position driverPos) {
//     final booking = controller.getNotificationJobModelById?.booking;
//     if (booking == null) return;
//
//     final double? pickupLat = double.tryParse(booking.pickupLatitude ?? '');
//     final double? pickupLng = double.tryParse(booking.pickupLongitude ?? '');
//
//     if (pickupLat != null && pickupLng != null) {
//       double distance = Geolocator.distanceBetween(
//         driverPos.latitude,
//         driverPos.longitude,
//         pickupLat,
//         pickupLng,
//       );
//
//       setState(() {
//         distanceToPickupInMeters = distance;
//         isWithinRange = distance <= allowedDistanceInMeters;
//       });
//     }
//   }
//
//   // ================= GOOGLE MAP LAUNCH =================
//   Future<void> openMap(String? lat, String? lng) async {
//     if (lat == null || lng == null || lat.isEmpty || lng.isEmpty) {
//       print("Latitude or longitude is null or empty");
//       return;
//     }
//     final url = Uri.parse("https://www.google.com/maps/search/?api=1&query=$lat,$lng");
//     try {
//       if (await canLaunchUrl(url)) {
//         await launchUrl(url, mode: LaunchMode.externalApplication);
//       } else {
//         print("Cannot launch URL: $url");
//       }
//     } catch (e) {
//       print("Error launching map: $e");
//     }
//   }
//
//   // ================= CALL PASSENGER =================
//   Future<void> callPassenger(String? number) async {
//     if (number == null || number.isEmpty) return;
//     final url = Uri.parse("tel:$number");
//     try {
//       if (await canLaunchUrl(url)) {
//         await launchUrl(url);
//       } else {
//         print("Cannot launch dialer for $number");
//       }
//     } catch (e) {
//       print("Error launching dialer: $e");
//     }
//   }
//
//   String getStepText(int statusId) {
//     switch (statusId) {
//       case 15:
//         return "Swipe to Arrive";
//       case 6:
//         return "Swipe to Start Ride";
//       case 3:
//         return "Soon to Clear";
//       case 10:
//         return "Swipe to Clear";
//       default:
//         return "Processing...";
//     }
//   }
//
//   int getNextStatusId(int currentStatus) {
//     switch (currentStatus) {
//       case 15:
//         return 6;
//       case 6:
//         return 3;
//       case 3:
//         return 10;
//       case 10:
//         return 11;
//       default:
//         return currentStatus;
//     }
//   }
//
//   Widget _buildStatItem(IconData icon, String title, String value, ThemeData theme) {
//     return Column(
//       children: [
//         Container(
//           padding: const EdgeInsets.all(8),
//           decoration: BoxDecoration(
//             color: const Color(0xff7855CB).withOpacity(0.1),
//             shape: BoxShape.circle,
//           ),
//           child: Icon(icon, color: const Color(0xff7855CB), size: 24),
//         ),
//         const SizedBox(height: 6),
//         Text(
//           title,
//           style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6), fontSize: 11),
//         ),
//         const SizedBox(height: 2),
//         Text(
//           value,
//           style: TextStyle(
//               color: theme.textTheme.bodyMedium?.color,
//               fontSize: 13,
//               fontWeight: FontWeight.bold),
//         ),
//       ],
//     );
//   }
//
//   Widget infoRow(String title, String value, Color? textColor) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4.0),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 95,
//             child: Text(
//               title,
//               style: TextStyle(color: textColor?.withOpacity(0.7), fontSize: 15, fontWeight: FontWeight.bold),
//             ),
//           ),
//           Expanded(
//             child: Text(
//               value,
//               style: TextStyle(color: textColor, fontSize: 15, fontWeight: FontWeight.w500),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final heights = MediaQuery.of(context).size.height;
//     final widths = MediaQuery.of(context).size.width;
//     final String bookingId = Get.arguments?['booking_id'] ?? '';
//
//     return GetBuilder<Deshboard>(
//       builder: (dashController) {
//         if (dashController.GetDriverFeatureLoader.value) {
//           return const Scaffold(
//             body: Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   CircularProgressIndicator(),
//                   SizedBox(height: 15),
//                   Text(
//                     "Checking app configuration...",
//                     style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//                   ),
//                 ],
//               ),
//             ),
//           );
//         }
//
//         return GetBuilder<FareController>(
//           initState: (_) {
//             if (bookingId.isNotEmpty) {
//               controller.GetJobBYNotification(bookingId);
//             }
//           },
//           builder: (_controller) {
//             final booking = _controller.getNotificationJobModelById?.booking;
//
//             if (booking == null) {
//               return const Scaffold(
//                 body: Center(child: CircularProgressIndicator()),
//               );
//             }
//
//             final status = booking.bookingStatusId ?? 0;
//             final dashboardFeatures = dashController.getDriverFeatureModel?.appFeatures;
//
//             final bool showStaNear500YardsFlag =
//             (dashboardFeatures != null && dashboardFeatures.isNotEmpty)
//                 ? (dashboardFeatures.first.features?.showStaNear500Yards ?? false)
//                 : false;
//
//             final bool isArriveButtonLocked =
//             (status == 15 && showStaNear500YardsFlag && !isWithinRange);
//
//             return Scaffold(
//               backgroundColor: theme.bannerTheme.backgroundColor,
//               // ================= FIXED BOTTOM BAR =================
//               bottomNavigationBar: Container(
//                 padding: const EdgeInsets.only(left: 16, right: 16, bottom: 20, top: 10),
//                 decoration: BoxDecoration(
//                   color: theme.canvasColor,
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.1),
//                       blurRadius: 10,
//                       offset: const Offset(0, -4),
//                     )
//                   ],
//                 ),
//                 child: Row(
//                   children: [
//                     // ✅ FIXED LOGIC: "No Pickup" ab Swipe to Arrive (15) AUR Swipe to Start (6) dono par dikhega.
//                     // Jaise hi ride start hogi (status 3 ya agla ho jaega), tabhi ghaib hoga.
//                     if (status == 15 || status == 6) ...[
//                       Expanded(
//                         child: GestureDetector(
//                           onTap: () {
//                             print("No Pickup Button Tapped");
//                           },
//                           child: Container(
//                             height: 52,
//                             decoration: BoxDecoration(
//                               color: Colors.red.shade700,
//                               borderRadius: BorderRadius.circular(30),
//                             ),
//                             child: const Center(
//                               child: Text(
//                                 "No Pickup",
//                                 style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                     ],
//
//                     // --- RECOVER BUTTON ---
//                     Expanded(
//                       child: GestureDetector(
//                         onTap: () {
//                           print("Recover Button Tapped");
//                         },
//                         child: Container(
//                           height: 52,
//                           decoration: BoxDecoration(
//                             color: Colors.orange.shade700,
//                             borderRadius: BorderRadius.circular(30),
//                           ),
//                           child: const Center(
//                             child: Text(
//                               "Recover",
//                               style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               body: SingleChildScrollView(
//                 physics: const BouncingScrollPhysics(),
//                 child: Column(
//                   children: [
//                     const SizedBox(height: 20),
//                     const Text(
//                       "Job Invitation",
//                       style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 32,
//                           fontWeight: FontWeight.bold),
//                     ),
//                     const SizedBox(height: 15),
//                     Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 12),
//                       child: Container(
//                         width: widths,
//                         decoration: BoxDecoration(
//                           color: theme.canvasColor,
//                           borderRadius: BorderRadius.circular(24),
//                         ),
//                         child: Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               /// DRIVER NAME & MESSAGE
//                               Center(
//                                 child: Text(
//                                   booking.driver?.name ?? '',
//                                   style: TextStyle(
//                                     color: theme.textTheme.bodyMedium!.color,
//                                     fontSize: 28,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ),
//                               const SizedBox(height: 4),
//                               Center(
//                                 child: Text(
//                                   "Now your passenger is waiting.",
//                                   style: TextStyle(
//                                     color: theme.textTheme.bodyMedium!.color?.withOpacity(0.7),
//                                     fontSize: 18,
//                                     fontWeight: FontWeight.w500,
//                                   ),
//                                 ),
//                               ),
//
//                               const SizedBox(height: 25),
//                               const Text("Ride Info",
//                                   style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
//                               const SizedBox(height: 15),
//
//                               // ================= PICKUP =================
//                               Row(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   const Padding(
//                                     padding: EdgeInsets.only(top: 4.0),
//                                     child: Icon(Icons.location_pin, color: Color(0xff2D1264), size: 26),
//                                   ),
//                                   const SizedBox(width: 12),
//                                   Expanded(
//                                     child: Column(
//                                       crossAxisAlignment: CrossAxisAlignment.start,
//                                       children: [
//                                         const Text("Pick up location",
//                                             style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//                                         const SizedBox(height: 2),
//                                         Text(booking.pickup ?? '',
//                                             style: TextStyle(fontSize: 17, color: theme.textTheme.bodyMedium!.color?.withOpacity(0.8))),
//                                       ],
//                                     ),
//                                   ),
//                                   IconButton(
//                                     icon: const Icon(Icons.map_rounded, color: Colors.green, size: 28),
//                                     onPressed: () {
//                                       openMap(booking.pickupLatitude, booking.pickupLongitude);
//                                     },
//                                   ),
//                                 ],
//                               ),
//                               const SizedBox(height: 20),
//
//                               // ================= DROPOFF =================
//                               Row(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   const Padding(
//                                     padding: EdgeInsets.only(top: 4.0),
//                                     child: Icon(Icons.location_pin, color: Colors.redAccent, size: 26),
//                                   ),
//                                   const SizedBox(width: 12),
//                                   Expanded(
//                                     child: Column(
//                                       crossAxisAlignment: CrossAxisAlignment.start,
//                                       children: [
//                                         const Text("Drop off location",
//                                             style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//                                         const SizedBox(height: 2),
//                                         Text(booking.dropoff ?? '',
//                                             style: TextStyle(fontSize: 17, color: theme.textTheme.bodyMedium!.color?.withOpacity(0.8))),
//                                       ],
//                                     ),
//                                   ),
//                                   IconButton(
//                                     icon: const Icon(Icons.map_rounded, color: Colors.red, size: 28),
//                                     onPressed: () {
//                                       openMap(booking.dropoffLatitude, booking.dropoffLongitude);
//                                     },
//                                   ),
//                                 ],
//                               ),
//
//                               const SizedBox(height: 25),
//
//                               // ================= SWIPE BUTTON ABOVE THE CARD =================
//                               if (status != 11) ...[
//                                 if (isArriveButtonLocked && distanceToPickupInMeters != null)
//                                   Padding(
//                                     padding: const EdgeInsets.only(bottom: 12),
//                                     child: Center(
//                                       child: Text(
//                                         "Pickup point is ${(distanceToPickupInMeters! * 1.09361).toStringAsFixed(0)} yards away.\nGet within 500 yards to Arrive.",
//                                         textAlign: TextAlign.center,
//                                         style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 15),
//                                       ),
//                                     ),
//                                   ),
//
//                                 SwipeActionButton(
//                                   text: getStepText(status),
//                                   isLocked: isArriveButtonLocked,
//                                   onComplete: () async {
//                                     final nextStatus = getNextStatusId(status);
//                                     await controller.JobStatus(nextStatus, booking.id.toString());
//                                     await controller.GetJobBYNotification(booking.id.toString());
//                                   },
//                                 ),
//                               ],
//
//                               if (status == 11)
//                                 const Center(
//                                   child: Padding(
//                                     padding: EdgeInsets.symmetric(vertical: 10),
//                                     child: Text(
//                                       "Ride Completed ✅",
//                                       style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green),
//                                     ),
//                                   ),
//                                 ),
//
//                               const SizedBox(height: 25),
//
//                               // ================= PASSENGER DETAILS CARD =================
//                               Container(
//                                 width: widths,
//                                 decoration: BoxDecoration(
//                                   borderRadius: BorderRadius.circular(18),
//                                   color: theme.cardColor.withOpacity(0.7),
//                                   border: Border.all(color: const Color(0xff7855CB).withOpacity(0.15), width: 1.5),
//                                   boxShadow: [
//                                     BoxShadow(
//                                       color: Colors.black.withOpacity(0.03),
//                                       blurRadius: 12,
//                                       offset: const Offset(0, 6),
//                                     )
//                                   ],
//                                 ),
//                                 child: Padding(
//                                   padding: const EdgeInsets.all(16.0),
//                                   child: Column(
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       Row(
//                                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                         children: [
//                                           Column(
//                                             crossAxisAlignment: CrossAxisAlignment.start,
//                                             children: [
//                                               Text(
//                                                 "Passenger Details",
//                                                 style: TextStyle(color: theme.textTheme.bodyLarge!.color, fontSize: 19, fontWeight: FontWeight.bold),
//                                               ),
//                                               const SizedBox(height: 4),
//                                               Container(
//                                                 width: 70,
//                                                 height: 3.5,
//                                                 decoration: BoxDecoration(
//                                                   color: const Color(0xff7855CB),
//                                                   borderRadius: BorderRadius.circular(10),
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                           GestureDetector(
//                                             onTap: () => callPassenger('01424202020'),
//                                             child: Container(
//                                               padding: const EdgeInsets.all(10),
//                                               decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
//                                               child: const Icon(Icons.call, color: Colors.white, size: 22),
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                       const SizedBox(height: 20),
//
//                                       // --- Stats Row ---
//                                       Row(
//                                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                         children: [
//                                           _buildStatItem(Icons.person_outline, "Pass", booking.passengers?.toString() ?? "0", theme),
//                                           _buildStatItem(Icons.work_outline, "Luggage", booking.luggages?.toString() ?? "0", theme),
//                                           _buildStatItem(Icons.shopping_bag_outlined, "Hand", booking.handLuggages?.toString() ?? "0", theme),
//                                           _buildStatItem(Icons.alt_route_rounded, "Type", booking.journeyType?.journeyType?.toUpperCase() ?? "N/A", theme),
//                                         ],
//                                       ),
//
//                                       const Padding(
//                                         padding: EdgeInsets.symmetric(vertical: 14),
//                                         child: Divider(thickness: 0.8),
//                                       ),
//
//                                       // --- Info Rows ---
//                                       infoRow("Name:", booking.name?.toUpperCase() ?? "N/A", theme.textTheme.bodyMedium!.color),
//                                       infoRow("Date:", booking.pickupDate != null ? DateFormat('dd-MM-yyyy').format(DateTime.parse(booking.pickupDate.toString())) : "N/A", theme.textTheme.bodyMedium!.color),
//                                       infoRow("Time:", booking.pickupTime ?? "N/A", theme.textTheme.bodyMedium!.color),
//                                       infoRow("Pick Notes:", booking.pickupDoorNumber?.capitalize ?? "No notes", theme.textTheme.bodyMedium!.color),
//                                       infoRow("Drop Notes:", booking.dropoffDoorNumber?.capitalize ?? "No notes", theme.textTheme.bodyMedium!.color),
//
//                                       const Padding(
//                                         padding: EdgeInsets.symmetric(vertical: 8.0),
//                                         child: Divider(thickness: 0.5),
//                                       ),
//
//                                       // Fare row inside card
//                                       Row(
//                                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                         children: [
//                                           Text("Estimated Fare:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: theme.textTheme.bodyMedium!.color?.withOpacity(0.7))),
//                                           Text("£${booking.fares ?? '0.00'}", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xff7855CB))),
//                                         ],
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ),
//                               const SizedBox(height: 15),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 30),
//                   ],
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
// }
//
// /// ---------------- SWIPE BUTTON ----------------
// class SwipeActionButton extends StatefulWidget {
//   final String text;
//   final VoidCallback onComplete;
//   final bool isLocked;
//
//   const SwipeActionButton({
//     super.key,
//     required this.text,
//     required this.onComplete,
//     this.isLocked = false,
//   });
//
//   @override
//   State<SwipeActionButton> createState() => _SwipeActionButtonState();
// }
//
// class _SwipeActionButtonState extends State<SwipeActionButton> {
//   double dragX = 0;
//
//   @override
//   Widget build(BuildContext context) {
//     final maxWidth = MediaQuery.of(context).size.width - 140;
//
//     return Container(
//       height: 60,
//       decoration: BoxDecoration(
//         color: widget.isLocked ? Colors.grey.shade400 : Colors.grey.shade300,
//         borderRadius: BorderRadius.circular(40),
//       ),
//       child: Stack(
//         children: [
//           Center(
//             child: Text(
//               widget.isLocked ? "Too Far From Pickup" : widget.text,
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//                 color: widget.isLocked ? Colors.black45 : Colors.black87,
//               ),
//             ),
//           ),
//           GestureDetector(
//             onHorizontalDragUpdate: (details) {
//               if (widget.isLocked) return;
//               setState(() {
//                 dragX += details.delta.dx;
//                 if (dragX < 0) dragX = 0;
//                 if (dragX >= maxWidth) {
//                   widget.onComplete();
//                   dragX = 0;
//                 }
//               });
//             },
//             onHorizontalDragEnd: (_) {
//               setState(() => dragX = 0);
//             },
//             child: Transform.translate(
//               offset: Offset(dragX, 0),
//               child: Container(
//                 width: 60,
//                 height: 60,
//                 decoration: BoxDecoration(
//                   color: widget.isLocked
//                       ? Colors.grey
//                       : const Color.fromARGB(255, 91, 19, 128),
//                   shape: BoxShape.circle,
//                 ),
//                 child: const Icon(
//                   Icons.arrow_forward_ios,
//                   color: Colors.white,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
///===


import 'dart:convert';

import 'package:driver_app_alpha/Component/Network/API.dart';
import 'package:driver_app_alpha/View/Deshboard/getNotificationModelByID.dart';
import 'dart:async';
import 'package:driver_app_alpha/Component/textStyle.dart';
import 'package:driver_app_alpha/Routes/app_pages.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/FareMeter/fare_Controller.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/DriverDeshboard/controller/controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:geolocator/geolocator.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:driver_app_alpha/Controller/navigationController.dart';
/// ---------------- STEP ENUM ----------------
enum RideStep {
  arrived,
  start,
  soonToClear,
  clear,
}
/// ---------------- MAIN SCREEN ----------------
class RideInfoScreen extends StatefulWidget {
  const RideInfoScreen({super.key});

  @override
  State<RideInfoScreen> createState() => _RideInfoScreenState();
}

class _RideInfoScreenState extends State<RideInfoScreen> {
  final FareController controller = Get.put(FareController());
  final Deshboard deshboardController = Get.put(Deshboard());

  double? distanceToPickupInMeters;
  bool isWithinRange = false;
  final double allowedDistanceInMeters = 457.2; // 500 Yards = 457.2 Meters
  WebSocketChannel? _channel;
  bool _hideRecover = false; // Default: hide nahi hoga (button dikhega)
  bool _hideCustomerNumber = false; // Default: hide nahi hoga (button dikhega)
  bool _hidePickUp = false;
  bool _hideNoPickUp = false;// Default: hide nahi hoga (button dikhega)
  bool _hidefare = true;// Default: hide nahi hoga (button dikhega)
  bool _hideDropOff = false; // Default: hide nahi hoga (button dikhega)
  bool _hideCall = true;
  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    _checkLocationPermissionAndTrack();
    _loadInitialFeaturesAndInitSocket();
  }

  Future<void> _loadInitialFeaturesAndInitSocket() async {
    _applyFeaturesFromApi();
    await deshboardController.GetDriverFeature();
    _applyFeaturesFromApi();
    _initFeaturesWebSocket();
  }

  void _applyFeaturesFromApi() {
    final f = deshboardController.currentFeatures;
    if (f != null && mounted) {
      setState(() {
        if (f.hideRecover != null) _hideRecover = f.hideRecover == true;
        if (f.enableCustomerCall != null) _hideCall = f.enableCustomerCall == false;
        if (f.hideNoPickup != null) _hideNoPickUp = f.hideNoPickup == true;
        if (f.showFare != null) _hidefare = f.showFare == false;
        if (f.hidePickup != null) _hidePickUp = f.hidePickup == true;
        if (f.hideDropoff != null) _hideDropOff = f.hideDropoff == true;
        if (f.showCustomerNumber != null) _hideCustomerNumber = f.showCustomerNumber == false;
      });
    }
  }

  Timer? _distanceTimer;

  void _initFeaturesWebSocket() {
    // final String wsUrl = "ws://158.220.92.206:5000/websocket/driver-app-features?driver_id=${Api().sp.read('id')}";
    final String wsUrl = "wss://www.nexustechnologys.com/websocket/driver-app-features?driver_id=${Api().sp.read('id')}";

    try {
      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));

      _channel!.stream.listen((message) {
        if (!mounted) return;
        final Map<String, dynamic> response = jsonDecode(message);

        // Event check kar rahe hain jo aapne sample me diya
        if (response['event'] == 'driver_app_features_updated') {
          final data = response['data'];
          if (data is Map) {
            deshboardController.updateFeaturesFromSocket(Map<String, dynamic>.from(data));
          }
          if (data != null && data['hide_recover'] != null) {
            if (mounted) {
              setState(() {
                _hideRecover = data['hide_recover'] == true;
              });
            }
          }
          if (data != null && data['enable_customer_call'] != null) {
            if (mounted) {
              setState(() {
                _hideCall = data['enable_customer_call'] == false;
              });
            }
          }
          if (data != null && data['hide_no_pickup'] != null) {
            if (mounted) {
              setState(() {
                _hideNoPickUp = data['hide_no_pickup'] == true;
              });
            }
          }
          if (data != null && data['show_fare'] != null) {
            if (mounted) {
              setState(() {
                _hidefare = data['show_fare'] == false;
                print(_hidefare);
              });
            }
          }
          if (data != null && data['hide_pickup'] != null) {
            if (mounted) {
              setState(() {
                _hidePickUp = data['hide_pickup'] == true;
              });
            }
          }
          if (data != null && data['hide_dropoff'] != null) {
            if (mounted) {
              setState(() {
                _hideDropOff = data['hide_dropoff'] == true;
              });
            }
          }
          if (data != null && data['show_customer_number'] != null) {
            if (mounted) {
              setState(() {
                _hideCustomerNumber = data['show_customer_number'] == false;
              });
            }
          }
        }
      }, onError: (error) {
        debugPrint("WebSocket Error: $error");
      }, onDone: () {
        debugPrint("WebSocket Connection Closed");
      });
    } catch (e) {
      debugPrint("WebSocket Connection Exception: $e");
    }
  }

  // ================= LOCATION TRACKING =================
  void _checkLocationPermissionAndTrack() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.deniedForever) return;
    }

    if (!mounted) return;

    // Poll instead of opening a position stream: geolocator shares one stream
    // app-wide, so a stream opened here without a foreground service would stop
    // live tracking and the fare meter from working in the background.
    _distanceTimer?.cancel();
    _distanceTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _refreshDistance(),
    );
    _refreshDistance();
  }

  Future<void> _refreshDistance() async {
    final position = await Get.find<TimerController>().currentPosition();
    if (!mounted || position == null) return;
    _calculateDistance(position);
  }

  void _calculateDistance(Position driverPos) {
    if (!mounted) return;
    final booking = controller.getNotificationJobModelById?.booking;
    if (booking == null) return;

    final double? pickupLat = double.tryParse(booking.pickupLatitude ?? '');
    final double? pickupLng = double.tryParse(booking.pickupLongitude ?? '');

    if (pickupLat != null && pickupLng != null) {
      double distance = Geolocator.distanceBetween(
        driverPos.latitude,
        driverPos.longitude,
        pickupLat,
        pickupLng,
      );

      if (mounted) {
        setState(() {
          distanceToPickupInMeters = distance;
          isWithinRange = distance <= allowedDistanceInMeters;
        });
      }
    }
  }

  @override
  void dispose() {
    _channel?.sink.close();
    _distanceTimer?.cancel();
    _distanceTimer = null;
    WakelockPlus.disable();
    super.dispose();
  }

  // ================= MAP NAVIGATION LAUNCH =================
  Future<void> openMap(String? lat, String? lng, {String? address}) async {
    await NavigationController.launchNavigation(
      lat: lat,
      lng: lng,
      address: address,
    );
  }

  // ================= CALL PASSENGER / COMPANY =================
  Future<void> callPassenger(String? number) async {
    await Api().makeCompanyPhoneCall(fallbackNumber: number);
  }

  String getStepText(int statusId) {
    switch (statusId) {
      case 15:
        return "Swipe to Arrive";
      case 6:
        return "Swipe to POB";
      case 9:
        return "Soon to Clear";
      case 10:
        return "Swipe to Clear";
      default:
        return "Processing...";
    }
  }

  int getNextStatusId(int currentStatus) {
    switch (currentStatus) {
      case 15:
        return 6;
      case 6:
        return 9;
      case 9:
        return 10;
      case 10:
        return 11;
      default:
        return currentStatus;
    }
  }

  Widget _buildStatItem(IconData icon, String title, String value, ThemeData theme) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xff7855CB).withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: const Color(0xff7855CB), size: 22),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.55), fontSize: 11, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
              color: theme.textTheme.bodyMedium?.color,
              fontSize: 14,
              fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget infoRow(String title, String value, Color? textColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              title,
              style: TextStyle(color: textColor?.withOpacity(0.6), fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: textColor, fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final heights = MediaQuery.of(context).size.height;
    final widths = MediaQuery.of(context).size.width;
    final String bookingId = Get.arguments?['booking_id'] ?? '';

    return GetBuilder<Deshboard>(
      builder: (dashController) {
        if (dashController.GetDriverFeatureLoader.value &&
            dashController.getDriverFeatureModel == null) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 15),
                  Text(
                    "Checking app configuration...",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
            ),
          );
        }

        final f = dashController.currentFeatures;
        final bool hideRecover = f?.hideRecover ?? _hideRecover;
        final bool hideCall = f?.enableCustomerCall != null ? (f!.enableCustomerCall == false) : _hideCall;
        final bool hideNoPickUp = f?.hideNoPickup ?? _hideNoPickUp;
        final bool hideFare = f?.showFare != null ? (f!.showFare == false) : _hidefare;
        final bool hidePickUp = f?.hidePickup ?? _hidePickUp;
        final bool hideDropOff = f?.hideDropoff ?? _hideDropOff;
        final bool hideCustomerNumber = f?.showCustomerNumber != null ? (f!.showCustomerNumber == false) : _hideCustomerNumber;

        return GetBuilder<FareController>(
          initState: (_) {
            if (bookingId.isNotEmpty &&
                controller.getNotificationJobModelById?.booking?.id?.toString() != bookingId) {
              controller.GetJobBYNotification(bookingId);
            }
          },
          builder: (_controller) {
            final booking = _controller.getNotificationJobModelById?.booking;

            if (booking == null) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final status = booking.bookingStatusId ?? 0;
            final dashboardFeatures = dashController.getDriverFeatureModel?.appFeatures;

            final bool showStaNear500YardsFlag =
            (dashboardFeatures != null && dashboardFeatures.isNotEmpty)
                ? (dashboardFeatures.first.features?.showStaNear500Yards ?? false)
                : false;

            final bool isArriveButtonLocked =
            (status == 15 && showStaNear500YardsFlag && !isWithinRange);

            return SafeArea(
              child: Scaffold(
                backgroundColor: theme.bannerTheme.backgroundColor,
                // ================= FIXED BOTTOM BAR =================
                // ================= FIXED BOTTOM BAR =================
                bottomNavigationBar: Container(
                  padding: const EdgeInsets.only(left: 16, right: 16, bottom: 20, top: 10),
                  decoration: BoxDecoration(
                    color: theme.canvasColor,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -4),
                      )
                    ],
                  ),
                  child: Row(
                    children: [
                      if (status == 6 && !hideNoPickUp) ...[
                        Expanded(
                          child: Container(
                            height: 52,
                            decoration: BoxDecoration(
                              color: Colors.red.shade700,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(30),
                                splashColor: Colors.white24, // Tap karne par white ripple dikhega
                                highlightColor: Colors.white12, // Long press/hold state
                                onTap: () {
                                  controller.nopickup(int.parse(bookingId.toString()));
                                },
                                child: const Center(
                                  child: Text(
                                    "No Pickup",
                                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      if (status == 15 && !hideRecover) ...[
                        Expanded(
                          child: Container(
                            height: 52,
                            decoration: BoxDecoration(
                              color: Colors.orange.shade700,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(30),
                                splashColor: Colors.white24, // Tap karne par white ripple dikhega
                                highlightColor: Colors.white12, // Hold state
                                 onTap: () {
                                  controller.RecoverJOB(int.parse(bookingId.toString()));
                                },
                                child: const Center(
                                  child: Text(
                                     "Recover",
                                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                    ],
                  ),
                ),
                body: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      const Text(
                        "Job Invitation",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 15),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Container(
                          width: widths,
                          decoration: BoxDecoration(
                            color: theme.canvasColor,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                /// DRIVER NAME & MESSAGE
                                Center(
                                  child: Text(
                                    booking.driver?.name ?? '',
                                    style: TextStyle(
                                      color: theme.textTheme.bodyMedium!.color,
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 4),

                                Center(
                                  child: Text(
                                    "Now your passenger is waiting.",
                                    style: TextStyle(
                                      color: theme.textTheme.bodyMedium!.color?.withOpacity(0.7),
                                      fontSize: 18,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
              
                                const SizedBox(height: 25),
                                const Text("Ride Info", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 15),
              
                                // ================= PICKUP =================
                              if(!hidePickUp)  Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Padding(
                                      padding: EdgeInsets.only(top: 4.0),
                                      child: Icon(Icons.location_pin, color: Color(0xff2D1264), size: 26),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text("Pick up location",
                                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                          const SizedBox(height: 2),
                                          Text(booking.pickup ?? '',
                                              style: TextStyle(fontSize: 17, color: theme.textTheme.bodyMedium!.color?.withOpacity(0.8))),
                                        ],
                                      ),
                                    ),

                                    IconButton(
                                      icon: const Icon(Icons.location_on, color: Colors.green, size: 28),
                                      onPressed: () {
                                        openMap(
                                          booking.pickupLatitude,
                                          booking.pickupLongitude,
                                          address: booking.pickup,
                                        );
                                      },
                                    ),
                                  ],
                                ),

                                // ================= VIA POINTS =================
                                if (booking.viapoints != null && booking.viapoints!.isNotEmpty)
                                  for (int i = 0; i < booking.viapoints!.length; i++) ...[
                                    const SizedBox(height: 20),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Padding(
                                          padding: EdgeInsets.only(top: 4.0),
                                          child: Icon(Icons.alt_route, color: Color(0xffE67E22), size: 26),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                "Via Point ${i + 1}",
                                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                booking.viapoints![i].viapoint ?? '',
                                                style: TextStyle(
                                                  fontSize: 17,
                                                  color: theme.textTheme.bodyMedium!.color?.withOpacity(0.8),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.location_on, color: Color(0xffE67E22), size: 28),
                                          onPressed: () {
                                            openMap(
                                              booking.viapoints![i].latitude?.toString(),
                                              booking.viapoints![i].longitude?.toString(),
                                              address: booking.viapoints![i].viapoint,
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ],

                                const SizedBox(height: 20),
              
                                // ================= DROPOFF =================
                                if(!hideDropOff) Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Padding(
                                      padding: EdgeInsets.only(top: 4.0),
                                      child: Icon(Icons.location_pin, color: Colors.redAccent, size: 26),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text("Drop off location",
                                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                          const SizedBox(height: 2),
                                          Text(booking.dropoff ?? '',
                                              style: TextStyle(fontSize: 17, color: theme.textTheme.bodyMedium!.color?.withOpacity(0.8))),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.location_on, color: Colors.red, size: 28),
                                      onPressed: () {
                                        openMap(
                                          booking.dropoffLatitude,
                                          booking.dropoffLongitude,
                                          address: booking.dropoff,
                                        );
                                      },
                                    ),
                                  ],
                                ),
              
                                const SizedBox(height: 25),
              
                                // ================= SWIPE BUTTON ABOVE THE CARD =================
                                if (status != 11) ...[
                                  if (isArriveButtonLocked && distanceToPickupInMeters != null)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 12),
                                      child: Center(
                                        child: Text(
                                          "Pickup point is ${(distanceToPickupInMeters! * 1.09361).toStringAsFixed(0)} yards away.\nGet within 500 yards to Arrive.",
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 15),
                                        ),
                                      ),
                                    ),
              
                                  SwipeActionButton(
                                    text: getStepText(status),
                                    isLocked: isArriveButtonLocked,
                                    onComplete: () async {
                                      final nextStatus = getNextStatusId(status);
                                      await controller.JobStatus(nextStatus, booking.id.toString());
                                      await controller.GetJobBYNotification(booking.id.toString());
                                    },
                                  ),
                                ],
              
                                if (status == 11)
                                  const Center(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(vertical: 10),
                                      child: Text(
                                        "Ride Completed ✅",
                                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green),
                                      ),
                                    ),
                                  ),
              
                                const SizedBox(height: 25),
              
                                // ================= PREMIUM & UPDATED PASSENGER DETAILS CARD =================
                                // ================= PREMIUM & UPDATED PASSENGER DETAILS CARD =================
                                Container(
                                  width: widths,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(22),
                                    gradient: LinearGradient(
                                      colors: [
                                        theme.cardColor.withOpacity(0.85),
                                        theme.cardColor.withOpacity(0.70),
                                      ],
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                    ),
                                    border: Border.all(color: const Color(0xff7855CB).withOpacity(0.2), width: 1.5),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.06),
                                        blurRadius: 16,
                                        offset: const Offset(0, 8),
                                      )
                                    ],
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(18.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // 👑 FIXED FARE BADGE (Height issue resolved with layout safety)
                                        Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16), // Increased vertical padding
                                          decoration: BoxDecoration(
                                            color: const Color(0xff7855CB).withOpacity(0.08),
                                            borderRadius: BorderRadius.circular(16),
                                            border: Border.all(color: const Color(0xff7855CB).withOpacity(0.25), width: 1),
                                          ),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    Text(
                                                      "ESTIMATED FARE",
                                                      style: TextStyle(
                                                          fontSize: 10,
                                                          fontWeight: FontWeight.w800,
                                                          letterSpacing: 1.2,
                                                          color: theme.textTheme.bodyMedium!.color?.withOpacity(0.55)
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),

                                                  ],
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              // Fare text wrapped properly to avoid overflowing heights
                                             if(!hideFare) Text(
                                                "£${booking.fares ?? '0.00'}",
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 32, // Slightly adjusted for perfect safe boundary
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xff7855CB),
                                                  height: 1.0, // Forces the line height to tightly fit the text structure
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
              
                                        const SizedBox(height: 20),
              
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  "Passenger Details",
                                                  style: TextStyle(color: theme.textTheme.bodyLarge!.color, fontSize: 19, fontWeight: FontWeight.bold),
                                                ),
                                                const SizedBox(height: 4),
                                                Container(
                                                  width: 50,
                                                  height: 4,
                                                  decoration: BoxDecoration(
                                                    color: const Color(0xff7855CB),
                                                    borderRadius: BorderRadius.circular(10),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            if(!hideCall) GestureDetector(
                                              onTap: () => callPassenger('01424202020'),
                                              child: Container(
                                                padding: const EdgeInsets.all(12),
                                                decoration: BoxDecoration(
                                                    color: Colors.green.shade600,
                                                    shape: BoxShape.circle,
                                                    boxShadow: [
                                                      BoxShadow(
                                                          color: Colors.green.withOpacity(0.3),
                                                          blurRadius: 8,
                                                          offset: const Offset(0, 3)
                                                      )
                                                    ]
                                                ),
                                                child: const Icon(Icons.call, color: Colors.white, size: 22),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 20),
              
                                        // --- Stats Row ---
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            _buildStatItem(Icons.person_outline, "Pass", booking.passengers?.toString() ?? "0", theme),
                                            _buildStatItem(Icons.work_outline, "Luggage", booking.luggages?.toString() ?? "0", theme),
                                            _buildStatItem(Icons.shopping_bag_outlined, "Hand", booking.handLuggages?.toString() ?? "0", theme),
                                            _buildStatItem(Icons.alt_route_rounded, "Type", booking.journeyType?.journeyType?.toUpperCase() ?? "N/A", theme),
                                          ],
                                        ),
              
                                        const Padding(
                                          padding: EdgeInsets.symmetric(vertical: 14),
                                          child: Divider(thickness: 0.8),
                                        ),
              
                                        // --- Info Rows ---
                                        infoRow("Name:", booking.name?.toUpperCase() ?? "N/A", theme.textTheme.bodyMedium!.color),
                                        infoRow("Date:", booking.pickupDate != null ? DateFormat('dd-MM-yyyy').format(DateTime.parse(booking.pickupDate.toString())) : "N/A", theme.textTheme.bodyMedium!.color),
                                        infoRow("Time:", booking.pickupTime ?? "N/A", theme.textTheme.bodyMedium!.color),
                                        if(!hideCustomerNumber) infoRow("Number:", booking.mobile ?? "N/A", theme.textTheme.bodyMedium!.color),
                                        if (booking.escort?.name != null && booking.escort!.name!.toString().isNotEmpty) ...[
                                          infoRow("Escort:", booking.escort!.name!.toUpperCase(), theme.textTheme.bodyMedium!.color),
                                        ],

                                        if (booking.arrivingFrom != null && booking.arrivingFrom != "N/A" && booking.arrivingFrom!.isNotEmpty) ...[
                                          infoRow("Arrival Time:", booking.arrivingFrom ?? "N/A", theme.textTheme.bodyMedium!.color),
                                        ],
                                        if (booking.flightNumber != null && booking.flightNumber != "N/A" && booking.flightNumber!.isNotEmpty) ...[
                                          infoRow("Flight # :", booking.flightNumber ?? "N/A", theme.textTheme.bodyMedium!.color),
                                        ],

                                        if (booking.childSeat != null && booking.childSeat!.isNotEmpty) ...[
                                          // const SizedBox(height: 8),
                                          // Row(
                                          //   children: [
                                          //     Icon(Icons.child_friendly_outlined, size: 18, color: Colors.grey.shade700),
                                          //     const SizedBox(width: 8),
                                          //     Text(
                                          //       "Child Seats (${booking.childSeat!.length}):",
                                          //       style: TextStyle(
                                          //         fontSize: 14,
                                          //         fontWeight: FontWeight.bold,
                                          //         color: theme.textTheme.bodyMedium!.color,
                                          //       ),
                                          //     ),
                                          //   ],
                                          // ),
                                          // const SizedBox(height: 6),
                                          // _buildChildSeatTable(booking.childSeat!, context),
                                        ],

                                        // infoRow("Pick Notes:", booking.pickupDoorNumber?.capitalize ?? "No notes", theme.textTheme.bodyMedium!.color),
                                        // infoRow("Drop Notes:", booking.dropoffDoorNumber?.capitalize ?? "No notes", theme.textTheme.bodyMedium!.color),

                                        const SizedBox(height: 15),
                                        SizedBox(
                                          width: double.infinity,
                                          child: OutlinedButton.icon(
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: const Color(0xff7855CB),
                                              side: const BorderSide(color: Color(0xff7855CB), width: 1.5),
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                              padding: const EdgeInsets.symmetric(vertical: 12),
                                            ),
                                            onPressed: () => _showOtherInfoBottomSheet(context, booking),
                                            icon: const Icon(Icons.info_outline, size: 20),
                                            label: const Text(
                                              "Other Info",
                                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showOtherInfoBottomSheet(BuildContext context, dynamic booking) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final theme = Theme.of(context);

        return Container(
          height: MediaQuery.of(context).size.height * 0.75,
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: const [
              BoxShadow(color: Colors.black26, blurRadius: 10, spreadRadius: 2),
            ],
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Other Information",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: theme.textTheme.bodyLarge?.color,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    _buildBottomSheetSection(
                      title: "Flight Information",
                      icon: Icons.flight_takeoff,
                      items: [
                        _buildBottomSheetTile("Flight Number", booking.flightNumber ?? "N/A"),
                        _buildBottomSheetTile("Arriving Time", booking.arrivingFrom ?? "N/A"),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildBottomSheetSection(
                      title: "Child Seat Information",
                      icon: Icons.child_friendly,
                      items: [
                        if (booking.childSeat != null && booking.childSeat!.isNotEmpty)
                          _buildChildSeatTable(booking.childSeat!, context)
                        else
                          _buildBottomSheetTile("Child Seats", "None"),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildBottomSheetSection(
                      title: "Notes & Instructions",
                      icon: Icons.note_alt_outlined,
                      items: [
                        _buildBottomSheetTile("Pickup Notes", booking.pickupDoorNumber ?? "No notes"),
                        _buildBottomSheetTile("Dropoff Notes", booking.dropoffDoorNumber ?? "No notes"),
                        if (booking.specialInstructions != null && booking.specialInstructions.toString().isNotEmpty)
                          _buildBottomSheetTile("Special Instructions", booking.specialInstructions.toString()),
                        if (booking.notes != null && (booking.notes as List).isNotEmpty)
                          for (var n in booking.notes!)
                            if (n.note != null && n.note.toString().isNotEmpty)
                              _buildBottomSheetTile("Note", n.note.toString()),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildBottomSheetSection(
                      title: "Escort Information",
                      icon: Icons.shield_outlined,
                      items: [
                        if (booking.escort != null) ...[
                          _buildBottomSheetTile("Name", booking.escort?.name ?? "N/A"),
                          _buildBottomSheetTile(
                            "Mobile",
                            booking.escort?.mobile ?? "N/A",
                            onTap: (booking.escort?.mobile != null && booking.escort!.mobile!.isNotEmpty)
                                ? () => callPassenger(booking.escort!.mobile)
                                : null,
                            trailing: (booking.escort?.mobile != null && booking.escort!.mobile!.isNotEmpty)
                                ? const Icon(Icons.call, size: 16, color: Color(0xff7855CB))
                                : null,
                          ),
                          _buildBottomSheetTile(
                            "Email",
                            (booking.escort?.email != null && booking.escort!.email!.isNotEmpty)
                                ? booking.escort!.email!
                                : "N/A",
                          ),
                          _buildBottomSheetTile(
                            "Address",
                            (booking.escort?.address != null && booking.escort!.address!.isNotEmpty)
                                ? booking.escort!.address!
                                : "N/A",
                          ),
                          if (booking.escort?.active != null)
                            _buildBottomSheetTile(
                              "Status",
                              booking.escort!.active == true ? "Active" : "Inactive",
                            ),
                        ] else ...[
                          _buildBottomSheetTile("Escort", "None"),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),
                    // _buildBottomSheetSection(
                    //   title: "Ride & Vehicle Details",
                    //   icon: Icons.directions_car_outlined,
                    //   items: [
                    //     _buildBottomSheetTile("Reference #", booking.referenceNumber ?? "N/A"),
                    //     _buildBottomSheetTile("Vehicle Type", booking.vehicleType?.name ?? "N/A"),
                    //     _buildBottomSheetTile("Journey Type", booking.journeyType?.journeyType ?? "N/A"),
                    //     _buildBottomSheetTile("Passengers", "${booking.passengers ?? 0}"),
                    //     _buildBottomSheetTile("Luggage", "${booking.luggages ?? 0}"),
                    //     _buildBottomSheetTile("Hand Luggage", "${booking.handLuggages ?? 0}"),
                    //   ],
                    // ),
                    // const SizedBox(height: 16),
                    // _buildBottomSheetSection(
                    //   title: "Fares & Payment",
                    //   icon: Icons.payments_outlined,
                    //   items: [
                    //     _buildBottomSheetTile("Fare Amount", "£${booking.fares ?? '0.00'}"),
                    //     _buildBottomSheetTile("Total Charges", "£${booking.totalCharges ?? '0.00'}"),
                    //   ],
                    // ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomSheetSection({required String title, required IconData icon, required List<Widget> items}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: const Color(0xff7855CB)),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xff7855CB)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...items,
        ],
      ),
    );
  }

  Widget _buildBottomSheetTile(String label, String value, {VoidCallback? onTap, Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: onTap,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: onTap != null ? const Color(0xff7855CB) : Colors.black,
                      ),
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 6),
                    trailing,
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChildSeatTable(List<dynamic> childSeats, BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 4),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade900 : Colors.purple.shade50.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xff7855CB).withValues(alpha: 0.3)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Table(
          columnWidths: const {
            0: FixedColumnWidth(40),
            1: FlexColumnWidth(2),
            2: FlexColumnWidth(1.2),
          },
          border: TableBorder(
            horizontalInside: BorderSide(
              color: isDark ? Colors.grey.shade800 : Colors.purple.shade100,
              width: 1,
            ),
          ),
          children: [
            TableRow(
              decoration: BoxDecoration(
                color: const Color(0xff7855CB).withValues(alpha: 0.15),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  child: Text(
                    "#",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: isDark ? Colors.purple.shade200 : const Color(0xff7855CB),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  child: Text(
                    "Seat / Child Type",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: isDark ? Colors.purple.shade200 : const Color(0xff7855CB),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  child: Text(
                    "Age",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: isDark ? Colors.purple.shade200 : const Color(0xff7855CB),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
            ...childSeats.asMap().entries.map((entry) {
              final index = entry.key + 1;
              final cs = entry.value;
              String seatName = "Child Seat";
              String ageText = "N/A";

              if (cs is ChildSeat) {
                if (cs.child != null && cs.child!.toString().isNotEmpty) seatName = cs.child!;
                if (cs.age != null && cs.age!.toString().isNotEmpty) ageText = cs.age!.toString();
              } else if (cs is Map) {
                if (cs["child"] != null && cs["child"].toString().isNotEmpty) seatName = cs["child"].toString();
                if (cs["age"] != null && cs["age"].toString().isNotEmpty) ageText = cs["age"].toString();
              } else if (cs != null) {
                seatName = cs.toString();
              }

              return TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                    child: Text(
                      "$index",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: theme.textTheme.bodyMedium?.color,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                    child: Text(
                      seatName,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                        color: theme.textTheme.bodyMedium?.color,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                    child: Text(
                      ageText,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                        color: theme.textTheme.bodyMedium?.color,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}
/// ---------------- SWIPE BUTTON ----------------
class SwipeActionButton extends StatefulWidget {
  final String text;
  final VoidCallback onComplete;
  final bool isLocked;

  const SwipeActionButton({
    super.key,
    required this.text,
    required this.onComplete,
    this.isLocked = false,
  });

  @override
  State<SwipeActionButton> createState() => _SwipeActionButtonState();
}

class _SwipeActionButtonState extends State<SwipeActionButton> {
  double dragX = 0;

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.of(context).size.width - 140;

    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: widget.isLocked ? Colors.grey.shade400 : Colors.grey.shade300,
        borderRadius: BorderRadius.circular(40),
      ),
      child: Stack(
        children: [
          Center(
            child: Text(
              widget.isLocked ? "Too Far From Pickup" : widget.text,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: widget.isLocked ? Colors.black45 : Colors.black87,
              ),
            ),
          ),
          GestureDetector(
            onHorizontalDragUpdate: (details) {
              if (widget.isLocked) return;
              setState(() {
                dragX += details.delta.dx;
                if (dragX < 0) dragX = 0;
                if (dragX >= maxWidth) {
                  widget.onComplete();
                  dragX = 0;
                }
              });
            },
            onHorizontalDragEnd: (_) {
              setState(() => dragX = 0);
            },
            child: Transform.translate(
              offset: Offset(dragX, 0),
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: widget.isLocked
                      ? Colors.grey
                      : const Color.fromARGB(255, 91, 19, 128),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
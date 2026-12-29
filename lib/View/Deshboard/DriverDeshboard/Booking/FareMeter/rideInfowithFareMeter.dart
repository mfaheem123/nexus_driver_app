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
// /// ---------------- MAIN SCREEN ----------------
// class RideInfoFareMeter extends StatefulWidget {
//   const RideInfoFareMeter({super.key});
//
//   @override
//   State<RideInfoFareMeter> createState() => _RideInfoFareMeterState();
// }
//
// class _RideInfoFareMeterState extends State<RideInfoFareMeter> {
//   final FareController controller = Get.put(FareController());
//   final Deshboard deshboardController = Get.put(Deshboard());
//
//   // Distance logic ke liye variables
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
//     // Feature API data sync karne ke liye shuru me hi method call kiya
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
//     // Live tracking start
//     Geolocator.getPositionStream(
//       locationSettings: const LocationSettings(
//         accuracy: LocationAccuracy.high,
//         distanceFilter: 10, // Har 10 meters ke baad trigger hoga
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
//   /// ================= GOOGLE MAP =================
//   Future<void> openMap(String? lat, String? lng) async {
//     if (lat == null || lng == null || lat.isEmpty || lng.isEmpty) return;
//
//     final url = Uri.parse("https://www.google.com/maps/search/?api=1&query=$lat,$lng");
//
//     if (await canLaunchUrl(url)) {
//       await launchUrl(url, mode: LaunchMode.externalApplication);
//     }
//   }
//
//   /// ================= CALL =================
//   Future<void> callPassenger(String? number) async {
//     if (number == null || number.isEmpty) return;
//
//     final url = Uri.parse("tel:$number");
//
//     if (await canLaunchUrl(url)) {
//       await launchUrl(url);
//     }
//   }
//
//   /// ================= STEP TEXT =================
//   String getStepText(int statusId) {
//     if (statusId == 15) return "Swipe to Arrive";
//     return "";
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
//     // 🔥 NESTING FIX: Pehle Deshboard ka configuration state check hoga
//     return GetBuilder<Deshboard>(
//       builder: (dashController) {
//         // Shuru me hi agar API response nahi aaya toh screen par loading chalegi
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
//         // Jab feature state fix ho jaye, tab FareController ka data render hoga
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
//             // Shuru se agar value false milti hai toh normal bypass, true milegi to strict 500 yards lock
//             final bool showStaNear500YardsFlag = (dashboardFeatures != null && dashboardFeatures.isNotEmpty)
//                 ? (dashboardFeatures.first.features?.showStaNear500Yards ?? false)
//                 : false;
//
//             // Final Boolean status calculations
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
//
//                     const SizedBox(height: 10),
//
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
//                               /// DRIVER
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
//
//                               Row(
//                                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   const Text("Ride Info",
//                                       style: TextStyle(
//                                           fontSize: 27,
//                                           fontWeight: FontWeight.bold)),
//                                   GestureDetector(
//                                     onTap: () {
//                                       callPassenger('01424202020');
//                                     },
//                                     child: const CircleAvatar(
//                                       radius: 25,
//                                       backgroundColor: Colors.green,
//                                       child: Icon(Icons.call, color: Colors.white),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//
//                               const SizedBox(height: 15),
//
//                               /// CUSTOMER
//                               Row(
//                                 children: [
//                                   const Icon(Icons.person, color: Color(0xff2D1264)),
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
//
//                               const SizedBox(height: 15),
//
//                               /// PICKUP
//                               Row(
//                                 children: [
//                                   const Icon(Icons.location_pin, color: Color(0xff2D1264)),
//                                   const SizedBox(width: 10),
//                                   Expanded(
//                                     child: Text(
//                                       booking.pickup ?? '',
//                                       style: const TextStyle(fontSize: 20),
//                                     ),
//                                   ),
//                                   IconButton(
//                                     icon: const Icon(Icons.location_on_sharp, color: Colors.green),
//                                     onPressed: () {
//                                       openMap(
//                                         booking.pickupLatitude,
//                                         booking.pickupLongitude,
//                                       );
//                                     },
//                                   ),
//                                 ],
//                               ),
//
//                               const SizedBox(height: 20),
//
//                               /// DROPOFF
//                               Row(
//                                 children: [
//                                   const Icon(Icons.location_pin, color: Color(0xff2D1264)),
//                                   const SizedBox(width: 10),
//                                   Expanded(
//                                     child: Text(
//                                       booking.dropoff ?? '',
//                                       style: const TextStyle(fontSize: 20),
//                                     ),
//                                   ),
//                                   IconButton(
//                                     icon: const Icon(Icons.location_on_sharp, color: Colors.red),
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
//                                         // Pickup Door Number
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
//                                         // Dropoff Door Number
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
//                               const SizedBox(height: 30),
//
//                               /// ✅ ONLY ARRIVED BUTTON WITH LOGIC
//                               if (status == 15) ...[
//                                 // Warning text sirf restriction locked hone par dikhega
//                                 if (isArriveButtonLocked && distanceToPickupInMeters != null)
//                                   Padding(
//                                     padding: const EdgeInsets.only(bottom: 10),
//                                     child: Center(
//                                       child: Text(
//                                         "Pickup point is ${(distanceToPickupInMeters! * 1.09361).toStringAsFixed(0)} yards away.\nGet within 500 yards to Arrive.",
//                                         textAlign: TextAlign.center,
//                                         style: const TextStyle(
//                                             color: Colors.red,
//                                             fontWeight: FontWeight.bold,
//                                             fontSize: 16),
//                                       ),
//                                     ),
//                                   ),
//
//                                 SwipeActionButton(
//                                   text: "Swipe to Arrive",
//                                   isLocked: isArriveButtonLocked,
//                                   onComplete: () async {
//                                     await controller.JobStatus(
//                                       6,
//                                       booking.id.toString(),
//                                     );
//
//                                     await controller.GetJobBYNotification(booking.id.toString());
//
//                                     /// 🔥 NAVIGATION
//                                     Get.toNamed(
//                                       Routes.fareMeterScreen,
//                                       arguments: {
//                                         'booking_id': bookingId,
//                                         'id': controller.getNotificationJobModelById!.booking!.vehicleTypeId.toString(),
//                                       },
//                                     );
//                                   },
//                                 ),
//                               ],
//
//                               const SizedBox(height: 30),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ),
//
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
//                 color: widget.isLocked ? Colors.black38 : Colors.black87,
//               ),
//             ),
//           ),
//           GestureDetector(
//             onHorizontalDragUpdate: (details) {
//               if (widget.isLocked) return;
//               setState(() {
//                 dragX += details.delta.dx;
//                 if (dragX < 0) dragX = 0;
//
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
//                 child: const Icon(Icons.arrow_forward_ios, color: Colors.white),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'package:driver_app_alpha/Component/Network/API.dart';
import 'package:driver_app_alpha/Component/preload_navigation.dart';
import 'package:driver_app_alpha/View/Deshboard/getNotificationModelByID.dart';
import 'package:driver_app_alpha/Component/textStyle.dart';
import 'dart:async';
import 'package:driver_app_alpha/Routes/app_pages.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/FareMeter/fare_Controller.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/DriverDeshboard/controller/controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:convert'; // 🔥 jsonDecode ke error ko fix karne ke liye
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:driver_app_alpha/Controller/navigationController.dart';

/// ---------------- MAIN SCREEN ----------------
// class RideInfoFareMeter extends StatefulWidget {
//   const RideInfoFareMeter({super.key});
//
//   @override
//   State<RideInfoFareMeter> createState() => _RideInfoFareMeterState();
// }
//
// class _RideInfoFareMeterState extends State<RideInfoFareMeter> {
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
//   /// ================= GOOGLE MAP =================
//   Future<void> openMap(String? lat, String? lng) async {
//     if (lat == null || lng == null || lat.isEmpty || lng.isEmpty) return;
//     final url = Uri.parse("https://www.google.com/maps/search/?api=1&query=$lat,$lng");
//     if (await canLaunchUrl(url)) {
//       await launchUrl(url, mode: LaunchMode.externalApplication);
//     }
//   }
//
//   /// ================= CALL =================
//   Future<void> callPassenger(String? number) async {
//     if (number == null || number.isEmpty) return;
//     final url = Uri.parse("tel:$number");
//     if (await canLaunchUrl(url)) {
//       await launchUrl(url);
//     }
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
//                   Text("Checking app configuration...", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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
//             final bool showStaNear500YardsFlag = (dashboardFeatures != null && dashboardFeatures.isNotEmpty)
//                 ? (dashboardFeatures.first.features?.showStaNear500Yards ?? false)
//                 : false;
//
//             final bool isArriveButtonLocked = (status == 15 && showStaNear500YardsFlag && !isWithinRange);
//
//             return SafeArea(
//               child: Scaffold(
//                 backgroundColor: theme.bannerTheme.backgroundColor ?? const Color(0xff2D1264),
//
//                 /// 📌 PERMANENT FIXED RECOVERY BUTTON: Ye hamesha screen ke niche chipka rahega
//                 // bottomNavigationBar: Container(
//                 //   color: Colors.transparent,
//                 //   padding: const EdgeInsets.only(left: 18, right: 18, bottom: 20, top: 10),
//                 //   child: Container(
//                 //
//                 //     width: double.infinity,
//                 //     height: 55,
//                 //     child: ElevatedButton.icon(
//                 //       style: ElevatedButton.styleFrom(
//                 //         backgroundColor: Colors.red.shade700,
//                 //         foregroundColor: Colors.white,
//                 //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
//                 //         elevation: 2,
//                 //       ),
//                 //       onPressed: () {
//                 //
//                 //         _controller.RecoverJOB(int.parse(bookingId.toString()));
//                 //       },
//                 //
//                 //       label: const Text(
//                 //         "Recover Booking",
//                 //         style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1),
//                 //       ),
//                 //     ),
//                 //   ),
//                 // ),
//                 bottomNavigationBar: Container(
//                   color: Colors.transparent,
//                   padding: const EdgeInsets.only(left: 18, right: 18, bottom: 20, top: 10),
//                   child: SizedBox(
//                     width: double.infinity,
//                     height: 55,
//                     child: ElevatedButton.icon(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.red.shade700,
//                         foregroundColor: Colors.white,
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
//                         elevation: 3,
//
//                         // 🔥 ERROR FIX: overlayColor me direct translucent color pass karein
//                         // Flutter click hone par is color ko background ke sath blend kar ke perfect flash/ripple effect dega
//                         overlayColor: Colors.white.withOpacity(0.25),
//                         splashFactory: InkRipple.splashFactory,
//                       ),
//                       onPressed: () {
//                         _controller.RecoverJOB(int.parse(bookingId.toString()));
//                       },
//                       icon: const Icon(Icons.refresh, color: Colors.white),
//                       label: const Text(
//                         "Recover Booking",
//                         style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1),
//                       ),
//                     ),
//                   ),
//                 ),
//                 body: SingleChildScrollView(
//                   child: Column(
//                     children: [
//                       const SizedBox(height: 10),
//                       const Text(
//                         "Job Invitation",
//                         style: TextStyle(color: Colors.white, fontSize: 35, fontWeight: FontWeight.bold),
//                       ),
//                       const SizedBox(height: 10),
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 10),
//                         child: Container(
//                           width: widths,
//                           decoration: BoxDecoration(
//                             color: theme.canvasColor,
//                             borderRadius: BorderRadius.circular(20),
//                           ),
//                           child: Padding(
//                             padding: const EdgeInsets.symmetric(horizontal: 18),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 const SizedBox(height: 20),
//                                 Center(
//                                   child: Text(
//                                     booking.driver?.name ?? '',
//                                     style: TextStyle(color: theme.textTheme.bodyMedium!.color, fontSize: 32, fontWeight: FontWeight.bold),
//                                   ),
//                                 ),
//
//                                 Center(
//                                   child: Text(
//                                     status == 15 ? "Now your passenger is waiting." : "Arrived at Pickup Location",
//                                     style: TextStyle(color: status == 15 ? theme.textTheme.bodyMedium!.color : Colors.green, fontSize: 20, fontWeight: FontWeight.bold),
//                                   ),
//                                 ),
//
//                                 SizedBox(height: heights / 20),
//                                 Row(
//                                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                   children: [
//                                     const Text("Ride Info", style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold)),
//                                     GestureDetector(
//                                       onTap: () => callPassenger('01424202020'),
//                                       child: const CircleAvatar(
//                                         radius: 25,
//                                         backgroundColor: Colors.green,
//                                         child: Icon(Icons.call, color: Colors.white),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//
//                                 const SizedBox(height: 15),
//
//                                 Row(
//                                   children: [
//                                     const Icon(Icons.person, color: Color(0xff2D1264)),
//                                     const SizedBox(width: 10),
//                                     Expanded(child: Text(booking.name ?? '', style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold))),
//                                   ],
//                                 ),
//
//                                 const SizedBox(height: 15),
//                                 Row(
//                                   children: [
//                                     const Icon(Icons.location_pin, color: Color(0xff2D1264)),
//                                     const SizedBox(width: 10),
//                                     Expanded(child: Text(booking.pickup ?? '', style: const TextStyle(fontSize: 20))),
//                                     IconButton(
//                                       icon: const Icon(Icons.location_on_sharp, color: Colors.green),
//                                       onPressed: () => openMap(booking.pickupLatitude, booking.pickupLongitude),
//                                     ),
//                                   ],
//                                 ),
//                                 const SizedBox(height: 20),
//                                 Row(
//                                   children: [
//                                     const Icon(Icons.location_pin, color: Color(0xff2D1264)),
//                                     const SizedBox(width: 10),
//                                     Expanded(child: Text(booking.dropoff ?? '', style: const TextStyle(fontSize: 20))),
//                                     IconButton(
//                                       icon: const Icon(Icons.location_on_sharp, color: Colors.red),
//                                       onPressed: () => openMap(booking.dropoffLatitude, booking.dropoffLongitude),
//                                     ),
//                                   ],
//                                 ),
//                                 Row(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     const Icon(Icons.note_alt_rounded, color: Color(0xff2D1264)),
//                                     const SizedBox(width: 10),
//                                     Expanded(
//                                       child: Column(
//                                         crossAxisAlignment: CrossAxisAlignment.start,
//                                         children: [
//                                           const Text("Booking Notes", style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
//                                           const SizedBox(height: 8),
//                                           Text("• Pickup Note: ${booking.pickupDoorNumber ?? 'N/A'}", style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w500, color: Colors.black87)),
//                                           const SizedBox(height: 8),
//                                           Text("• Dropoff Note: ${booking.dropoffDoorNumber ?? 'N/A'}", style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w500, color: Colors.black87)),
//                                         ],
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//
//                                 const SizedBox(height: 20),
//
//                                 /// ⬇️ SWIPE TO ARRIVE BUTTON (Card ke upar, scrollable list ka hissa hai)
//                                 if (status == 15) ...[
//                                   if (isArriveButtonLocked && distanceToPickupInMeters != null)
//                                     Padding(
//                                       padding: const EdgeInsets.only(bottom: 10),
//                                       child: Center(
//                                         child: Text(
//                                           "Pickup point is ${(distanceToPickupInMeters! * 1.09361).toStringAsFixed(0)} yards away.\nGet within 500 yards to Arrive.",
//                                           textAlign: TextAlign.center,
//                                           style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
//                                         ),
//                                       ),
//                                     ),
//                                   SwipeActionButton(
//                                     text: "Swipe to Arrive",
//                                     isLocked: isArriveButtonLocked,
//                                     onComplete: () async {
//                                       await controller.JobStatus(6, booking.id.toString());
//                                       await controller.GetJobBYNotification(booking.id.toString());
//                                       Get.toNamed(
//                                         Routes.fareMeterScreen,
//                                         arguments: {
//                                           'booking_id': bookingId,
//                                           'id': controller.getNotificationJobModelById!.booking!.vehicleTypeId.toString(),
//                                         },
//                                       );
//                                     },
//                                   ),
//                                   const SizedBox(height: 20),
//                                 ],
//
//                                 /// ⬇️ CARD DETAILS (Swipe ke niche)
//                                 _buildJobActiveCard(booking, status, context),
//
//                                 const SizedBox(height: 20),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 30),
//                     ],
//                   ),
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
//
//   /// 📊 Job Details Card (Vertical Layout)
//   // Widget _buildJobActiveCard(dynamic booking, int status, BuildContext context) {
//   //   final bool isArrived = status != 15;
//   //
//   //   final String passengerCount = booking.passengers == null ? "0" : (booking.passengers.toString());
//   //   final String luggageCount = booking.luggages == null ? "0" : (booking.luggages.toString());
//   //   final String handLuggageCount = booking.handLuggages == null ? "0" : (booking.handLuggages.toString());
//   //
//   //   String journeyType = "N/A";
//   //   try { journeyType = booking.journeyType?.journeyType?.toUpperCase() ?? "N/A"; } catch (_) {}
//   //
//   //   String bookingDate = "N/A";
//   //   String bookingTime = "N/A";
//   //   String vehicleType = "N/A";
//   //
//   //   try {
//   //     if (booking.pickupDate != null && booking.pickupDate.toString().isNotEmpty) {
//   //       bookingDate = DateFormat('dd-MM-yyyy').format(DateTime.parse(booking.pickupDate.toString()));
//   //     } else if (booking.bookingDate != null) {
//   //       bookingDate = DateFormat('dd-MM-yyyy').format(DateTime.parse(booking.bookingDate.toString()));
//   //     }
//   //   } catch (_) {
//   //     try { bookingDate = booking.pickupDate ?? booking.bookingDate ?? "N/A"; } catch (_) {}
//   //   }
//   //   try { bookingTime = booking.pickupTime ?? "N/A"; } catch (_) {
//   //     try { bookingTime = booking.pickupTime ?? "N/A"; } catch (_) {}
//   //   }
//   //   try { vehicleType = booking.vehicleType?.name ?? booking.vehicleTypeId?.toString() ?? "N/A"; } catch (_) {}
//   //
//   //   return Container(
//   //     width: double.infinity,
//   //     padding: const EdgeInsets.all(12),
//   //     decoration: BoxDecoration(
//   //       color: isArrived ? const Color(0xffE8F5E9) : const Color(0xffF3E5F5),
//   //       borderRadius: BorderRadius.circular(15),
//   //       border: Border.all(color: isArrived ? Colors.green : const Color(0xff2D1264), width: 1.5),
//   //     ),
//   //     child: Column(
//   //       crossAxisAlignment: CrossAxisAlignment.start,
//   //       children: [
//   //         Row(
//   //           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//   //           children: [
//   //             _buildRowStatItem(Icons.person_outline, "Pas", passengerCount),
//   //             _buildRowStatItem(Icons.work_outline, "Lug", luggageCount),
//   //             _buildRowStatItem(Icons.shopping_bag_outlined, "H Lug", handLuggageCount),
//   //             _buildRowStatItem(Icons.route_outlined, "Type", journeyType),
//   //           ],
//   //         ),
//   //
//   //         const Padding(
//   //           padding: EdgeInsets.symmetric(vertical: 8.0),
//   //           child: Divider(color: Colors.grey, thickness: 0.5),
//   //         ),
//   //
//   //         Column(
//   //           crossAxisAlignment: CrossAxisAlignment.start,
//   //           children: [
//   //             Row(
//   //               children: [
//   //                 Icon(Icons.calendar_month_outlined, size: 18, color: Colors.grey.shade700),
//   //                 const SizedBox(width: 8),
//   //                 Text("Date: $bookingDate", style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
//   //               ],
//   //             ),
//   //             const SizedBox(height: 8),
//   //             Row(
//   //               children: [
//   //                 Icon(Icons.access_time, size: 18, color: Colors.grey.shade700),
//   //                 const SizedBox(width: 8),
//   //                 Text("Time: $bookingTime", style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
//   //               ],
//   //             ),
//   //             const SizedBox(height: 8),
//   //             Row(
//   //               children: [
//   //                 Icon(Icons.local_taxi_outlined, size: 18, color: Colors.grey.shade700),
//   //                 const SizedBox(width: 8),
//   //                 Text("Vehicle: $vehicleType", style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xff2D1264))),
//   //               ],
//   //             ),
//   //           ],
//   //         ),
//   //
//   //         if (isArrived) ...[
//   //           const SizedBox(height: 12),
//   //           SizedBox(
//   //             width: double.infinity,
//   //             child: ElevatedButton.icon(
//   //               style: ElevatedButton.styleFrom(
//   //                 backgroundColor: const Color(0xff2D1264),
//   //                 foregroundColor: Colors.white,
//   //                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//   //                 padding: const EdgeInsets.symmetric(vertical: 10),
//   //               ),
//   //               onPressed: () {
//   //                 Get.toNamed(
//   //                   Routes.fareMeterScreen,
//   //                   arguments: {
//   //                     'booking_id': booking.id.toString(),
//   //                     'id': booking.vehicleTypeId.toString(),
//   //                   },
//   //                 );
//   //               },
//   //               icon: const Icon(Icons.speed, size: 20),
//   //               label: const Text("Open Fare Meter Screen", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
//   //             ),
//   //           ),
//   //         ]
//   //       ],
//   //     ),
//   //   );
//   // }
//
//   Widget _buildJobActiveCard(dynamic booking, int status, BuildContext context) {
//     final bool isArrived = status != 15;
//
//     final String passengerCount = booking.passengers == null ? "0" : (booking.passengers.toString());
//     final String luggageCount = booking.luggages == null ? "0" : (booking.luggages.toString());
//     final String handLuggageCount = booking.handLuggages == null ? "0" : (booking.handLuggages.toString());
//
//     String journeyType = "N/A";
//     try { journeyType = booking.journeyType?.journeyType?.toUpperCase() ?? "N/A"; } catch (_) {}
//
//     String bookingDate = "N/A";
//     String bookingTime = "N/A";
//     String vehicleType = "N/A";
//
//     // Naye parameters jo aapne bole:
//     String flightNumber = "N/A";
//     String arrivingFrom = "N/A";
//
//     try {
//       if (booking.pickupDate != null && booking.pickupDate.toString().isNotEmpty) {
//         bookingDate = DateFormat('dd-MM-yyyy').format(DateTime.parse(booking.pickupDate.toString()));
//       } else if (booking.bookingDate != null) {
//         bookingDate = DateFormat('dd-MM-yyyy').format(DateTime.parse(booking.bookingDate.toString()));
//       }
//     } catch (_) {
//       try { bookingDate = booking.pickupDate ?? booking.bookingDate ?? "N/A"; } catch (_) {}
//     }
//     try { bookingTime = booking.pickupTime ?? "N/A"; } catch (_) {
//       try { bookingTime = booking.pickupTime ?? "N/A"; } catch (_) {}
//     }
//     try { vehicleType = booking.vehicleType?.name ?? booking.vehicleTypeId?.toString() ?? "N/A"; } catch (_) {}
//
//     // Flight details ko safely extract karne ke liye:
//     try { flightNumber = booking.flightNumber?.toString() ?? "N/A"; } catch (_) {}
//     try { arrivingFrom = booking.arrivingFrom?.toString() ?? "N/A"; } catch (_) {}
//
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: isArrived ? const Color(0xffE8F5E9) : const Color(0xffF3E5F5),
//         borderRadius: BorderRadius.circular(15),
//         border: Border.all(color: isArrived ? Colors.green : const Color(0xff2D1264), width: 1.5),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//             children: [
//               _buildRowStatItem(Icons.person_outline, "Pas", passengerCount),
//               _buildRowStatItem(Icons.work_outline, "Lug", luggageCount),
//               _buildRowStatItem(Icons.shopping_bag_outlined, "H Lug", handLuggageCount),
//               _buildRowStatItem(Icons.route_outlined, "Type", journeyType),
//             ],
//           ),
//
//           const Padding(
//             padding: EdgeInsets.symmetric(vertical: 8.0),
//             child: Divider(color: Colors.grey, thickness: 0.5),
//           ),
//
//           Column(
//
//             children: [
//               Row(
//                 children: [
//                   Icon(Icons.calendar_month_outlined, size: 18, color: Colors.grey.shade700),
//                   const SizedBox(width: 8),
//                   Text("Date: $bookingDate", style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
//                 ],
//               ),
//               const SizedBox(height: 8),
//               Row(
//                 children: [
//                   Icon(Icons.access_time, size: 18, color: Colors.grey.shade700),
//                   const SizedBox(width: 8),
//                   Text("Time: $bookingTime", style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
//                 ],
//               ),
//               const SizedBox(height: 8),
//               Row(
//                 children: [
//                   Icon(Icons.local_taxi_outlined, size: 18, color: Colors.grey.shade700),
//                   const SizedBox(width: 8),
//                   Text("Vehicle: $vehicleType", style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xff2D1264))),
//                 ],
//               ),
//
//               // --- Naye UI Elements Flight Details Ke Liye ---
//               if (flightNumber != "N/A") ...[
//                 const SizedBox(height: 8),
//                 Row(
//                   children: [
//                     Icon(Icons.flight_takeoff, size: 18, color: Colors.grey.shade700),
//                     const SizedBox(width: 8),
//                     Text("Flight No: $flightNumber", style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
//                   ],
//                 ),
//               ],
//               if (arrivingFrom != "N/A") ...[
//                 const SizedBox(height: 8),
//                 Row(
//                   children: [
//                     Icon(Icons.location_on_outlined, size: 18, color: Colors.grey.shade700),
//                     const SizedBox(width: 8),
//                     Text("Arriving From: $arrivingFrom", style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
//                   ],
//                 ),
//               ],
//               // ---------------------------------------------
//             ],
//           ),
//
//           if (isArrived) ...[
//             const SizedBox(height: 12),
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton.icon(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xff2D1264),
//                   foregroundColor: Colors.white,
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//                   padding: const EdgeInsets.symmetric(vertical: 10),
//                 ),
//                 onPressed: () {
//                   Get.toNamed(
//                     Routes.fareMeterScreen,
//                     arguments: {
//                       'booking_id': booking.id.toString(),
//                       'id': booking.vehicleTypeId.toString(),
//                     },
//                   );
//                 },
//                 icon: const Icon(Icons.speed, size: 20),
//                 label: const Text("Open Fare Meter Screen", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
//               ),
//             ),
//           ]
//         ],
//       ),
//     );
//   }
//
//   Widget _buildRowStatItem(IconData icon, String label, String value) {
//     return Expanded(
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, size: 22, color: const Color(0xff2D1264)),
//           const SizedBox(height: 4),
//           Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.w500)),
//           const SizedBox(height: 2),
//           Text(
//               value,
//               textAlign: TextAlign.center,
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//               style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)
//           ),
//         ],
//       ),
//     );
//   }
// }
class RideInfoFareMeter extends StatefulWidget {
  const RideInfoFareMeter({super.key});

  @override
  State<RideInfoFareMeter> createState() => _RideInfoFareMeterState();
}

class _RideInfoFareMeterState extends State<RideInfoFareMeter> {
  final FareController controller = Get.put(FareController());
  final Deshboard deshboardController = Get.put(Deshboard());

  double? distanceToPickupInMeters;
  bool isWithinRange = false;
  final double allowedDistanceInMeters = 457.2; // 500 Yards = 457.2 Meters

  // 🔥 WebSocket State Variables
  WebSocketChannel? _channel;
  bool _hideRecover = false; // Default: hide nahi hoga (button dikhega)
  bool _hideCustomerNumber = false; // Default: hide nahi hoga (button dikhega)
  bool _hidePickUp = false; // Default: hide nahi hoga (button dikhega)
  bool _hideDropOff = false; // Default: hide nahi hoga (button dikhega)
  bool _hideCall = true; // Default: hide nahi hoga (button dikhega)
  bool _isOpeningFareMeter = false;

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
        if (f.hidePickup != null) _hidePickUp = f.hidePickup == true;
        if (f.hideDropoff != null) _hideDropOff = f.hideDropoff == true;
        if (f.showCustomerNumber != null) _hideCustomerNumber = f.showCustomerNumber == false;
      });
    }
  }


  // ================= WEB SOCKET REAL-TIME LISTENER =================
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

  /// ================= MAP NAVIGATION LAUNCH =================
  Future<void> openMap(String? lat, String? lng, {String? address}) async {
    await NavigationController.launchNavigation(
      lat: lat,
      lng: lng,
      address: address,
    );
  }

  /// ================= CALL =================
  Future<void> callPassenger(String? number) async {
    await Api().makeCompanyPhoneCall(fallbackNumber: number);
  }

  @override
  void dispose() {
    // 🔥 Screen close hote hi socket stream, position stream aur wakelock close karna zaruri hai memory leaks se bachne ke liye
    _channel?.sink.close();
    _distanceTimer?.cancel();
    _distanceTimer = null;
    WakelockPlus.disable();
    super.dispose();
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
                  Text("Checking app configuration...", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
            ),
          );
        }

        final f = dashController.currentFeatures;
        final bool hideRecover = f?.hideRecover ?? _hideRecover;
        final bool hideCall = f?.enableCustomerCall != null ? (f!.enableCustomerCall == false) : _hideCall;
        final bool hidePickUp = f?.hidePickup ?? _hidePickUp;
        final bool hideDropOff = f?.hideDropoff ?? _hideDropOff;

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

            final bool showStaNear500YardsFlag = (dashboardFeatures != null && dashboardFeatures.isNotEmpty)
                ? (dashboardFeatures.first.features?.showStaNear500Yards ?? false)
                : false;

            final bool isArriveButtonLocked = (status == 15 && showStaNear500YardsFlag && !isWithinRange);

            return SafeArea(
              child: Scaffold(
                backgroundColor: theme.bannerTheme.backgroundColor ?? const Color(0xff2D1264),

                /// 📌 CONDITIONALLY RENDERED BOTTOM BAR
                // Agar socket se _hideRecover ki value TRUE ati hai tu button null ho jaega (Gayab ho jaega)
                bottomNavigationBar: (hideRecover || status != 15)
                    ? null
                    : Container(
                  color: Colors.transparent,
                  padding: const EdgeInsets.only(left: 18, right: 18, bottom: 20, top: 10),
                  child: SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade700,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
                        elevation: 3,
                        overlayColor: Colors.white.withOpacity(0.25),
                        splashFactory: InkRipple.splashFactory,
                      ),
                      onPressed: () {
                        _controller.RecoverJOB(int.parse(bookingId.toString()));
                      },
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      label: const Text(
                        "Recover Booking",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1),
                      ),
                    ),
                  ),
                ),
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      const Text(
                        "Job Invitation",
                        style: TextStyle(color: Colors.white, fontSize: 35, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Container(
                          width: widths,
                          decoration: BoxDecoration(
                            color: theme.canvasColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 20),
                                Center(
                                  child: Text(
                                    booking.driver?.name ?? '',
                                    style: TextStyle(color: theme.textTheme.bodyMedium!.color, fontSize: 32, fontWeight: FontWeight.bold),
                                  ),
                                ),

                                // Center(
                                //   child: Text(
                                //     status == 15 ? "Now your passenger is waiting." : "Arrived at Pickup Location",
                                //     style: TextStyle(color: status == 15 ? theme.textTheme.bodyMedium!.color : Colors.green, fontSize: 20, fontWeight: FontWeight.bold),
                                //   ),
                                // ),

                                SizedBox(height: heights / 20),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text("Ride Info", style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold)),

                                    // 🔥 FIX: Agar _hideCall false hoga, sirf tabhi ye poora widget tree layout me shamil hoga
                                    if (!hideCall)
                                      GestureDetector(
                                        onTap: () => callPassenger('01424202020'),
                                        child: const CircleAvatar(
                                          radius: 25,
                                          backgroundColor: Colors.green,
                                          child: Icon(Icons.call, color: Colors.white),
                                        ),
                                      ),
                                  ],
                                ),
                                // Row(
                                //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                //   children: [
                                //     const Text("Ride Info", style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold)),
                                //
                                //     GestureDetector(
                                //       onTap: () => callPassenger('01424202020'),
                                //       child: _hideCall
                                //           ? null
                                //           : const CircleAvatar(
                                //         radius: 25,
                                //         backgroundColor: Colors.green,
                                //         child: Icon(Icons.call, color: Colors.white),
                                //       ),
                                //     ),
                                //   ],
                                // ),

                                const SizedBox(height: 15),

                                Row(
                                  children: [
                                    const Icon(Icons.person, color: Color(0xff2D1264)),
                                    const SizedBox(width: 10),
                                    Expanded(child: Text(booking.name ?? '', style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold))),
                                  ],
                                ),

                                const SizedBox(height: 15),

                                if (!hidePickUp)
                                  Row(
                                    children: [
                                      const Icon(Icons.location_pin, color: Color(0xff2D1264)),
                                      const SizedBox(width: 10),
                                      Expanded(child: Text(booking.pickup ?? '', style: const TextStyle(fontSize: 20))),
                                      IconButton(
                                        icon: const Icon(Icons.location_on_sharp, color: Colors.green),
                                        onPressed: () => openMap(booking.pickupLatitude, booking.pickupLongitude, address: booking.pickup),
                                      ),
                                    ],
                                  ),

                                // ================= VIA POINTS =================
                                if (booking.viapoints != null && booking.viapoints!.isNotEmpty)
                                  for (int i = 0; i < booking.viapoints!.length; i++) ...[
                                    const SizedBox(height: 20),
                                    Row(
                                      children: [
                                        const Padding(
                                          padding: EdgeInsets.only(top: 4.0),
                                          child: Icon(Icons.alt_route, color: Color(0xffE67E22), size: 26),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                "Via Point ${i + 1}",
                                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                booking.viapoints![i].viapoint ?? '',
                                                style: const TextStyle(fontSize: 17),
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.location_on_sharp, color: Color(0xffE67E22)),
                                          onPressed: () => openMap(
                                            booking.viapoints![i].latitude?.toString(),
                                            booking.viapoints![i].longitude?.toString(),
                                            address: booking.viapoints![i].viapoint,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],

                                const SizedBox(height: 20),
                                if(!hideDropOff)
                                Row(
                                  children: [
                                    const Icon(Icons.location_pin, color: Color(0xff2D1264)),
                                    const SizedBox(width: 10),
                                    Expanded(child: Text(booking.dropoff ?? '', style: const TextStyle(fontSize: 20))),
                                    IconButton(
                                      icon: const Icon(Icons.location_on_sharp, color: Colors.red),
                                      onPressed: () => openMap(booking.dropoffLatitude, booking.dropoffLongitude, address: booking.dropoff),
                                    ),
                                  ],
                                ),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // const Icon(Icons.note_alt_rounded, color: Color(0xff2D1264)),
                                    // const SizedBox(width: 10),
                                    // Expanded(
                                    //   child: Column(
                                    //     crossAxisAlignment: CrossAxisAlignment.start,
                                    //     children: [
                                    //       // const Text("Booking Notes", style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
                                    //       // const SizedBox(height: 8),
                                    //       // Text("• Pickup Note: ${booking.pickupDoorNumber ?? 'N/A'}", style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w500, color: Colors.black87)),
                                    //       // const SizedBox(height: 8),
                                    //       // Text("• Dropoff Note: ${booking.dropoffDoorNumber ?? 'N/A'}", style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w500, color: Colors.black87)),
                                    //     ],
                                    //   ),
                                    // ),
                                  ],
                                ),

                                const SizedBox(height: 20),

                                if (status == 15) ...[
                                  if (isArriveButtonLocked && distanceToPickupInMeters != null)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 10),
                                      child: Center(
                                        child: Text(
                                          "Pickup point is ${(distanceToPickupInMeters! * 1.09361).toStringAsFixed(0)} yards away.\nGet within 500 yards to Arrive.",
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
                                        ),
                                      ),
                                    ),
                                  SwipeActionButton(
                                    text: "Swipe to Arrive",
                                    isLocked: isArriveButtonLocked,
                                    onComplete: () async {
                                      _distanceTimer?.cancel();
                                      _distanceTimer = null;
                                      await controller.JobStatus(6, booking.id.toString());
                                      await controller.GetJobBYNotification(booking.id.toString());
                                      final String vehicleTypeId = controller.getNotificationJobModelById?.booking?.vehicleTypeId?.toString() ?? booking.vehicleTypeId?.toString() ?? '';
                                      await controller.GetfareMeterConfig(vehicleTypeId);
                                      Get.toNamed(
                                        Routes.fareMeterScreen,
                                        arguments: {
                                          'booking_id': bookingId,
                                          'id': vehicleTypeId,
                                        },
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 20),
                                ],

                                _buildJobActiveCard(booking, status, context),

                                const SizedBox(height: 20),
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

  Widget _buildJobActiveCard(dynamic booking, int status, BuildContext context) {
    final bool isArrived = status != 15;

    final String passengerCount = booking.passengers == null ? "0" : (booking.passengers.toString());
    final String luggageCount = booking.luggages == null ? "0" : (booking.luggages.toString());
    final String handLuggageCount = booking.handLuggages == null ? "0" : (booking.handLuggages.toString());

    String journeyType = "N/A";
    try { journeyType = booking.journeyType?.journeyType?.toUpperCase() ?? "N/A"; } catch (_) {}

    String bookingDate = "N/A";
    String customerNumber = "N/A";
    String bookingTime = "N/A";
    String vehicleType = "N/A";
    String flightNumber = "N/A";
    String arrivingFrom = "N/A";

    try {
      if (booking.pickupDate != null && booking.pickupDate.toString().isNotEmpty) {
        bookingDate = DateFormat('dd-MM-yyyy').format(DateTime.parse(booking.pickupDate.toString()));
      } else if (booking.bookingDate != null) {
        bookingDate = DateFormat('dd-MM-yyyy').format(DateTime.parse(booking.bookingDate.toString()));
      }
    } catch (_) {
      try { bookingDate = booking.pickupDate ?? booking.bookingDate ?? "N/A"; } catch (_) {}
    }
    try { bookingTime = booking.pickupTime ?? "N/A"; } catch (_) {
      try { bookingTime = booking.pickupTime ?? "N/A"; } catch (_) {}
    }
    try { customerNumber = booking. mobile?? "N/A"; } catch (_) {
      try { customerNumber = booking.mobile ?? "N/A"; } catch (_) {}
    }
    try { vehicleType = booking.vehicleType?.name ?? booking.vehicleTypeId?.toString() ?? "N/A"; } catch (_) {}
    try { flightNumber = booking.flightNumber?.toString() ?? "N/A"; } catch (_) {}
    try { arrivingFrom = booking.arrivingFrom?.toString() ?? "N/A"; } catch (_) {}

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isArrived ? const Color(0xffE8F5E9) : const Color(0xffF3E5F5),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: isArrived ? Colors.green : const Color(0xff2D1264), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [

              _buildRowStatItem(Icons.person_outline, "Pas", passengerCount),
              _buildRowStatItem(Icons.work_outline, "Lug", luggageCount),
              _buildRowStatItem(Icons.shopping_bag_outlined, "H Lug", handLuggageCount),
              _buildRowStatItem(Icons.route_outlined, "Type", journeyType),

            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Divider(color: Colors.grey, thickness: 0.5),
          ),

          Column(
            children: [
              Row(
                children: [
                  Icon(Icons.calendar_month_outlined, size: 18, color: Colors.grey.shade700),
                  const SizedBox(width: 8),
                  Text("Date: $bookingDate", style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.phone, size: 18, color: Colors.grey.shade700),
                  const SizedBox(width: 8),
                  Text(
                      (deshboardController.currentFeatures?.showCustomerNumber != null
                              ? deshboardController.currentFeatures!.showCustomerNumber == false
                              : _hideCustomerNumber)
                          ? "Number: Hidden"
                          : "Number: $customerNumber",
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)
                  ),
                ],
              ),
              if (booking.escort?.name != null && booking.escort!.name!.toString().isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.shield_outlined, size: 18, color: Colors.grey.shade700),
                    const SizedBox(width: 8),
                    Text(
                      "Escort: ${booking.escort!.name}",
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.access_time, size: 18, color: Colors.grey.shade700),
                  const SizedBox(width: 8),
                  Text("Time: $bookingTime", style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.local_taxi_outlined, size: 18, color: Colors.grey.shade700),
                  const SizedBox(width: 8),
                  Text("Vehicle: $vehicleType", style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xff2D1264))),
                ],
              ),

              if (flightNumber != "N/A") ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.flight_takeoff, size: 18, color: Colors.grey.shade700),
                    const SizedBox(width: 8),
                    Text("Flight No: $flightNumber", style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                  ],
                ),
              ],
              if (arrivingFrom != "N/A") ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 18, color: Colors.grey.shade700),
                    const SizedBox(width: 8),
                    Text("Arriving Time: $arrivingFrom", style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                  ],
                ),
              ],
              // if (booking.childSeat != null && booking.childSeat!.isNotEmpty) ...[
              //   const SizedBox(height: 10),
              //   Row(
              //     children: [
              //       Icon(Icons.child_friendly_outlined, size: 18, color: Colors.grey.shade700),
              //       const SizedBox(width: 8),
              //       Text(
              //         "Child Seats (${booking.childSeat!.length}):",
              //         style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              //       ),
              //     ],
              //   ),
              //   _buildChildSeatTable(booking.childSeat!, context),
              // ],
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xff2D1264),
                    side: const BorderSide(color: Color(0xff2D1264), width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  onPressed: () => _showOtherInfoBottomSheet(context, booking),
                  icon: const Icon(Icons.info_outline, size: 20),
                  label: const Text("Other Info", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),

          if (isArrived) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff2D1264),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                onPressed: _isOpeningFareMeter
                    ? null
                    : () async {
                        setState(() => _isOpeningFareMeter = true);
                        try {
                          _distanceTimer?.cancel();
                          _distanceTimer = null;
                          final String bId = booking.id.toString();
                          final String vId = booking.vehicleTypeId.toString();
                          await preloadBookingForRide(
                            bId,
                            loadMeterConfig: true,
                            vehicleTypeId: vId,
                          );
                          Get.toNamed(
                            Routes.fareMeterScreen,
                            arguments: {
                              'booking_id': bId,
                              'id': vId,
                            },
                          );
                        } finally {
                          if (mounted) {
                            setState(() => _isOpeningFareMeter = false);
                          }
                        }
                      },
                icon: _isOpeningFareMeter
                    ? const ButtonLoadingSpinner(size: 18)
                    : const Icon(Icons.speed, size: 20),
                label: Text(
                  _isOpeningFareMeter ? "Loading..." : "Open Fare Meter Screen",
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildRowStatItem(IconData icon, String label, String value) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 22, color: const Color(0xff2D1264)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.w500)),
          const SizedBox(height: 2),
          Text(
              value,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)
          ),
        ],
      ),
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
                                ? const Icon(Icons.call, size: 16, color: Color(0xff2D1264))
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
              Icon(icon, size: 20, color: const Color(0xff2D1264)),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xff2D1264)),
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
                        color: onTap != null ? const Color(0xff2D1264) : Colors.black,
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
                      color: isDark ? Colors.purple.shade200 : const Color(0xff2D1264),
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
                      color: isDark ? Colors.purple.shade200 : const Color(0xff2D1264),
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
                      color: isDark ? Colors.purple.shade200 : const Color(0xff2D1264),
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

  const SwipeActionButton({super.key, required this.text, required this.onComplete, this.isLocked = false});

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
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: widget.isLocked ? Colors.black38 : Colors.black87),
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
            onHorizontalDragEnd: (_) => setState(() => dragX = 0),
            child: Transform.translate(
              offset: Offset(dragX, 0),
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: widget.isLocked ? Colors.grey : const Color.fromARGB(255, 91, 19, 128),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_forward_ios, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
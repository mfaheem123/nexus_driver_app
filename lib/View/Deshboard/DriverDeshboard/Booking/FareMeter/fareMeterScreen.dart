import 'dart:async';
import 'dart:convert';

import 'package:driver_app_alpha/Component/Network/API.dart';
import 'package:driver_app_alpha/Component/textStyle.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/FareMeter/ShowAmount/showamount.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:intl/intl.dart';
import 'fare_Controller.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/DriverDeshboard/controller/controller.dart';
import 'package:driver_app_alpha/View/Deshboard/getNotificationModelByID.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:url_launcher/url_launcher.dart';
class FareMeterScreen extends StatefulWidget {
  const FareMeterScreen({super.key});

  @override
  State<FareMeterScreen> createState() => _FareMeterScreenState();
}

class _FareMeterScreenState extends State<FareMeterScreen> {
  final FareController controller = Get.put(FareController());
  final Deshboard deshboardController = Get.isRegistered<Deshboard>()
      ? Get.find<Deshboard>()
      : Get.put(Deshboard());
  WebSocketChannel? _channel;
  bool _hideNoPickUp = false;
  bool _stateRestored = false; // Guard: only restore once per screen open

  Future<void> _callNumber(String? number) async {
    if (number == null || number.isEmpty) return;
    final Uri launchUri = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  @override
  void initState() {
    super.initState();
    _loadInitialFeaturesAndInitSocket();
    if (controller.fareMeterConfigModel == null) {
      controller.GetfareMeterConfig(Id);
    }
    // Screen ko sone se rokna
    WakelockPlus.enable();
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
        if (f.hideNoPickup != null) _hideNoPickUp = f.hideNoPickup == true;
      });
    }
  }

  void _initFeaturesWebSocket() {
    final String wsUrl = "wss://www.nexustechnologys.com/websocket/driver-app-features?driver_id=${Api().sp.read('id')}";

    try {
      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));

      _channel!.stream.listen((message) {
        if (!mounted) return;
        final Map<String, dynamic> response = jsonDecode(message);

        if (response['event'] == 'driver_app_features_updated') {
          final data = response['data'];
          if (data is Map) {
            deshboardController.updateFeaturesFromSocket(Map<String, dynamic>.from(data));
          }
          if (data != null && data['hide_no_pickup'] != null && mounted) {
            setState(() {
              _hideNoPickUp = data['hide_no_pickup'] == true;
            });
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


  final String bookingId = Get.arguments?['booking_id'] ?? '';
  final String Id = Get.arguments?['id'] ?? '';
  String getStepText(int statusId) {
    switch (statusId) {
      // case 15:
      //   return "Swipe to Arrive";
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
      // case 15:
      //   return 6;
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

  @override
  void dispose() {
    _channel?.sink.close();
    // Screen ko wapis normal karna
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    double heights = MediaQuery.of(context).size.height;
    double widths = MediaQuery.of(context).size.width;






    return SafeArea(
      child: GetBuilder<FareController>(
          initState: (v) {
            if (bookingId.isNotEmpty &&
                controller.getNotificationJobModelById?.booking?.id?.toString() != bookingId) {
              controller.GetJobBYNotification(bookingId);
            }
          },

        builder: (_controller) {
          // ── Restore saved state once after the booking has loaded ──────────
          final booking = _controller.getNotificationJobModelById?.booking;
          if (!_stateRestored && booking != null && bookingId.isNotEmpty) {
            _stateRestored = true;
            // Status 9 (POB) or 3 means ride is already running (between POB and Clear).
            // Restore saved state if present, or start fresh if meter isn't running yet.
            if ((booking.bookingStatusId == 9 || booking.bookingStatusId == 3) &&
                _controller.positionStream == null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (_controller.hasSavedState(bookingId)) {
                  _controller.restoreMeterState(bookingId);
                  _controller.startMeter(resume: true, bookingId: bookingId);
                } else {
                  _controller.startMeter(resume: false, bookingId: bookingId);
                }
              });
            }
          }

          // Status check karein (11 ka matlab hai Ride Clear ho chuki hai)
          final bool isRideCleared = (booking?.bookingStatusId == 11);

          final config = _controller.fareMeterConfigModel?.data;

          if (booking == null||config==null) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final status = booking.bookingStatusId ?? 0;


          return PopScope(
            // canPop: false ka matlab hai back button kaam nahi karega
            // Jab isRideCleared true hoga, tabhi back allow hoga
            canPop: isRideCleared,
            onPopInvokedWithResult: (didPop, result) {
              if (didPop) return;

              // Agar user back karne ki koshish kare aur ride clear na ho
              Get.snackbar(
                "Alert",
                "Please complete the ride before going back.",
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
            },
              child: Scaffold(backgroundColor: theme.bannerTheme.backgroundColor,
              body: SingleChildScrollView(
                // ✅ Prevent overflow
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Container(
                        // color: Color.fromARGB(255, 91, 19, 128),
                        // padding: const EdgeInsets.only(
                        //   top: 15,
                        //   left: 20,
                        //   right: 20,
                        //   bottom: 15,
                        // ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // GestureDetector(
                            //   onTap: () {
                            //     Get.back();
                            //   },
                            //   child: const Icon(
                            //     Icons.arrow_back,
                            //     color: Colors.white,
                            //     size: 30,
                            //   ),
                            // ),
                            Text(
                              'FareMeter',
                              style: gilroySemiBold(
                                color: Colors.white,
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 30), // Empty space
                          ],
                        ),
                      ),
                    ),


                    SizedBox(height: heights * 0.02),

                    /// Main Fare / Distance Card

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: Container(
                        width: widths,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: theme.bannerTheme.backgroundColor,
                        ),

                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 10.0),
                          child: GetBuilder<FareController>(
                            builder: (_controller) {

                              return Column(
                                children: [
                                  // ✅ Live Fare & Distance
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [

                                      Text(
                                        "£${_controller.totalFare.toStringAsFixed(2)}",
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 45,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      Text(
                                        "${_controller.distance.toStringAsFixed(2)}",
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 45,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "Fare",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        "Distance",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),

                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        width: widths / 10,
                                        child: const Divider(
                                          thickness: 4,
                                          color: Color(0xff7855CB),
                                        ),
                                      ),
                                      Container(
                                        width: widths / 4.5,
                                        child: const Divider(
                                          thickness: 4,
                                          color: Color(0xff7855CB),
                                        ),
                                      ),
                                    ],
                                  ),

                                  SizedBox(height: heights * 0.02),

                                  // ✅ Wait & Charge Row
                                  Row(
                                    children: [
                                      // Column(
                                      //   children: [
                                      //     Text(
                                      //       // "£${_controller.waitingCharges.toStringAsFixed(2)}"",
                                      //       "${_controller.waitButtonClickCount}",
                                      //       style: const TextStyle(
                                      //         color: Colors.white,
                                      //         fontSize: 22,
                                      //         fontWeight: FontWeight.bold,
                                      //       ),
                                      //     ),
                                      //     const Text(
                                      //       "Wait",
                                      //       style: TextStyle(
                                      //         color: Colors.white,
                                      //         fontSize: 22,
                                      //         fontWeight: FontWeight.bold,
                                      //       ),
                                      //     ),
                                      //   ],
                                      // ),
                                      GetBuilder<FareController>(
                                          builder: (_controller) {
                                            return Column(
                                              children: [
                                                // Wait Count Display
                                                Text(
                                                  "${_controller.chargeIntervalCount}",
                                                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                                                ),
                                                const Text(
                                                  "Wait",
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 22,
                                                    fontWeight: FontWeight.bold,
                                                  ),

                                                // Wait Charges Display
                                                // Text(
                                                //   "£${_controller.currentWaitingCharges.toStringAsFixed(2)}",
                                                //   style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                                                // ),
                                                // const Text("Charges", style: TextStyle(color: Colors.white)),
                                                )],
                                            );
                                          }
                                      ),
                                      SizedBox(width: widths / 35),
                                      Container(
                                        height: heights / 20,
                                        width: 5,
                                        decoration: const BoxDecoration(
                                          color: Color(0xff7855CB),
                                        ),
                                      ),
                                      SizedBox(width: widths / 35),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "£${_controller.currentWaitingCharges.toStringAsFixed(2)}",
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 22,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const Text(
                                            "Charge",
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 22,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),



                    SizedBox(height: heights * 0.02),




                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 13.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // ✅ GestureDetector add kiya gaya hai
                          GestureDetector(
                            onTap: () {
                              // Controller ka function call
                              controller.handleWaitToggle();
                            },
                            child: Container(
                              height: heights / 13,
                              width: widths / 1.3,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(40),
                                // ✅ Color change logic: Jab wait active ho to color orange ho jaye
                                color: controller.isWaiting
                                    ? Colors.green
                                    : theme.focusColor,
                              ),
                              child: Center(
                                child: Text(
                                  // ✅ Text change logic
                                  controller.isWaiting ? "Stop Waiting" : "Wait",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: heights / 20),

                    /// Swipe Card
                    if (status != 11)

                      // SwipeActionButton(
                      //   text: getStepText(status),
                      //   onComplete: () async {
                      //     final nextStatus = getNextStatusId(status);
                      //     await controller.JobStatusFareMeter(
                      //       nextStatus,
                      //       booking.id.toString(),
                      //     );
                      //     await controller.GetJobBYNotification(
                      //         booking.id.toString());
                      //   },
                      // ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40.0),
                        child: SwipeActionButton(
                          text: getStepText(status),
                          onComplete: () async {
                            final nextStatus = getNextStatusId(status);

                            // Agar status 'Swipe to Clear' (10) hai aur next status 'Clear' (11) hai
                            if (status == 10 && nextStatus == 11) {
                              await controller.finalizeFare(nextStatus, booking.id.toString());
                            } else {
                              await controller.JobStatusFareMeter(nextStatus, booking.id.toString());
                            }

                            await controller.GetJobBYNotification(booking.id.toString());
                            final updatedStatus = controller.getNotificationJobModelById?.booking?.bookingStatusId;
                            if ((nextStatus == 9 || nextStatus == 3) &&
                                (updatedStatus == 9 || updatedStatus == 3) &&
                                controller.positionStream == null) {
                              await controller.startMeter(bookingId: booking.id.toString());
                            }
                          },
                        ),
                      ),

                    if (status == 11)
                      const Center(
                        child: Text(
                          "Ride Completed ✅",
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.green),
                        ),
                      ),

                    const SizedBox(height: 30),

                    if (status == 6 && !_hideNoPickUp)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 13.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              height: heights / 13,
                              width: widths / 1.3,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(40),
                                color: Colors.white,
                                border: Border.all(color: Colors.red.shade100, width: 1.5), // Visual border indicator
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.08),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  )
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(40),
                                child: Dismissible(
                                  key: Key('no_pickup_${bookingId}'),
                                  direction: DismissDirection.endToStart,
                                  confirmDismiss: (direction) async {
                                    _controller.nopickup(int.parse(bookingId.toString()));
                                    return false;
                                  },
                                  background: Container(
                                    color: Colors.red.shade600, // Thoda vibrant color slide confirm dikhane ke liye
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.only(right: 20),
                                    child: const Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Text(
                                          "Confirm No Pickup",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Icon(Icons.check_circle_outline, color: Colors.white, size: 22),
                                      ],
                                    ),
                                  ),
                                  child: Container(
                                    color: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 12,vertical: 10),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,

                                      children: [
                                        // 1. Left direction hint (Arrows pointing Left)
                                        Row(

                                          children: [
                                            Icon(
                                              Icons.keyboard_double_arrow_left_rounded,
                                              color: Colors.red.shade400,
                                              size: 26,
                                            ),
                                            const SizedBox(width: 2),
                                            Text(
                                              "Slide",
                                              style: TextStyle(
                                                color: Colors.red.shade300,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),

                                        // 2. Main Title Text
                                        Text(
                                          "NO PICKUP",
                                          style: TextStyle(
                                            color: theme.focusColor,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 1.1,
                                          ),
                                        ),

                                        // 3. Right edge Swipe Handle Button (Isse user ko visual anchor milta hai)
                                        Container(
                                          width: 38,
                                          height: 38,
                                          decoration: BoxDecoration(
                                            color: Colors.red.shade50,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            Icons.arrow_back_rounded,
                                            color: Colors.red.shade700,
                                            size: 20,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
// Agar status 6 nahi hoga to space bhi khatam karne ke liye SizedBox ko bhi condition me daal sakte hain
                    if (status == 6) SizedBox(height: heights / 20),
                    SizedBox(height: heights / 20),

                    /// Passenger Card
                    // Padding(
                    //   padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    //   child: Container(
                    //     width: widths,
                    //     decoration: BoxDecoration(
                    //       borderRadius: BorderRadius.circular(10),
                    //       color: theme.cardColor,
                    //       // Color(0xff1E1E1E).withOpacity(0.1)
                    //     ),
                    //     child: Padding(
                    //       padding: const EdgeInsets.symmetric(
                    //         horizontal: 8.0,
                    //         vertical: 10,
                    //       ),
                    //       child: Column(
                    //         children: [
                    //           Row(
                    //             children: [
                    //               Column(
                    //                 crossAxisAlignment: CrossAxisAlignment.start,
                    //                 children: [
                    //                   Text(
                    //                     "Passenger",
                    //                     style: TextStyle(
                    //                       color: theme.textTheme.bodyMedium!.color,
                    //                       fontSize: 22,
                    //                       fontWeight: FontWeight.bold,
                    //                     ),
                    //                   ),
                    //                   Container(
                    //                     width: widths / 4,
                    //                     child: const Divider(
                    //                       thickness: 3,
                    //                       color: Color(0xff7855CB),
                    //                       // Color(0xFF5B1380),
                    //                     ),
                    //                   ),
                    //                 ],
                    //               ),
                    //               const Spacer(),
                    //               Container(
                    //                 padding: const EdgeInsets.all(6),
                    //                 decoration: BoxDecoration(
                    //                   color: Color(0xff4DD942),
                    //                   borderRadius: BorderRadius.circular(20),
                    //                 ),
                    //                 child: const Icon(
                    //                   Icons.phone,
                    //                   color: Colors.white,
                    //                   size: 28,
                    //                 ),
                    //               ),
                    //             ],
                    //           ),
                    //           SizedBox(height: heights * 0.015),
                    //           infoRow(
                    //             "Name  :",
                    //             _controller.getNotificationJobModelById!.booking!.name.toString(),
                    //             theme.textTheme.bodyMedium!.color,
                    //           ),
                    //           infoRow(
                    //             "Date    :",
                    //             _controller.getNotificationJobModelById?.booking?.pickupDate != null
                    //                 ? DateFormat('dd-MM-yyyy').format(DateTime.parse(
                    //                 _controller.getNotificationJobModelById!.booking!.pickupDate.toString()))
                    //                 : "N/A",
                    //             theme.textTheme.bodyMedium!.color,
                    //           ),
                    //           infoRow(
                    //             "Time   :",
                    //             _controller.getNotificationJobModelById!.booking!.pickupTime.toString(),
                    //             theme.textTheme.bodyMedium!.color,
                    //           ),
                    //           // SizedBox(height: heights * 0.015),
                    //           infoRow(
                    //             "Notes :",
                    //             _controller.getNotificationJobModelById!.booking!.pickupDoorNumber.toString(),
                    //             theme.textTheme.bodyMedium!.color,
                    //           ),
                    //         ],
                    //       ),
                    //     ),
                    //   ),
                    // ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
                      child: Container(
                        width: widths,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15), // Thoda zyada curved for modern look
                          color: theme.cardColor,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            )
                          ],
                        ),

                        child: Padding(
                          padding: const EdgeInsets.all(15.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // --- Header Section ---
                              Row(
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Passenger Details",
                                        style: TextStyle(
                                          color: theme.textTheme.bodyLarge!.color,
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Container(
                                        width: 170,
                                        height: 4,
                                        margin: const EdgeInsets.only(top: 4),
                                        decoration: BoxDecoration(
                                          color: const Color(0xff7855CB),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                    ],
                                  ),

                                  // const Spacer(),
                                  // // Phone Icon Button
                                  // Container(
                                  //   padding: const EdgeInsets.all(8),
                                  //   decoration: BoxDecoration(
                                  //     color: const Color(0xff4DD942).withOpacity(0.2),
                                  //     shape: BoxShape.circle,
                                  //   ),
                                  //   child: const Icon(Icons.phone, color: Color(0xff4DD942), size: 24),
                                  // ),
                                ],
                              ),

                              const SizedBox(height: 20),

                              // --- Stats Row (New Icons Section) ---
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _controller.getNotificationJobModelById?.booking!.passengers==null?
                                  _buildStatItem(Icons.person_outline, "Passenger",  "0", theme):
                                  _buildStatItem(Icons.person_outline, "Passenger",  _controller.getNotificationJobModelById?.booking!.passengers.toString()??"0", theme),
                                  _controller.getNotificationJobModelById?.booking!.luggages==null?
                                  _buildStatItem(Icons.work_outline, "Luggage", "0", theme):
                                  _buildStatItem(Icons.work_outline, "Luggage", _controller.getNotificationJobModelById?.booking!.luggages.toString()??"0", theme),
                                  _controller.getNotificationJobModelById?.booking!.handLuggages==null?
                                  _buildStatItem(Icons.shopping_bag_outlined, "Hand Luggage","0", theme):
                                  _buildStatItem(Icons.shopping_bag_outlined, "Hand Luggage", _controller.getNotificationJobModelById?.booking!.handLuggages.toString()??"0", theme),
                                  _buildStatItem(Icons.route_outlined, "Journey Type", _controller.getNotificationJobModelById?.booking!.journeyType!.journeyType!.toUpperCase().toString()??"", theme),
                                ],
                              ),

                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 15),
                                child: Divider(thickness: 0.5),
                              ),

                              // --- Info Rows ---
                              infoRow("Name: ", _controller.getNotificationJobModelById?.booking?.name!.toUpperCase() ?? "N/A", theme.textTheme.bodyMedium!.color),
                              const SizedBox(height: 8),
                              infoRow(
                                  "Date: ",
                                  _controller.getNotificationJobModelById?.booking?.pickupDate != null
                                      ? DateFormat('dd-MM-yyyy').format(DateTime.parse(_controller.getNotificationJobModelById!.booking!.pickupDate.toString()))
                                      : "N/A",
                                  theme.textTheme.bodyMedium!.color
                              ),
                              const SizedBox(height: 8),
                              infoRow("Time: ", _controller.getNotificationJobModelById?.booking?.pickupTime ?? "N/A", theme.textTheme.bodyMedium!.color),
                              const SizedBox(height: 8),
                              infoRow("Pick Notes: ", _controller.getNotificationJobModelById?.booking?.pickupDoorNumber!.capitalize ?? "No notes", theme.textTheme.bodyMedium!.color),
                              const SizedBox(height: 8),
                              infoRow("Drop Notes: ", _controller.getNotificationJobModelById?.booking?.dropoffDoorNumber!.capitalize ?? "No notes", theme.textTheme.bodyMedium!.color),
                              if (_controller.getNotificationJobModelById?.booking?.escort?.name != null &&
                                  _controller.getNotificationJobModelById!.booking!.escort!.name!.toString().isNotEmpty) ...[
                                const SizedBox(height: 8),
                                infoRow(
                                  "Escort: ",
                                  _controller.getNotificationJobModelById!.booking!.escort!.name!.toUpperCase(),
                                  theme.textTheme.bodyMedium!.color,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: heights / 35),
                    _buildRouteCard(
                      pickup: booking.pickup,
                      viapoints: booking.viapoints,
                      dropoff: booking.dropoff,
                      theme: theme,
                      heights: heights,
                      widths: widths,
                    ),
                      SizedBox(height: heights / 35),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: Container(
                        width: widths,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          color: theme.cardColor,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            )
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(15.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Other Information",
                                        style: TextStyle(
                                          color: theme.textTheme.bodyLarge!.color,
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Container(
                                        width: 170,
                                        height: 4,
                                        margin: const EdgeInsets.only(top: 4),
                                        decoration: BoxDecoration(
                                          color: const Color(0xff7855CB),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Spacer(),
                                  OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: const Color(0xff7855CB),
                                      side: const BorderSide(color: Color(0xff7855CB), width: 1.5),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    ),
                                    onPressed: () => _showOtherInfoBottomSheet(context, booking),
                                    icon: const Icon(Icons.info_outline, size: 18),
                                    label: const Text("Details", style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                              if (booking?.escort != null) ...[
                                const SizedBox(height: 12),
                                infoRow(
                                  "Escort: ",
                                  booking.escort?.name?.toUpperCase() ?? "N/A",
                                  theme.textTheme.bodyMedium!.color,
                                ),
                              ],
                              const SizedBox(height: 16),
                              // _buildBottomSheetSection(
                              //   title: "Flight Information",
                              //   icon: Icons.flight_takeoff,
                              //   items: [
                              //     _buildBottomSheetTile("Flight Number", booking.flightNumber ?? "N/A"),
                              //     _buildBottomSheetTile("Arriving Time", booking.arrivingFrom ?? "N/A"),
                              //   ],
                              // ),
                              // const SizedBox(height: 16),
                              // _buildBottomSheetSection(
                              //   title: "Child Seat Information",
                              //   icon: Icons.child_friendly,
                              //   items: [
                              //     if (booking.childSeat != null && booking.childSeat!.isNotEmpty)
                              //       _buildChildSeatTable(booking.childSeat!, context)
                              //     else
                              //       _buildBottomSheetTile("Child Seats", "None"),
                              //   ],
                              // ),
                              // const SizedBox(height: 16),
                              // _buildBottomSheetSection(
                              //   title: "Notes & Instructions",
                              //   icon: Icons.note_alt_outlined,
                              //   items: [
                              //     _buildBottomSheetTile("Pickup Notes", booking.pickupDoorNumber ?? "No notes"),
                              //     _buildBottomSheetTile("Dropoff Notes", booking.dropoffDoorNumber ?? "No notes"),
                              //     if (booking.specialInstructions != null && booking.specialInstructions.toString().isNotEmpty)
                              //       _buildBottomSheetTile("Special Instructions", booking.specialInstructions.toString()),
                              //   ],
                              // ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: heights / 35),
                  ],
                ),
              ),
                        ),
            );
        }
      ),
    );
  }

  Widget _buildRouteCard({
    required String? pickup,
    required List<Viapoint>? viapoints,
    required String? dropoff,
    required ThemeData theme,
    required double heights,
    required double widths,
  }) {
    final validViaPoints = (viapoints ?? [])
        .where((v) => (v.viapoint ?? '').trim().isNotEmpty)
        .toList();

    Widget buildStop({
      required IconData icon,
      required Color iconColor,
      required String title,
      required String? address,
    }) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2.0),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: theme.textTheme.bodyMedium!.color,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  (address ?? "").toUpperCase(),
                  style: TextStyle(
                    fontSize: 15,
                    color: theme.textTheme.bodyMedium!.color,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: Container(
        width: widths,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: theme.cardColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Route Details",
                style: TextStyle(
                  color: theme.textTheme.bodyLarge!.color,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                width: 140,
                height: 4,
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: const Color(0xff7855CB),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              SizedBox(height: heights * 0.018),
              buildStop(
                icon: Icons.my_location,
                iconColor: Colors.green,
                title: "Pickup Location",
                address: pickup,
              ),
              for (int i = 0; i < validViaPoints.length; i++) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(thickness: 0.5),
                ),
                buildStop(
                  icon: Icons.alt_route,
                  iconColor: const Color(0xffE67E22),
                  title: "Via Point ${i + 1}",
                  address: validViaPoints[i].viapoint,
                ),
              ],
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(thickness: 0.5),
              ),
              buildStop(
                icon: Icons.location_pin,
                iconColor: Colors.redAccent,
                title: "Dropoff Location",
                address: dropoff,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget infoRow(String title, String value, color) {
    return Row(
      children: [
        Flexible(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 18,
              // fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),

        Flexible(
          child: Text(
            "$value",
            style: TextStyle(
              fontSize: 16,
              // fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ],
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
                                ? () => _callNumber(booking.escort!.mobile)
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
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: theme.textTheme.bodyMedium?.color,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                    child: Text(
                      ageText,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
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

class SwipeActionButton extends StatefulWidget {
  final String text;
  final FutureOr<void> Function() onComplete;

  const SwipeActionButton({
    super.key,
    required this.text,
    required this.onComplete,
  });

  @override
  State<SwipeActionButton> createState() => _SwipeActionButtonState();
}

class _SwipeActionButtonState extends State<SwipeActionButton> {
  double dragX = 0;
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {

    final maxWidth = MediaQuery.of(context).size.width - 140;

    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(40),
      ),
      child: Stack(
        children: [
          Center(
            child: Text(
              widget.text,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          GestureDetector(
            onHorizontalDragUpdate: (details) {
              if (_isProcessing) return;
              setState(() {
                dragX += details.delta.dx;
                if (dragX < 0) dragX = 0;
                if (dragX >= maxWidth) {
                  _isProcessing = true;
                  dragX = 0;
                  Future.sync(widget.onComplete).whenComplete(() {
                    if (mounted) {
                      setState(() => _isProcessing = false);
                    }
                  });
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
                decoration: const BoxDecoration(
                  color:Color.fromARGB(255, 91, 19, 128),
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



Widget _buildStatItem(IconData icon, String label, String value, ThemeData theme) {
  return Column(
    children: [
      Icon(icon, color: const Color(0xff7855CB), size: 22),
      const SizedBox(height: 5),
      Text(
        value,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: theme.textTheme.bodyLarge!.color,
          fontSize: 14,
        ),
      ),
      Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: theme.textTheme.bodySmall!.color,
          fontSize: 13,
        ),
      ),
    ],
  );
}
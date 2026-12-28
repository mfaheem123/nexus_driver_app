// import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/FareMeter/fare_Controller.dart';
// import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/DriverDeshboard/DriverDashboard.dart';
// import 'package:driver_app_alpha/theme/theme.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:wakelock_plus/wakelock_plus.dart';
//
//
// class ShowAmount extends StatefulWidget {
//   const ShowAmount({Key? key}) : super(key: key);
//
//   @override
//   State<ShowAmount> createState() => _ShowAmountState();
//
//
//
// }
//
// class _ShowAmountState extends State<ShowAmount> {
//
//   /// ✅ Booking ID
//   String bookingId = "";
//
//   /// ✅ Base Fare (API se)
//   double baseFare = 0;
//
//   /// ✅ Extra Charges
//   double parkingCharges = 0;
//   double waitingCharges = 0;
//   double extraDropCharges = 0;
//
//   /// ✅ Final Total (API bhejne ke liye)
//   double finalTotalFare = 0;
//
//   final TextEditingController parkingController = TextEditingController();
//   final TextEditingController waitingController = TextEditingController();
//   final TextEditingController extraDropController = TextEditingController();
//
//   FareController controller = Get.put(FareController());
//
//   @override
//   void initState() {
//     super.initState();
//     WakelockPlus.enable();
//     /// ✅ Booking ID Receive
//     final args = Get.arguments;
//     if (args != null && args is Map) {
//       bookingId = args['booking_id']?.toString() ?? "";
//     }
//
//     print("BOOKING ID RECEIVED =====> $bookingId");
//
//     parkingController.text = "0";
//     waitingController.text = "0";
//     extraDropController.text = "0";
//
//   }
//
//   /// ✅ Total Fare Calculate
//   void calculateTotalFare() {
//
//     finalTotalFare = baseFare + parkingCharges + waitingCharges + extraDropCharges;
//
//     setState(() {});
//   }
//
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//
//     return WillPopScope(
//       onWillPop: () async => false,
//       child: GetBuilder<FareController>(
//         initState: (v) {
//           controller.GetJobBYNotification(bookingId);
//         },
//         builder: (controller) {
//
//           /// ✅ API Base Fare Safe Read
//           baseFare = double.tryParse(
//               controller.getNotificationJobModelById?.booking?.fares
//                   ?.toString() ??
//                   "0") ??
//               0;
//
//           /// ✅ Har Build Pe Total Update
//           finalTotalFare = baseFare + parkingCharges + waitingCharges + extraDropCharges;
//
//           return Scaffold(
//             backgroundColor: theme.cardColor,
//             body: SafeArea(
//               child: Padding(
//                 padding: const EdgeInsets.all(20),
//                 child: SingleChildScrollView(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//
//                       const SizedBox(height: 20),
//
//                       /// 🔥 Base Fare (API)
//                       // Text(
//                       //   "s",
//                       //   style: TextStyle(
//                       //     fontSize: 22,
//                       //     fontWeight: FontWeight.bold,
//                       //     color: theme.hintColor,
//                       //   ),
//                       // ),
//
//                       const SizedBox(height: 8),
//
//                       Text(
//                         "£${baseFare.toStringAsFixed(2)}",
//                         style: TextStyle(
//                           fontSize: 40,
//                           fontWeight: FontWeight.bold,
//                           color: theme.hintColor,
//                         ),
//                       ),
//
//                       const SizedBox(height: 30),
//
//                       /// 🔥 Extra Charges
//                       Text(
//                         "Extra Charges",
//                         style: TextStyle(
//                           fontSize: 22,
//                           fontWeight: FontWeight.bold,
//                           color: theme.hintColor,
//                         ),
//                       ),
//
//                       const SizedBox(height: 10),
//
//                       _buildTextField(
//                         controller: parkingController,
//                         label: "Parking Charges",
//                         onChanged: (value) {
//                           parkingCharges = double.tryParse(value) ?? 0;
//                           calculateTotalFare();
//                         },
//                       ),
//
//                       _buildTextField(
//                         controller: waitingController,
//                         label: "Waiting Charges",
//                         onChanged: (value) {
//                           waitingCharges =
//                               double.tryParse(value) ?? 0;
//                           calculateTotalFare();
//                         },
//                       ),
//
//                       _buildTextField(
//                         controller: extraDropController,
//                         label: "Extra Drop Charges",
//                         onChanged: (value) {
//                           extraDropCharges =
//                               double.tryParse(value) ?? 0;
//                           calculateTotalFare();
//                         },
//                       ),
//
//                       const SizedBox(height: 30),
//
//                       /// 🔥 FINAL TOTAL (Live Update)
//                       Text(
//                         "Total Fares",
//                         style: TextStyle(
//                           fontSize: 22,
//                           fontWeight: FontWeight.bold,
//                           color: theme.hintColor,
//                         ),
//                       ),
//
//                       const SizedBox(height: 8),
//
//                       Text(
//                         "£${finalTotalFare.toStringAsFixed(2)}",
//                         style: TextStyle(
//                           fontSize: 55,
//                           fontWeight: FontWeight.bold,
//                           color: theme.hintColor,
//                         ),
//                       ),
//
//                       const SizedBox(height: 90),
//
//                       /// 🔥 Submit Button
//                       SizedBox(
//                         width: double.infinity,
//                         child: ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor:
//                             const Color.fromARGB(255, 91, 19, 128),
//                             padding:
//                             const EdgeInsets.symmetric(vertical: 15),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(20),
//                             ),
//                           ),
//                           onPressed: () async {
//
//                             WakelockPlus.disable(); // 🔥 yahan bhi
//
//                             /// ✅ Final Fare Ready
//                             print("Booking ID => $bookingId");
//                             print("Final Total Fare => $finalTotalFare");
//                             controller.PostTotalFare(baseFare,extraDropCharges,waitingCharges,parkingCharges,finalTotalFare,bookingId);
//                             /// 👉 Yahi API me bhejna hai
//
//                             // Get.offAll(() => DriverDashboard());
//                           },
//                           child: const Text(
//                             "SUBMIT",
//                             style: TextStyle(
//                               fontSize: 18,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String label,
//     required Function(String) onChanged,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12),
//       child: TextField(
//         controller: controller,
//         keyboardType:
//         const TextInputType.numberWithOptions(decimal: true),
//         decoration: InputDecoration(
//           labelText: label,
//           prefixText: "£ ",
//           prefixStyle: TextStyle(color: Colors.black),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(8),
//           ),
//         ),
//         onChanged: onChanged,
//       ),
//     );
//   }
// }
import 'dart:convert'; // 🔥 JSON decode karne ke liye
import 'package:driver_app_alpha/Component/Network/API.dart';
import 'package:driver_app_alpha/Component/Network/baseUrl.dart';
import 'package:driver_app_alpha/Routes/app_pages.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/FareMeter/ShowAmount/fare_qr_card.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/FareMeter/fare_Controller.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/DriverDeshboard/controller/controller.dart';
import 'package:driver_app_alpha/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http; // 🔥 API hit karne ke liye package
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

// Note: Agar aapko Api class direct use karni hai to ensure karein iska import upar maujood ho,
// jaise aapke project me jahan bhi Api class define hai (e.g., import 'package:driver_app_alpha/services/api.dart';)

class ShowAmount extends StatefulWidget {
  const ShowAmount({Key? key}) : super(key: key);

  @override
  State<ShowAmount> createState() => _ShowAmountState();
}

class _ShowAmountState extends State<ShowAmount> {
  /// ✅ Booking ID
  String bookingId = "";

  /// ✅ Base Fare (API se)
  double baseFare = 0;

  /// ✅ Extra Charges
  double parkingCharges = 0;
  double waitingCharges = 0;
  double extraDropCharges = 0;

  /// ✅ Final Total (API bhejne ke liye)
  double finalTotalFare = 0;

  final TextEditingController parkingController = TextEditingController();
  final TextEditingController waitingController = TextEditingController();
  final TextEditingController extraDropController = TextEditingController();

  FareController controller = Get.put(FareController());
  late final Deshboard dashboardController;
  WebSocketChannel? _featuresChannel;
  bool isLoading = false; // 🔥 Button loader ke liye
  String? selectedPaymentTypeId;

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    controller.clearStripePaymentQr();
    controller.fetchPaymentTypes();

    dashboardController = Get.isRegistered<Deshboard>()
        ? Get.find<Deshboard>()
        : Get.put(Deshboard());
    dashboardController.loadCachedDriverFeatures();
    dashboardController.GetDriverFeature();
    _featuresChannel = dashboardController.connectFeaturesSocket(
      onUpdated: () {
        if (!mounted) return;
        if (dashboardController.currentFeatures?.payByCard != true &&
            selectedPaymentTypeId != null) {
          setState(() {
            selectedPaymentTypeId = null;
          });
          controller.clearStripePaymentQr();
        }
      },
    );

    /// ✅ Booking ID & Fare Receive
    final args = Get.arguments;
    if (args != null && args is Map) {
      bookingId = args['booking_id']?.toString() ?? "";
      final fareArg = args['fixed_fare'] ?? args['fares'] ?? args['fare'] ?? args['base_fare'];
      if (fareArg != null) {
        baseFare = double.tryParse(fareArg.toString()) ?? 0.0;
        finalTotalFare = baseFare;
      }
    }

    print("BOOKING ID RECEIVED =====> $bookingId | BASE FARE: $baseFare");
    controller.activeStripeBookingId = bookingId.isNotEmpty ? bookingId : null;

    parkingController.text = "0";
    waitingController.text = "0";
    extraDropController.text = "0";
  }

  @override
  void dispose() {
    _featuresChannel?.sink.close();
    super.dispose();
  }

  /// ✅ Total Fare Calculate
  void calculateTotalFare() {
    finalTotalFare = baseFare + parkingCharges + waitingCharges + extraDropCharges;
    setState(() {});
  }

  /// 🔥 New Driver Fob API Function
  Future<void> checkDriverFob() async {
    setState(() {
      isLoading = true;
    });

    try {
      // ✅ Aapka original SharedPreferences / GetStorage se ID read karne ka tarika
      var storedId = Api().sp.read('id');
      int driverId = int.tryParse(storedId.toString()) ?? 0;

      final String currentApiUrl = Environment().config.apiUrl;
      final String apiUrl = "${currentApiUrl}bookings/driver-fob/$driverId";
      print("CALLING FOB API URL =====> $apiUrl");

      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer ${Api().sp.read('token')}",
        },
      );

      print("FOB API Response Status: ${response.statusCode}");
      print("FOB API Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // ✅ Check if fob is true (Boolean ya String dono formats safe handle kiye hain)
        if (data['fob'] == true || data['fob'].toString().toLowerCase() == 'true') {
          print("FOB is TRUE -> Checking Fare Meter Applicability");
          final targetBookingId = (data['booking_id'] != null && data['booking_id'].toString().isNotEmpty)
              ? data['booking_id'].toString()
              : bookingId;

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
              print("Error fetching booking details for fare meter check: $e");
            }
          }

          if (isFareMeter) {
            print("Fare Meter is APPLICABLE -> Navigating to RideInfoFareMeter");
            Get.offAllNamed(
              Routes.RideInfoFareMeter,
              arguments: {
                'booking_id': targetBookingId,
              },
            );
          } else {
            print("Fare Meter is NOT APPLICABLE -> Navigating to RideInfo");
            Get.offAllNamed(
              Routes.rideInfoScreen,
              arguments: {
                'booking_id': targetBookingId,
              },
            );
          }
        } else {
          print("FOB is FALSE -> Going to Driver Dashboard");
          Get.offAllNamed(Routes.driverDashboard);
        }
      } else {
        print("API Error, navigating to default dashboard");
        Get.offAllNamed(Routes.driverDashboard);
      }
    } catch (e) {
      print("Exception occurs while calling FOB API: $e");
      Get.offAllNamed(Routes.driverDashboard);
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return WillPopScope(
      onWillPop: () async => false,
      child: GetBuilder<FareController>(
        initState: (v) {
          controller.GetJobBYNotification(bookingId);
        },
        builder: (controller) {
          /// ✅ API Base Fare Safe Read (only overwrite if API returned a valid non-zero fare)
          final apiFareStr = controller.getNotificationJobModelById?.booking?.fares?.toString();
          if (apiFareStr != null && apiFareStr.isNotEmpty) {
            final parsedApiFare = double.tryParse(apiFareStr);
            if (parsedApiFare != null && parsedApiFare > 0) {
              baseFare = parsedApiFare;
            }
          }

          /// ✅ Har Build Pe Total Update
          finalTotalFare = baseFare + parkingCharges + waitingCharges + extraDropCharges;

          return Scaffold(
            backgroundColor: theme.cardColor,
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),

                      Text(
                        "£${baseFare.toStringAsFixed(2)}",
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: theme.hintColor,
                        ),
                      ),

                      const SizedBox(height: 30),

                      /// 🔥 Extra Charges
                      Text(
                        "Extra Charges",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: theme.hintColor,
                        ),
                      ),

                      const SizedBox(height: 10),

                      _buildTextField(
                        controller: parkingController,
                        label: "Parking Charges",
                        onChanged: (value) {
                          parkingCharges = double.tryParse(value) ?? 0;
                          calculateTotalFare();
                        },
                      ),

                      _buildTextField(
                        controller: waitingController,
                        label: "Waiting Charges",
                        onChanged: (value) {
                          waitingCharges = double.tryParse(value) ?? 0;
                          calculateTotalFare();
                        },
                      ),

                      _buildTextField(
                        controller: extraDropController,
                        label: "Extra Drop Charges",
                        onChanged: (value) {
                          extraDropCharges = double.tryParse(value) ?? 0;
                          calculateTotalFare();
                        },
                      ),

                      const SizedBox(height: 30),

                      /// 🔥 FINAL TOTAL (Live Update)
                      Text(
                        "Total Fares",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: theme.hintColor,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        "£${finalTotalFare.toStringAsFixed(2)}",
                        style: TextStyle(
                          fontSize: 55,
                          fontWeight: FontWeight.bold,
                          color: theme.hintColor,
                        ),
                      ),

                      GetBuilder<Deshboard>(
                        builder: (dashboardCtrl) {
                          final bool canPayByCard =
                              dashboardCtrl.currentFeatures?.payByCard == true;
                          final bool isCreditCardSelected = canPayByCard &&
                              PaymentTypeQrSection.isCreditCardType(
                                controller.paymentTypes,
                                selectedPaymentTypeId,
                              );
                          final bool showSubmitButton =
                              !isCreditCardSelected ||
                                  controller.isCreditCardPaymentReceived;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (canPayByCard) ...[
                                const SizedBox(height: 24),
                                PaymentTypeQrSection(
                                  bookingId: bookingId,
                                  totalFare: finalTotalFare,
                                  paymentTypes: controller.paymentTypes,
                                  isLoading: controller.isLoadingPaymentTypes,
                                  selectedPaymentTypeId: selectedPaymentTypeId,
                                  stripePaymentUrl: controller.stripePaymentUrl,
                                  stripePaymentFare:
                                      controller.stripePaymentFare,
                                  isLoadingStripeQr:
                                      controller.isLoadingStripePayment,
                                  stripeQrError: controller.stripePaymentError,
                                  paymentReceived:
                                      controller.isCreditCardPaymentReceived,
                                  onRetry: controller.fetchPaymentTypes,
                                  onRefreshStripeQr: () {
                                    controller.createStripePaymentLink(
                                      bookingId: bookingId,
                                      totalFare: finalTotalFare,
                                    );
                                  },
                                  onChanged: (value) {
                                    setState(() {
                                      selectedPaymentTypeId = value;
                                    });
                                    if (PaymentTypeQrSection.isCreditCardType(
                                        controller.paymentTypes, value)) {
                                      controller.createStripePaymentLink(
                                        bookingId: bookingId,
                                        totalFare: finalTotalFare,
                                      );
                                    } else {
                                      controller.clearStripePaymentQr();
                                    }
                                  },
                                ),
                              ],

                              const SizedBox(height: 24),

                              /// 🔥 Submit Button
                              if (showSubmitButton)
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color.fromARGB(
                                          255, 91, 19, 128),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 15),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                    onPressed: isLoading
                                        ? null
                                        : () async {
                                            WakelockPlus.disable();

                                            print("Booking ID => $bookingId");
                                            print(
                                                "Final Total Fare => $finalTotalFare");

                                            setState(() {
                                              isLoading = true;
                                            });

                                            bool posted =
                                                await controller.PostTotalFaree(
                                              baseFare,
                                              extraDropCharges,
                                              waitingCharges,
                                              parkingCharges,
                                              finalTotalFare,
                                              bookingId,
                                            );

                                            if (posted) {
                                              await checkDriverFob();
                                            } else {
                                              if (mounted) {
                                                setState(() {
                                                  isLoading = false;
                                                });
                                              }
                                            }
                                          },
                                    child: isLoading
                                        ? const SizedBox(
                                            height: 20,
                                            width: 20,
                                            child: CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const Text(
                                            "SUBMIT",
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required Function(String) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          prefixText: "£ ",
          prefixStyle: const TextStyle(color: Colors.black),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onChanged: onChanged,
      ),
    );
  }
}
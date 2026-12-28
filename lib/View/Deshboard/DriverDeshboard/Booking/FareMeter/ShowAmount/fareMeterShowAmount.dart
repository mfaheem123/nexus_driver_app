// import 'package:driver_app_alpha/Component/Network/API.dart';
// import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/FareMeter/fare_Controller.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:wakelock_plus/wakelock_plus.dart';
//
// class FareMeterShowAmount extends StatefulWidget {
//   const FareMeterShowAmount({Key? key}) : super(key: key);
//
//   @override
//   State<FareMeterShowAmount> createState() => _FareMeterShowAmountState();
// }
//
// class _FareMeterShowAmountState extends State<FareMeterShowAmount> with WidgetsBindingObserver {
//   String bookingId = "";
//   double baseFare = 0; // Ye meter se aane wala fare ban jayega
//   double parkingCharges = 0;
//   double waitingCharges = 0;
//   double extraDropCharges = 0;
//   double finalTotalFare = 0;
//
//   final TextEditingController parkingController = TextEditingController();
//   final TextEditingController waitingController = TextEditingController();
//   final TextEditingController extraDropController = TextEditingController();
//
//   final FareController controller = Get.put(FareController());
//
//   @override
//   // void initState() {
//   //   super.initState();
//   //   WakelockPlus.enable();
//   //   /// ✅ Arguments Receive Karein
//   //   final args = Get.arguments;
//   //   if (args != null && args is Map) {
//   //     bookingId = args['booking_id']?.toString() ?? "";
//   //     waitingCharges = (args['waitCharge']?.toString() ?? "") as double;
//   //
//   //     // 🔥 Meter se aane wala live fare yahan receive ho raha hai
//   //     baseFare = double.tryParse(args['meter_fare']?.toString() ?? "0") ?? 0;
//   //   }
//   //
//   //   print("BOOKING ID: $bookingId | METER FARE: $baseFare");
//   //
//   //   parkingController.text = "0";
//   //   waitingController.text = "0";
//   //   extraDropController.text = "0";
//   //
//   //   // Initial calculation
//   //   calculateTotalFare();
//   // }
//   @override
//   void initState() {
//     super.initState();
//
//     WidgetsBinding.instance.addObserver(this);
//
//     // 🔥 Double safety
//     Future.delayed(const Duration(milliseconds: 300), () {
//       WakelockPlus.enable();
//     });
//
//     // 🔥 Repeat ensure (OEM bugs ke liye)
//     Future.delayed(const Duration(seconds: 2), () {
//       WakelockPlus.enable();
//     });
//
//     final args = Get.arguments;
//     if (args != null && args is Map) {
//       bookingId = args['booking_id']?.toString() ?? "";
//       waitingCharges = double.tryParse(args['waitCharge']?.toString() ?? "0") ?? 0.0;
//       baseFare = double.tryParse(args['meter_fare']?.toString() ?? "0") ?? 0.0;
//     }
//
//     parkingController.text = "0";
//     waitingController.text = waitingCharges.toString();
//     extraDropController.text = "0";
//
//     calculateTotalFare();
//   }
//
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     if (state == AppLifecycleState.resumed) {
//       // Jab app wapas foreground mein aaye, dobara enable karein
//       WakelockPlus.enable();
//       print("Wakelock Re-enabled on Resume");
//     }
//   }
//   // @override
//   // void dispose() {
//   //   WidgetsBinding.instance.removeObserver(this);
//   //   WakelockPlus.disable();
//   //   super.dispose();
//   // }
//   void calculateTotalFare() {
//     setState(() {
//       finalTotalFare = baseFare + parkingCharges + waitingCharges + extraDropCharges;
//     });
//   }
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
//           /// ❌ PURANA LOGIC REMOVED:
//           /// baseFare = double.tryParse(...) <--- Ye line hata di gayi hai
//           /// taake arguments wala live fare save rahe.
//
//           // Live sync for build cycle
//           finalTotalFare = baseFare + parkingCharges + waitingCharges + extraDropCharges;
//
//           return Scaffold(
//             backgroundColor: theme.cardColor,
//             appBar: AppBar(
//               title: const Text("Final Fare Collection"),
//               automaticallyImplyLeading: false,
//               backgroundColor: const Color.fromARGB(255, 91, 19, 128),
//               foregroundColor: Colors.white,
//             ),
//             body: SafeArea(
//               child: Padding(
//                 padding: const EdgeInsets.all(20),
//                 child: SingleChildScrollView(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const SizedBox(height: 10),
//
//                       _amountDisplayTile("Meter Fare", baseFare, theme),
//
//                       // ✅ Waiting Charges Display (Ab ye dynamic dikhega)
//                       // _amountDisplayTile("Waiting Charges", waitingCharges, theme),
//
//                       // Text(
//                       //   "Meter Fare",
//                       //   style: TextStyle(fontSize: 18, color: theme.hintColor.withOpacity(0.7)),
//                       // ),
//                       // Text(
//                       //   "£${baseFare.toStringAsFixed(2)}",
//                       //   style: TextStyle(fontSize: 45, fontWeight: FontWeight.bold, color: theme.hintColor),
//                       // ),
//                       //
//                       // Text(
//                       //   "Waiting Charges",
//                       //   style: TextStyle(fontSize: 18, color: theme.hintColor.withOpacity(0.7)),
//                       // ),
//                       // Text(
//                       //   "£$waitingCharges",
//                       //   style: TextStyle(fontSize: 45, fontWeight: FontWeight.bold, color: theme.hintColor),
//                       // ),
//                       const SizedBox(height: 20),
//                       const Divider(),
//                       const SizedBox(height: 20),
//
//                       Text(
//                         "Extra Charges",
//                         style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: theme.hintColor),
//                       ),
//                       const SizedBox(height: 15),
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
//                       // _buildTextField(
//                       //   controller: waitingController,
//                       //   label: "Waiting Charges",
//                       //
//                       //   readOnly: true,
//                       //   onChanged: (value) {
//                       //     waitingCharges = waitingCharges;
//                       //     calculateTotalFare();
//                       //   },
//                       // ),
//                       // SizedBox(height: 10,),
//
//                       // TextFormField(
//                       //   initialValue: waitingCharges.toString(), // Hint ki jagah initialValue behtar hai
//                       //   readOnly: true,
//                       //   enabled: true,
//                       //   style: const TextStyle(
//                       //     fontWeight: FontWeight.bold,
//                       //     color: Colors.black,
//                       //     fontSize: 16,
//                       //   ),
//                       //   decoration: InputDecoration(
//                       //     labelText: "Waiting Charges",
//                       //     floatingLabelBehavior: FloatingLabelBehavior.always, // Label hamesha upar rahega
//                       //     prefixText: "£ ",
//                       //     filled: true,
//                       //     fillColor: Colors.grey.withOpacity(0.1),
//                       //     hintText: double.parse(waitingCharges.toString()).toStringAsFixed(1),
//                       //     hintStyle: TextStyle(
//                       //             color: Colors.black
//                       //           ),
//                       //
//                       //     // Default Border
//                       //     border: OutlineInputBorder(
//                       //       borderRadius: BorderRadius.circular(12),
//                       //       borderSide: const BorderSide(color: Color.fromARGB(255, 91, 19, 128), width: 1),
//                       //     ),
//                       //
//                       //     // Jab field focused na ho tab bhi border dikhane ke liye
//                       //     enabledBorder: OutlineInputBorder(
//                       //       borderRadius: BorderRadius.circular(12),
//                       //       borderSide: BorderSide(color: Colors.grey.shade400, width: 1),
//                       //     ),
//                       //
//                       //     labelStyle: const TextStyle(
//                       //       color: Color.fromARGB(255, 91, 19, 128),
//                       //       fontWeight: FontWeight.w500,
//                       //     ),
//                       //   ),
//                       // ),
//                       TextFormField(
//                         // .toStringAsFixed(2) use karein taake hamesha 2 decimal places rahein
//                         initialValue: waitingCharges.toStringAsFixed(2),
//                         readOnly: true,
//                         enabled: true,
//                         style: const TextStyle(
//                           fontWeight: FontWeight.bold,
//                           color: Colors.black,
//                           fontSize: 16,
//                         ),
//                         decoration: InputDecoration(
//                           labelText: "Waiting Charges",
//                           floatingLabelBehavior: FloatingLabelBehavior.always,
//                           prefixText: "£ ",
//                           filled: true,
//                           fillColor: Colors.grey.withOpacity(0.1),
//
//                           // Yahan bhi consistency ke liye fixed use karein
//                           hintText: waitingCharges.toStringAsFixed(2),
//                           hintStyle: const TextStyle(color: Colors.black),
//
//                           border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(12),
//                             borderSide: const BorderSide(color: Color.fromARGB(255, 91, 19, 128), width: 1),
//                           ),
//                           enabledBorder: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(12),
//                             borderSide: BorderSide(color: Colors.grey.shade400, width: 1),
//                           ),
//                           labelStyle: const TextStyle(
//                             color: Color.fromARGB(255, 91, 19, 128),
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                       ),
//                       SizedBox(height: 15,),
//                        _buildTextField(
//
//                         controller: extraDropController,
//                         label: "Extra Drop Charges",
//                         onChanged: (value) {
//                           extraDropCharges = double.tryParse(value) ?? 0;
//                           calculateTotalFare();
//                         },
//                       ),
//
//                       const SizedBox(height: 30),
//
//                       /// 🔥 FINAL TOTAL COLLECT BOX
//                       Container(
//                         width: double.infinity,
//                         padding: const EdgeInsets.all(25),
//                         decoration: BoxDecoration(
//                           color: const Color.fromARGB(255, 91, 19, 128).withOpacity(0.05),
//                           borderRadius: BorderRadius.circular(20),
//                           border: Border.all(color: const Color.fromARGB(255, 91, 19, 128).withOpacity(0.2)),
//                         ),
//                         child: Column(
//                           children: [
//                             const Text("TOTAL TO COLLECT", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
//                             const SizedBox(height: 10),
//                             Text(
//                               "£${finalTotalFare.toStringAsFixed(2)}",
//                               style: const TextStyle(fontSize: 55, fontWeight: FontWeight.bold, color: Color.fromARGB(255, 91, 19, 128)),
//                             ),
//                           ],
//                         ),
//                       ),
//
//                       const SizedBox(height: 40),
//
//                       Obx(() => SizedBox(
//                         width: double.infinity,
//                         child: ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: const Color.fromARGB(255, 91, 19, 128),
//                             padding: const EdgeInsets.symmetric(vertical: 18),
//                             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//                           ),
//                           onPressed: controller.TotalFareLoader.value
//                               ? null
//                               : () async {
//                             // Shared Preferences se ID hamesha String ya Int ho sakti hai
//                             // Safe side ke liye hum ise String mein le kar int mein parse karenge
//                             var storedId = Api().sp.read('id');
//                             int driverId = int.tryParse(storedId.toString()) ?? 0;
//
//                             // 1. Ab integer pass karein
//                             bool fobDetected = await controller.GetFobStatus(driverId);
//
//                               // 2. Agar FOB detected nahi hai, tabhi purana fare post karein
//                             if (!fobDetected) {
//                               await controller.PostTotalFare(
//                                   baseFare,
//                                   extraDropCharges,
//                                   waitingCharges,
//                                   parkingCharges,
//                                   finalTotalFare,
//                                   bookingId
//                               );
//                             }
//                           },
//                           child: controller.TotalFareLoader.value
//                               ? const CircularProgressIndicator(color: Colors.white)
//                               : const Text("SUBMIT",
//                               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
//                         ),
//                       )),
//                       // Obx(() => SizedBox(
//                       //   width: double.infinity,
//                       //   child: ElevatedButton(
//                       //     style: ElevatedButton.styleFrom(
//                       //       backgroundColor: const Color.fromARGB(255, 91, 19, 128),
//                       //       padding: const EdgeInsets.symmetric(vertical: 18),
//                       //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//                       //     ),
//                       //     onPressed: controller.TotalFareLoader.value
//                       //         ? null
//                       //         : () async {
//                       //       // WakelockPlus.disable();
//                       //       await controller.PostTotalFare(
//                       //           baseFare,
//                       //           extraDropCharges,
//                       //           waitingCharges,
//                       //           parkingCharges,
//                       //           finalTotalFare,
//                       //           bookingId);
//                       //     },
//                       //     child: controller.TotalFareLoader.value
//                       //         ? const CircularProgressIndicator(color: Colors.white)
//                       //         : const Text("SUBMIT", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
//                       //   ),
//                       // )),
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
//   Widget _buildTextField({required TextEditingController controller, required String label, required Function(String) onChanged,bool readOnly = false,}) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 15),
//       child: TextField(
//
//         controller: controller,
//         readOnly: readOnly,
//         keyboardType: const TextInputType.numberWithOptions(decimal: true),
//         decoration: InputDecoration(
//           labelText: label,
//           prefixText: "£ ",
//           prefixIconColor: Colors.black,
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: const BorderSide(color: Color.fromARGB(255, 91, 19, 128), width: 2),
//           ),
//         ),
//         onChanged: onChanged,
//       ),
//     );
//   }
// }
// Widget _amountDisplayTile(String title, double amount, ThemeData theme) {
//   return Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       Text(title, style: TextStyle(fontSize: 16, color: theme.hintColor.withOpacity(0.6))),
//       Text(
//         "£${amount.toStringAsFixed(2)}",
//         style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: theme.hintColor),
//       ),
//       const SizedBox(height: 10),
//     ],
//   );
// }
///================================
///===============================================
// import 'package:driver_app_alpha/Component/Network/API.dart';
// import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/FareMeter/fare_Controller.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:wakelock_plus/wakelock_plus.dart';
//
// class FareMeterShowAmount extends StatefulWidget {
//   const FareMeterShowAmount({Key? key}) : super(key: key);
//
//   @override
//   State<FareMeterShowAmount> createState() => _FareMeterShowAmountState();
// }
//
// class _FareMeterShowAmountState extends State<FareMeterShowAmount> with WidgetsBindingObserver {
//   String bookingId = "";
//   double baseFare = 0;
//   double parkingCharges = 0;
//   double waitingCharges = 0;
//   double extraDropCharges = 0;
//   double finalTotalFare = 0;
//
//   // 🆕 Naye UI Parameters jo arguments se aayenge
//   double journeyCost = 0;
//   String waitingTime = "00:00";
//   double waitingTax = 0;
//   double taxAmount = 0;
//   double bookingFee = 0;
//   double loyaltyPointsDiscount = 0;
//
//   final TextEditingController parkingController = TextEditingController();
//   final TextEditingController waitingController = TextEditingController();
//   final TextEditingController extraDropController = TextEditingController();
//
//   final FareController controller = Get.put(FareController());
//
//   @override
//   void initState() {
//     super.initState();
//
//     WidgetsBinding.instance.addObserver(this);
//
//     Future.delayed(const Duration(milliseconds: 300), () {
//       WakelockPlus.enable();
//     });
//
//     Future.delayed(const Duration(seconds: 2), () {
//       WakelockPlus.enable();
//     });
//
//     final args = Get.arguments;
//     if (args != null && args is Map) {
//       bookingId = args['booking_id']?.toString() ?? "";
//       waitingCharges = double.tryParse(args['waitCharge']?.toString() ?? "0") ?? 0.0;
//       baseFare = double.tryParse(args['meter_fare']?.toString() ?? "0") ?? 0.0;
//
//       // 🆕 Naye fields ko safe parse karna taake app crash na ho
//       journeyCost = double.tryParse(args['journey_cost']?.toString() ?? "0") ?? 0.0;
//       waitingTime = args['waiting_time']?.toString() ?? "00:00";
//       waitingTax = double.tryParse(args['waiting_tax']?.toString() ?? "0") ?? 0.0;
//       taxAmount = double.tryParse(args['tax_amount']?.toString() ?? "0") ?? 0.0;
//       bookingFee = double.tryParse(args['booking_fee']?.toString() ?? "0") ?? 0.0;
//       loyaltyPointsDiscount = double.tryParse(args['loyalty_discount']?.toString() ?? "0") ?? 0.0;
//     }
//
//     parkingController.text = "0";
//     waitingController.text = waitingCharges.toString();
//     extraDropController.text = "0";
//
//     calculateTotalFare();
//   }
//
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     if (state == AppLifecycleState.resumed) {
//       WakelockPlus.enable();
//       print("Wakelock Re-enabled on Resume");
//     }
//   }
//
//   void calculateTotalFare() {
//     setState(() {
//       // ⚠️ Note: Agar naye parameters (jaise booking fee ya tax) Total calculation ka hissa hain,
//       // toh unhe aap yahan add kar sakte hain. Filhal base logic ko disturb nahi kiya gaya.
//       finalTotalFare = baseFare + parkingCharges + waitingCharges + extraDropCharges;
//     });
//   }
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
//           // Live sync for build cycle
//           finalTotalFare = baseFare + parkingCharges + waitingCharges + extraDropCharges;
//
//           return Scaffold(
//             backgroundColor: theme.cardColor,
//             appBar: AppBar(
//               title: const Text("Final Fare Collection"),
//               automaticallyImplyLeading: false,
//               backgroundColor: const Color.fromARGB(255, 91, 19, 128),
//               foregroundColor: Colors.white,
//             ),
//             body: SafeArea(
//               child: Padding(
//                 padding: const EdgeInsets.all(20),
//                 child: SingleChildScrollView(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const SizedBox(height: 10),
//
//                       // 1️⃣ Main Meter Fare Display
//                       // _amountDisplayTile("Meter Fare", baseFare, theme),
//
//                       // 🆕 Journey details section (Meter fare ke foran baad)
//                       _rowDisplayTile("Journey Cost", "£${baseFare.toStringAsFixed(2)}", theme),
//                       _rowDisplayTile("Waiting Time", waitingTime, theme),
//                       _rowDisplayTile("Waiting Tax", "£${waitingTax.toStringAsFixed(2)}", theme),
//                       _rowDisplayTile("Tax Amount", "£${taxAmount.toStringAsFixed(2)}", theme),
//
//                       const SizedBox(height: 15),
//                       const Divider(),
//                       const SizedBox(height: 10),
//
//                       // 🆕 2️⃣ Ride Charges Heading & Details
//                       Text(
//                         "Ride Charges",
//                         style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: theme.hintColor),
//                       ),
//                       const SizedBox(height: 15),
//                       _rowDisplayTile("Booking Fee", "£${bookingFee.toStringAsFixed(2)}", theme),
//                       _rowDisplayTile("Loyalty Points Discount", "- £${loyaltyPointsDiscount.toStringAsFixed(2)}", theme, isDiscount: true),
//
//                       const SizedBox(height: 15),
//                       const Divider(),
//                       const SizedBox(height: 10),
//
//                       // 3️⃣ Extra Charges (Input Fields)
//                       Text(
//                         "Extra Charges",
//                         style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: theme.hintColor),
//                       ),
//                       const SizedBox(height: 15),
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
//                       TextFormField(
//                         initialValue: waitingCharges.toStringAsFixed(2),
//                         readOnly: true,
//                         enabled: true,
//                         style: const TextStyle(
//                           fontWeight: FontWeight.bold,
//                           color: Colors.black,
//                           fontSize: 16,
//                         ),
//                         decoration: InputDecoration(
//                           labelText: "Waiting Charges",
//                           floatingLabelBehavior: FloatingLabelBehavior.always,
//                           prefixText: "£ ",
//                           filled: true,
//                           fillColor: Colors.grey.withOpacity(0.1),
//                           hintText: waitingCharges.toStringAsFixed(2),
//                           hintStyle: const TextStyle(color: Colors.black),
//                           border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(12),
//                             borderSide: const BorderSide(color: Color.fromARGB(255, 91, 19, 128), width: 1),
//                           ),
//                           enabledBorder: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(12),
//                             borderSide: BorderSide(color: Colors.grey.shade400, width: 1),
//                           ),
//                           labelStyle: const TextStyle(
//                             color: Color.fromARGB(255, 91, 19, 128),
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 15),
//                       _buildTextField(
//                         controller: extraDropController,
//                         label: "Extra Drop Charges",
//                         onChanged: (value) {
//                           extraDropCharges = double.tryParse(value) ?? 0;
//                           calculateTotalFare();
//                         },
//                       ),
//
//                       const SizedBox(height: 30),
//
//                       /// 🔥 FINAL TOTAL COLLECT BOX
//                       Container(
//                         width: double.infinity,
//                         padding: const EdgeInsets.all(25),
//                         decoration: BoxDecoration(
//                           color: const Color.fromARGB(255, 91, 19, 128).withOpacity(0.05),
//                           borderRadius: BorderRadius.circular(20),
//                           border: Border.all(color: const Color.fromARGB(255, 91, 19, 128).withOpacity(0.2)),
//                         ),
//                         child: Column(
//                           children: [
//                             const Text("TOTAL TO COLLECT", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
//                             const SizedBox(height: 10),
//                             Text(
//                               "£${finalTotalFare.toStringAsFixed(2)}",
//                               style: const TextStyle(fontSize: 55, fontWeight: FontWeight.bold, color: Color.fromARGB(255, 91, 19, 128)),
//                             ),
//                           ],
//                         ),
//                       ),
//
//                       const SizedBox(height: 40),
//
//                       Obx(() => SizedBox(
//                         width: double.infinity,
//                         child: ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: const Color.fromARGB(255, 91, 19, 128),
//                             padding: const EdgeInsets.symmetric(vertical: 18),
//                             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//                           ),
//                           onPressed: controller.TotalFareLoader.value
//                               ? null
//                               : () async {
//                             var storedId = Api().sp.read('id');
//                             int driverId = int.tryParse(storedId.toString()) ?? 0;
//
//                             bool fobDetected = await controller.GetFobStatus(driverId);
//
//                             if (!fobDetected) {
//                               await controller.PostTotalFare(
//                                   baseFare,
//                                   extraDropCharges,
//                                   waitingCharges,
//                                   parkingCharges,
//                                   finalTotalFare,
//                                   bookingId
//                               );
//                             }
//                           },
//                           child: controller.TotalFareLoader.value
//                               ? const CircularProgressIndicator(color: Colors.white)
//                               : const Text("SUBMIT",
//                               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
//                         ),
//                       )),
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
//   Widget _buildTextField({required TextEditingController controller, required String label, required Function(String) onChanged, bool readOnly = false}) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 15),
//       child: TextField(
//         controller: controller,
//         readOnly: readOnly,
//         keyboardType: const TextInputType.numberWithOptions(decimal: true),
//         decoration: InputDecoration(
//           labelText: label,
//           prefixText: "£ ",
//           prefixIconColor: Colors.black,
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: const BorderSide(color: Color.fromARGB(255, 91, 19, 128), width: 2),
//           ),
//         ),
//         onChanged: onChanged,
//       ),
//     );
//   }
//
//   // 🆕 Row style items ke liye helper widget (Journey & Ride Charges list items ke liye)
//   Widget _rowDisplayTile(String label, String value, ThemeData theme, {bool isDiscount = false}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6.0),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             label,
//             style: TextStyle(fontSize: 16, color: theme.hintColor.withOpacity(0.7)),
//           ),
//           Text(
//             value,
//             style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.bold,
//                 color: isDiscount ? Colors.green : theme.hintColor
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// Widget _amountDisplayTile(String title, double amount, ThemeData theme) {
//   return Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       Text(title, style: TextStyle(fontSize: 16, color: theme.hintColor.withOpacity(0.6))),
//       Text(
//         "£${amount.toStringAsFixed(2)}",
//         style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: theme.hintColor),
//       ),
//       const SizedBox(height: 15),
//     ],
//   );
// }
///================================================

import 'package:driver_app_alpha/Component/Network/API.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/FareMeter/ShowAmount/fare_qr_card.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/FareMeter/fare_Controller.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/DriverDeshboard/controller/controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class FareMeterShowAmount extends StatefulWidget {
  const FareMeterShowAmount({Key? key}) : super(key: key);

  @override
  State<FareMeterShowAmount> createState() => _FareMeterShowAmountState();
}

class _FareMeterShowAmountState extends State<FareMeterShowAmount> with WidgetsBindingObserver {
  String bookingId = "";
  double baseFare = 0;
  double parkingCharges = 0;
  double waitingCharges = 0;
  double extraDropCharges = 0;
  double finalTotalFare = 0;

  // 🆕 Naye UI Parameters jo arguments se aayenge
  double journeyCost = 0;
  String waitingTime = "00:00";
  double waitingTax = 0;
  double taxAmount = 0;
  double bookingFee = 0;
  double loyaltyPointsDiscount = 0;

  final TextEditingController parkingController = TextEditingController();
  final TextEditingController waitingController = TextEditingController();
  final TextEditingController extraDropController = TextEditingController();
  final FareController controller = Get.put(FareController());
  late final Deshboard dashboardController;
  WebSocketChannel? _featuresChannel;
  String? selectedPaymentTypeId;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);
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

    Future.delayed(const Duration(milliseconds: 300), () {
      WakelockPlus.enable();
    });

    Future.delayed(const Duration(seconds: 2), () {
      WakelockPlus.enable();
    });

    final args = Get.arguments;
    if (args != null && args is Map) {
      bookingId = args['booking_id']?.toString() ?? "";
      waitingCharges = double.tryParse(args['waitCharge']?.toString() ?? "0") ?? 0.0;
      baseFare = double.tryParse(args['meter_fare']?.toString() ?? "0") ?? 0.0;

      // 🆕 Naye fields ko safe parse karna taake app crash na ho
      journeyCost = double.tryParse(args['journey_cost']?.toString() ?? "0") ?? 0.0;
      waitingTime = args['waiting_time']?.toString() ?? "00:00"; // 👈 Piche se bheja hua actual time ab yahan save ho raha hai
      waitingTax = double.tryParse(args['waiting_tax']?.toString() ?? "0") ?? 0.0;
      taxAmount = double.tryParse(args['tax_amount']?.toString() ?? "0") ?? 0.0;
      bookingFee = double.tryParse(args['booking_fee']?.toString() ?? "0") ?? 0.0;
      loyaltyPointsDiscount = double.tryParse(args['loyalty_discount']?.toString() ?? "0") ?? 0.0;
    }
    controller.activeStripeBookingId = bookingId.isNotEmpty ? bookingId : null;

    parkingController.text = "0";
    waitingController.text = waitingCharges.toStringAsFixed(2);
    extraDropController.text = "0";
    calculateTotalFare();
  }

  @override
  void dispose() {
    _featuresChannel?.sink.close();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      WakelockPlus.enable();
      print("Wakelock Re-enabled on Resume");
    }
  }

  void calculateTotalFare() {
    setState(() {
      // ⚠️ Note: Agar aapko total calculation me tax/booking fee bhi jodna hai to yahan add kar sakte hain
      finalTotalFare = baseFare + parkingCharges + waitingCharges + extraDropCharges;
    });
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
          // Live sync for build cycle
          finalTotalFare = baseFare + parkingCharges + waitingCharges + extraDropCharges;

          return Scaffold(
            backgroundColor: theme.cardColor,
            appBar: AppBar(
              title: const Text("Final Fare Collection"),

              automaticallyImplyLeading: false,
              backgroundColor: const Color.fromARGB(255, 91, 19, 128),
              foregroundColor: Colors.white,
            ),
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      const SizedBox(height: 10),

                      // 🆕 Journey details section
                      _rowDisplayTile("Journey Cost", "£${baseFare.toStringAsFixed(2)}", theme),
                      _rowDisplayTile("Waiting Time", waitingTime, theme), // 👈 Har cheez ab properly dynamic ho chuki hai
                      _rowDisplayTile("Waiting Tax", "£${waitingTax.toStringAsFixed(2)}", theme),
                      _rowDisplayTile("Tax Amount", "£${taxAmount.toStringAsFixed(2)}", theme),

                      const SizedBox(height: 15),
                      const Divider(),
                      const SizedBox(height: 10),

                      // 🆕 2️⃣ Ride Charges Heading & Details
                      Text(
                        "Ride Charges",
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: theme.hintColor),
                      ),
                      const SizedBox(height: 15),
                      _rowDisplayTile("Booking Fee", "£${bookingFee.toStringAsFixed(2)}", theme),
                      _rowDisplayTile("Loyalty Points Discount", "- £${loyaltyPointsDiscount.toStringAsFixed(2)}", theme, isDiscount: true),

                      const SizedBox(height: 15),
                      const Divider(),
                      const SizedBox(height: 10),

                      // 3️⃣ Extra Charges (Input Fields)
                      Text(
                        "Extra Charges",
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: theme.hintColor),
                      ),
                      const SizedBox(height: 15),

                      _buildTextField(
                        controller: parkingController,
                        readOnly: false,
                        label: "Parking Charges",
                        onChanged: (value) {

                          parkingCharges = double.tryParse(value) ?? 0;
                          calculateTotalFare();
                        },
                      ),

                      // Waiting charges view block
                      _buildTextField(
                        controller: waitingController,
                        label: "Waiting Charges",
                        readOnly: true, // Q ke yeh piche se calculate ho kar aya hai
                        onChanged: (value) {},
                      ),

                      _buildTextField(
                        controller: extraDropController,
                        readOnly: false,
                        label: "Extra Drop Charges",
                        onChanged: (value) {
                          extraDropCharges = double.tryParse(value) ?? 0;
                          calculateTotalFare();
                        },
                      ),

                      const SizedBox(height: 30),

                      /// 🔥 FINAL TOTAL COLLECT BOX
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(25),
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 91, 19, 128).withOpacity(0.05),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color.fromARGB(255, 91, 19, 128).withOpacity(0.2)),
                        ),
                        child: Column(
                          children: [
                            const Text("TOTAL TO COLLECT", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                            const SizedBox(height: 10),
                            Text(
                              "£${finalTotalFare.toStringAsFixed(2)}",
                              style: const TextStyle(fontSize: 55, fontWeight: FontWeight.bold, color: Color.fromARGB(255, 91, 19, 128)),
                            ),
                          ],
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

                              if (showSubmitButton)
                                Obx(
                                      () => SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                        const Color.fromARGB(255, 91, 19, 128),
                                        padding: const EdgeInsets.symmetric(vertical: 18),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(15),
                                        ),
                                      ),

                                      onPressed: controller.TotalFareLoader.value
                                          ? null
                                          : () async {
                                        try {
                                          var storedId = Api().sp.read('id');

                                          int driverId =
                                              int.tryParse(storedId.toString()) ?? 0;

                                          print("🔥 Driver ID: $driverId");

                                          final dynamic response =
                                          await controller.GetFobStatus(driverId);

                                          print(
                                            "🔥 GetFobStatus Response: $response",
                                          );

                                          print(
                                            "🔥 GetFobStatus Response Type: ${response.runtimeType}",
                                          );
                                          bool isFob = false;
                                          String? newBookingId;

                                          if (response is Map<String, dynamic>) {
                                            isFob =
                                                response['isFob'] == true;

                                            newBookingId =
                                                response['booking_id']?.toString();
                                          } else if (response is bool) {
                                            isFob = response;
                                            newBookingId = null;

                                            print(
                                              "⚠️ GetFobStatus returned bool: $response",
                                            );
                                          } else if (response == null) {
                                            isFob = false;
                                            newBookingId = null;

                                            print(
                                              "⚠️ GetFobStatus returned null",
                                            );
                                          } else {
                                            print(
                                              "⚠️ Unexpected GetFobStatus response type: "
                                                  "${response.runtimeType}",
                                            );

                                            isFob = false;
                                            newBookingId = null;
                                          }

                                          print(
                                            "🔥 isFob: $isFob",
                                          );

                                          print(
                                            "🔥 newBookingId: $newBookingId",
                                          );

                                          await controller.PostTotalFare(
                                            fare: baseFare,
                                            extraDropC: extraDropCharges,
                                            waitingC: waitingCharges,
                                            parkingC: parkingCharges,
                                            Tfare: finalTotalFare,
                                            jobId: bookingId,
                                            isFob: isFob,
                                            newBookingId: newBookingId,
                                          );
                                        } catch (e, stackTrace) {
                                          print(
                                            "❌ Submit Fare Error: $e",
                                          );

                                          print(
                                            "❌ StackTrace: $stackTrace",
                                          );
                                        }
                                      },

                                      child: controller.TotalFareLoader.value
                                          ? const CircularProgressIndicator(
                                        color: Colors.white,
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
                                ),
                            ],
                          );
                        },
                      )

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

  Widget _buildTextField({required TextEditingController controller, required String label, required Function(String) onChanged, bool readOnly = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        enabled: true,
        // fillColor: readOnly ? Colors.grey.withOpacity(0.1) : null,
        style: TextStyle(
          fontWeight: readOnly ? FontWeight.bold : FontWeight.normal,
          color: Colors.black,
        ),
        decoration: InputDecoration(
          labelText: label,
          prefixText: "£ ",
          prefixIconColor: Colors.black,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color.fromARGB(255, 91, 19, 128), width: 2),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade400, width: 1),
          ),
        ),
        onChanged: onChanged,
      ),
    );
  }

  // Row style items ke liye helper widget
  Widget _rowDisplayTile(String label, String value, ThemeData theme, {bool isDiscount = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 18, color: theme.hintColor.withOpacity(0.7),fontWeight: FontWeight.bold),
          ),
          Text(
            value,
            style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: isDiscount ? Colors.green : theme.hintColor
            ),
          ),
        ],
      ),
    );
  }
}
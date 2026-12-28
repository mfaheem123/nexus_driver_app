// // ignore_for_file: non_constant_identifier_names, use_build_context_synchronously
//
// import 'dart:async';
// import 'package:driver_app_alpha/Component/textStyle.dart';
// import 'package:driver_app_alpha/Routes/app_pages.dart';
// import 'package:get/get.dart';
// import 'package:flutter/material.dart';
//
// import '../DriverDeshboard/controller/controller.dart';
//
// class BreakScreen extends StatefulWidget {
//   const BreakScreen({super.key});
//
//   @override
//   State<BreakScreen> createState() => _BreakScreenState();
// }
//
// class _BreakScreenState extends State<BreakScreen> {
//
//
//
//   final deshboardController = Get.put(Deshboard());
//
//   bool _isCountdownRunning = false;
//   bool isLoading = true;
//
//
//
//   int breaktimeRemaining = 0;
//   int initialBreakTime = 0;
//
//   @override
//   void initState() {
//     super.initState();
//     getBreakTimeFromApi();
//   }
//
//   Future<void> getBreakTimeFromApi() async {
//     await deshboardController.GetDriverFeature();
//
//     String? breakTimerString;
//
//     if (deshboardController.getDriverFeatureModel?.appFeatures?.isNotEmpty ?? false) {
//       breakTimerString = deshboardController
//           .getDriverFeatureModel!
//           .appFeatures!
//           .first
//           .features
//           ?.breakTimer;
//     }
//
//     // 👇 agar backend minutes bhej raha hai to *60
//     int breakSeconds =
//         (int.tryParse(breakTimerString ?? "0") ?? 0) * 60;
//
//     setState(() {
//       breaktimeRemaining = breakSeconds;
//       initialBreakTime = breakSeconds;
//       _isCountdownRunning = true;
//       isLoading = false;
//     });
//
//     startBreakTime();
//   // }
//
//   void startBreakTime() {
//     deshboardController.countdownTimer =
//         Timer.periodic(const Duration(seconds: 1), (timer) {
//           if (breaktimeRemaining > 0 && _isCountdownRunning) {
//             setState(() {
//               breaktimeRemaining -= 1;
//             });
//           } else {
//             deshboardController.countdownTimer?.cancel();
//             Get.offAllNamed(Routes.driverDashboard);
//           }
//         });
//   }
//
//   @override
//   void dispose() {
//     deshboardController.countdownTimer?.cancel();
//     super.dispose();
//   }
//
//   String formatTime(int seconds) {
//     int minutes = seconds ~/ 60;
//     int remainingSeconds = seconds % 60;
//     return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     double progress = initialBreakTime > 0
//         ? breaktimeRemaining / initialBreakTime
//         : 0;
//
//     return Scaffold(
//       backgroundColor: Colors.grey[900],
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Text(
//               'Break Time Remaining',
//               style: TextStyle(
//                 fontSize: 24,
//                 color: Colors.white,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             const SizedBox(height: 20),
//             Stack(
//               alignment: Alignment.center,
//               children: [
//                 SizedBox(
//                   width: 150,
//                   height: 150,
//                   child: CircularProgressIndicator(
//                     value: _isCountdownRunning ? progress : 0,
//                     strokeWidth: 8,
//                     backgroundColor: Colors.grey,
//                     valueColor: const AlwaysStoppedAnimation<Color>(
//                       Colors.white,
//                     ),
//                   ),
//                 ),
//                 Text(
//                   formatTime(breaktimeRemaining),
//                   style: const TextStyle(
//                     fontSize: 36,
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 30),
//             ElevatedButton(
//               onPressed: () {
//                // countdownTimer?.cancel(); // 👈 button dabate hi timer stop
//                // Get.offAllNamed(Routes.driverDashboard);
//                 deshboardController.endBreakApi();
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color.fromARGB(255, 91, 19, 128),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(30),
//                 ),
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 100,
//                   vertical: 15,
//                 ),
//               ),
//               child: Text(
//                 'End Break',
//                 style: gilroyMedium(color: Colors.white, fontSize: 25),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }}
// ignore_for_file: non_constant_identifier_names, use_build_context_synchronously

import 'dart:async';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:driver_app_alpha/Component/textStyle.dart';
import 'package:driver_app_alpha/Routes/app_pages.dart';
import '../DriverDeshboard/controller/controller.dart';

class BreakScreen extends StatefulWidget {
  const BreakScreen({super.key});

  @override
  State<BreakScreen> createState() => _BreakScreenState();
}

class _BreakScreenState extends State<BreakScreen> {
  final deshboardController = Get.put(Deshboard());

  bool _isCountdownRunning = false;
  bool isLoading = true;

  int breaktimeRemaining = 0;
  int initialBreakTime = 0;

  @override
  void initState() {
    super.initState();
    getBreakTimeFromApi();
  }

  Future<void> getBreakTimeFromApi() async {
    await deshboardController.GetDriverFeature();

    String? breakTimerString;

    if (deshboardController.getDriverFeatureModel?.appFeatures?.isNotEmpty ?? false) {
      breakTimerString = deshboardController
          .getDriverFeatureModel!
          .appFeatures!
          .first
          .features
          ?.breakTimer;
    }

    int breakSeconds = (int.tryParse(breakTimerString ?? "0") ?? 0) * 60;

    setState(() {
      breaktimeRemaining = breakSeconds;
      initialBreakTime = breakSeconds;
      _isCountdownRunning = true;
      isLoading = false;
    });

    startBreakTime();
  } // <--- FIX: Is bracket ko yahan hona chahiye tha

  bool _isEndingBreak = false;

  Future<void> _handleEndBreak() async {
    if (_isEndingBreak) return;
    _isEndingBreak = true;
    _isCountdownRunning = false;
    deshboardController.countdownTimer?.cancel();

    print("☕ _handleEndBreak: Countdown finished / End Break triggered -> Calling endBreakApi()");
    try {
      await deshboardController.endBreakApi();
    } catch (e) {
      print("❌ Error calling endBreakApi: $e");
    } finally {
      if (mounted && (Get.currentRoute == Routes.BreakScreen || Get.currentRoute == '/BreakScreen')) {
        Get.offAllNamed(Routes.driverDashboard);
      }
    }
  }

  void startBreakTime() {
    // 1. Pehle check karein ke time 0 to nahi hai
    if (breaktimeRemaining <= 0) {
      print("Break time is already 0, ending break via endBreakApi.");
      _handleEndBreak();
      return; // Timer start hi mat karo agar time 0 hai
    }

    deshboardController.countdownTimer?.cancel();

    deshboardController.countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (breaktimeRemaining > 0 && _isCountdownRunning) {
        if (mounted) {
          setState(() {
            breaktimeRemaining -= 1;
          });
        }
      } else {
        // Jab time sach mein khatam ho jaye tab endBreakApi hit karein
        timer.cancel();
        _handleEndBreak();
      }
    });
  }

  @override
  void dispose() {
    // Screen band hote hi timer cancel karna zaroori hai
    _isCountdownRunning = false;
    deshboardController.countdownTimer?.cancel();
    super.dispose();
  }

  String formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    double progress = initialBreakTime > 0 ? breaktimeRemaining / initialBreakTime : 0;

    return Scaffold(
      backgroundColor: Colors.grey[900],
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Break Time Remaining',
              style: TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 150,
                  height: 150, 
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 8,
                    backgroundColor: Colors.grey,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                Text(
                  formatTime(breaktimeRemaining),
                  style: const TextStyle(fontSize: 36, color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                _handleEndBreak();
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 91, 19, 128),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 15),
              ),
              child: Text(
                'End Break',
                style: gilroyMedium(color: Colors.white, fontSize: 25),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
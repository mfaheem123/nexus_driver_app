// import 'dart:async';
// import 'package:audioplayers/audioplayers.dart';
// import 'package:driver_app_alpha/View/Deshboard/notificationController.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:driver_app_alpha/Routes/app_pages.dart';
// import 'package:wakelock_plus/wakelock_plus.dart';
//
// import 'package:driver_app_alpha/Component/preload_navigation.dart';
import '../../Component/Network/API.dart';
//
// class JobAlertScreenn extends StatefulWidget {
//   const JobAlertScreenn({Key? key}) : super(key: key);
//
//   @override
//   State<JobAlertScreenn> createState() => _JobAlertScreennState();
// }
//
// class _JobAlertScreennState extends State<JobAlertScreenn>  {
//   late final String bookingId;
//
//   final Notificationcontroller controller =
//   Get.put(Notificationcontroller());
//
//   final AudioPlayer _audioPlayer = AudioPlayer();
//
//   int _secondsRemaining = 60;
//   Timer? _timer;
//   bool _isSoundStarted = false; // ✅ ADD THIS
//   // @override
//   // void initState() {
//   //   super.initState();
//   //
//   //   /// ✅ SAFE ARGUMENT HANDLING (NO CRASH EVER)
//   //   final args = Get.arguments;
//   //
//   //   if (args is Map) {
//   //     bookingId = args['booking_id']?.toString() ?? '';
//   //   } else {
//   //     bookingId = args?.toString() ?? '';
//   //   }
//   //
//   //   /// API CALLS
//   //   controller.GetCheckModel(bookingId);
//   //   if (bookingId.isNotEmpty) {
//   //     controller.GetJobBYNotification(bookingId);
//   //   }
//   //
//   //   _startSound();
//   //   _startCountdown();
//   // }
//
//
//   @override
//   void initState() {
//     super.initState();
//
//     WakelockPlus.enable(); // Screen ON
//
//
//     /// ✅ SAFE ARGUMENT HANDLING
//     final args = Get.arguments;
//     if (args is Map) {
//       bookingId = args['booking_id']?.toString() ?? '';
//     } else {
//       bookingId = args?.toString() ?? '';
//     }
//     // _startSound();
//     // _startCountdown();
//
//
//     /// 👇 Heavy work delay pe shift
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _loadData();
//     });
//   }
//
//   /// 👇 Separate function for heavy work
//   void _loadData() async {
//     if (bookingId.isEmpty) return;
//
//     /// short delay to ensure UI renders
//     await Future.delayed(Duration(milliseconds: 200));
//
//     /// Parallel API calls (non-blocking)
//     await Future.wait([
//       controller.GetCheckModel(bookingId),
//       controller.GetJobBYNotification(bookingId),
//     ] as Iterable<Future<dynamic>>);
//
//     /// Start sound and countdown after API done
//     // _startSound();
//     // _startCountdown();
//   }
//   /// 🔊 SOUND LOOP
//   void _startSound() async {
//     await _audioPlayer.setReleaseMode(ReleaseMode.loop);
//     await _audioPlayer.play(
//       AssetSource('alert.mp3'),
//       volume: 1.0,
//     );
//   }
//
//   // /// ⏱️ COUNTDOWN
//   // void _startCountdown() {
//   //   _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
//   //     if (_secondsRemaining > 0) {
//   //       setState(() => _secondsRemaining--);
//   //     } else {
//   //       timer.cancel();
//   //       _audioPlayer.stop();
//   //       Get.offAllNamed(Routes.driverDashboard);
//   //     }
//   //   });
//   // }
//   /// ⏱️ COUNTDOWN
//   void _startCountdown() {
//     _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       if (_secondsRemaining > 0) {
//         setState(() => _secondsRemaining--);
//       } else {
//         timer.cancel();
//         _audioPlayer.stop();
//
//         // ✅ New Logic: Check if status is 'fob'
//         final booking = controller.getNotificationJobModelById?.booking;
//
//         if (booking?.bookingStatus?.bookingStatus == 'fob') {
//           // Agar 'fob' hai toh kuch mat karo, screen yahin ruki rahegi
//           print("Timer finished: FOB status detected, staying on screen.");
//         } else {
//           // Werna purana kaam: Dashboard par wapas bhej do
//           Get.offAllNamed(Routes.driverDashboard);
//         }
//       }
//     });
//   }
//
//   void _stopEverything() {
//
//     _timer?.cancel();
//     _audioPlayer.stop();
//   }
//
//   @override
//   void dispose() {
//     _stopEverything();
//     _audioPlayer.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         return false;
//       },
//       child:
//
//
//
//
//       GetBuilder<Notificationcontroller>(
//         builder: (_controller) {
//           /// 🔴 checkModel loading
//           ///
//           ///
//
//           if(Api().sp.read('session_status')== "logged_out"){
//             return  Scaffold(
//
//               body: Center(child: GestureDetector(
//                   onTap: (){
//                     Get.offAllNamed(Routes.SelectCompany);
//                     // Get.back();
//                   },
//
//                   child:Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(20),
//                       gradient: const LinearGradient(
//                         colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)], // green gradient
//                         begin: Alignment.topLeft,
//                         end: Alignment.bottomRight,
//                       ),
//
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.2),
//                           blurRadius: 10,
//                           offset: const Offset(0, 5),
//                         ),
//                       ],
//                     ),
//
//                     child: const Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Icon(
//                           Icons.login,
//                           color: Colors.white,
//                           size: 30,
//                         ),
//
//                         SizedBox(width: 12),
//
//                         Text(
//                           "Please Login",
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 22,
//                             fontWeight: FontWeight.bold,
//                             letterSpacing: 1,
//                           ),
//                         ),
//                       ],
//                     ),
//                   )
//
//                 //Container(
//                 //   padding: EdgeInsets.all(10),
//                 //   decoration: BoxDecoration(
//                 //     borderRadius: BorderRadius.all(Radius.circular(15)),
//                 //     color: Colors.grey
//                 //   ),
//                 //   child: Text("Please logIn ",
//                 //     style: TextStyle(
//                 //       fontSize: 35,
//                 //       fontWeight: FontWeight.w800,
//                 //     ),),
//                 // ),
//               )),
//             );
//           }
//
//           if (_controller.checkModel == null) {
//             return const Scaffold(
//               body: Center(child: CircularProgressIndicator()),
//             );
//           }
//
//           /// ❌ JOB RECOVERED
//           // if (_controller.checkModel!.bookingStatus == false) {
//           //   _stopEverything();
//           //
//           //   return Scaffold(
//           //     body: Center(
//           //       child: Column(
//           //         mainAxisAlignment: MainAxisAlignment.center,
//           //         children: [
//           //           const Text(
//           //             "JOB RECOVERED",
//           //             style: TextStyle(
//           //               fontSize: 35,
//           //               fontWeight: FontWeight.w800,
//           //             ),
//           //           ),
//           //           ElevatedButton.icon(
//           //             onPressed: () {
//           //               Get.offAllNamed(Routes.driverDashboard);
//           //             },
//           //             style: ElevatedButton.styleFrom(
//           //               backgroundColor:  HexColor('#568805'),
//           //               padding:  EdgeInsets.symmetric(vertical: 20),
//           //               shape: RoundedRectangleBorder(
//           //                 borderRadius: BorderRadius.circular(12),
//           //               ),
//           //             ),
//           //             icon: const Icon(Icons.check, color: Colors.white),
//           //             label: const Text(
//           //               "Go to Dashboard   ",
//           //               style: TextStyle(fontSize: 20, color: Colors.white),
//           //             ),
//           //           ),
//           //         ],
//           //       ),
//           //     ),
//           //   );
//           // }
//
//           if (_controller.checkModel!.bookingStatusId == 15||_controller.checkModel!.bookingStatusId == 3||_controller.checkModel!.bookingStatusId == 6||_controller.checkModel!.bookingStatusId == 10||_controller.checkModel!.bookingStatusId == 11) {
//             _stopEverything();
//
//             return Scaffold(
//               body: Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const Text(
//                       "Responded",
//                       style: TextStyle(
//                         fontSize: 35,
//                         fontWeight: FontWeight.w800,
//                       ),
//                     ),
//                     ElevatedButton.icon(
//                       onPressed: () {
//                         Get.offAllNamed(Routes.driverDashboard);
//
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor:  HexColor('#568805'),
//                         padding:  EdgeInsets.symmetric(vertical: 20),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                       ),
//                       icon: const Icon(Icons.check, color: Colors.white),
//                       label: const Text(
//                         "Go to Dashboard   ",
//                         style: TextStyle(fontSize: 20, color: Colors.white),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           }
//
//           if (_controller.checkModel!.bookingStatusId == 5) {
//             _stopEverything();
//
//             return Scaffold(
//               body: Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const Text(
//                       "Recovered",
//                       style: TextStyle(
//                         fontSize: 35,
//                         fontWeight: FontWeight.w800,
//                       ),
//                     ),
//
//                     ElevatedButton.icon(
//                       onPressed: () {
//                         Get.offAllNamed(Routes.driverDashboard);
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor:  HexColor('#568805'),
//                         padding:  EdgeInsets.symmetric(vertical: 20),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                       ),
//                       icon: const Icon(Icons.check, color: Colors.white),
//                       label: const Text(
//                         "Go to Dashboard   ",
//                         style: TextStyle(fontSize: 20, color: Colors.white),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           }
//
//           final response = _controller.getNotificationJobModelById;
//           final booking = response?.booking;
//
//           /// 🔴 booking loading
//           if (booking == null) {
//             return const Scaffold(
//               body: Center(child: CircularProgressIndicator()),
//             );
//           }
//
//           /// ✅ SOUND ONLY WHEN DATA READY
//           if (!_isSoundStarted) {
//             _isSoundStarted = true;
//             _startSound();
//             _startCountdown();
//           }
//
//           return Scaffold(
//             backgroundColor: HexColor('#A0A0A0'),
//             body: Column(
//               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//               children: [
//                 /// COUNTDOWN UI
//
//                 SizedBox(
//                   height: MediaQuery.of(context).size.height * 0.3,
//                   child: booking.bookingStatus!.bookingStatus=="fob"?
//                   Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//
//                       Text(
//                         _secondsRemaining.toString(),
//                         style: const TextStyle(
//                           fontSize: 80,
//                           fontWeight: FontWeight.w800,
//                         ),
//                       ),
//                       const Text(
//                         "seconds",
//                         style: TextStyle(
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),SizedBox(height: 10,),
//                       Text(
//                         "Follow On Job",
//                         style: const TextStyle(
//                           fontSize: 30,
//                           fontWeight: FontWeight.w800,
//                           color: Colors.black
//                         ),
//                       ),
//                     ],
//                   ):
//                   Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//
//                       Text(
//                         _secondsRemaining.toString(),
//                         style: const TextStyle(
//                           fontSize: 80,
//                           fontWeight: FontWeight.w800,
//                         ),
//                       ),
//                       const Text(
//                         "seconds",
//                         style: TextStyle(
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 /// RIDE DETAILS
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 16),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//
//                       _DetailRow(
//
//                         icon: Icons.calendar_today,
//                         label: "Date & Time:",
//                         value: "${booking.pickupDate != null ? booking.pickupDate.toString().split(' ')[0] : ''}  ${booking.pickupTime ?? ''}",
//
//                       ),
//                       const SizedBox(height: 10),
//                       _DetailRow(
//                         icon: Icons.route,
//                         label: "Journey Type:",
//                         value: booking.journeyType?.journeyType ?? "",
//                       ),
//
//                       const SizedBox(height: 10),
//
//                       _DetailRow(
//                         icon: Icons.location_on,
//                         label: "Pickup:",
//                         value: booking.pickup ?? '',
//                       ),
//
//                       const SizedBox(height: 8),
//
//                       booking.flightNumber!=null?_DetailRow(
//                         icon: Icons.numbers,
//                         label: "FlightNumber:",
//                         value: booking.flightNumber ?? '',
//                       ):SizedBox.shrink(),
//
//                       booking.arrivingFrom!=null?_DetailRow(
//                         icon: Icons.share_arrival_time,
//                         label: "Arrival Time:",
//                         value: booking.arrivingFrom ?? '',
//                       ):SizedBox.shrink(),
//
//                       const SizedBox(height: 8),
//
//
//                       /// VIA POINTS
//                       if (booking.viapoints != null &&
//                           booking.viapoints!.isNotEmpty)
//                         for (int i = 0; i < booking.viapoints!.length; i++) ...[
//                           _DetailRow(
//                             icon: Icons.alt_route,
//                             label: "Via ${i + 1}:",
//                             value: booking.viapoints![i].viapoint ?? '',
//                           ),
//                           const SizedBox(height: 6),
//                         ],
//
//                       _DetailRow(
//                         icon: Icons.location_on_outlined,
//                         label: "Dropoff:",
//                         value: booking.dropoff ?? '',
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 /// BUTTONS
//                 Padding(
//                   padding: const EdgeInsets.all(16),
//                   child: Row(
//                     children: [
//                       /// ACCEPT
//                       Expanded(
//                         child: ElevatedButton.icon(
//                           onPressed: () {
//
// if(booking.bookingStatus!.bookingStatus=="fob")
//
// {
//
//   _controller.JobAcceptRejectfoolowon(15, bookingId,booking.fareMeter);
//
// }
//
// else
//
// {
//   _stopEverything();
//   _controller.JobAcceptReject(15, bookingId,booking.fareMeter);
// }
//                             // _stopEverything();
//                             // _controller.JobAcceptReject(15, bookingId,booking.fareMeter);
//                           },
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: HexColor('#568805'),
//                             padding: const EdgeInsets.symmetric(vertical: 20),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                           ),
//                           icon: const Icon(Icons.check, color: Colors.white),
//                           label: const Text(
//                             "Accept",
//                             style: TextStyle(fontSize: 20, color: Colors.white),
//                           ),
//                         ),
//                       ),
//
//                       const SizedBox(width: 12),
//
//                       /// REJECT
//                       Expanded(
//                         child: ElevatedButton.icon(
//                           onPressed: () {
//                             if(booking.bookingStatus!.bookingStatus=="fob")
//
//                             {
//
//                               _controller.JobAcceptRejectfoolowon(5, bookingId,booking.fareMeter);
//
//                             }
//
//                             else{
//                             _stopEverything();
//                             _controller.JobAcceptReject(5, bookingId,booking.fareMeter);}
//                           },
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: HexColor('#880606'),
//                             padding: const EdgeInsets.symmetric(vertical: 20),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                           ),
//                           icon: const Icon(Icons.close, color: Colors.white),
//                           label: const Text(
//                             "Reject",
//                             style: TextStyle(fontSize: 20, color: Colors.white),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
//
// /// DETAIL ROW
// class _DetailRow extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   final String value;
//
//   const _DetailRow({
//     required this.icon,
//     required this.label,
//     required this.value,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Icon(icon, size: 22),
//         const SizedBox(width: 10),
//         Expanded(
//           child: RichText(
//             text: TextSpan(
//               style: const TextStyle(fontSize: 16, color: Colors.black),
//               children: [
//                 TextSpan(
//                   text: "$label ",
//                   style: const TextStyle(
//                     fontWeight: FontWeight.w600,
//                     fontSize: 18,
//                   ),
//                 ),
//                 TextSpan(
//                   text: value,
//                   style: const TextStyle(fontWeight: FontWeight.bold),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
//
// /// HEX COLOR
// class HexColor extends Color {
//   HexColor(String hex) : super(_fromHex(hex));
//
//   static int _fromHex(String hex) {
//     hex = hex.replaceAll('#', '');
//     if (hex.length == 6) hex = 'FF$hex';
//     return int.parse(hex, radix: 16);
//   }
// }
import 'dart:async';
import 'dart:convert';
import 'package:audioplayers/audioplayers.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/DriverDeshboard/controller/controller.dart';
import 'package:driver_app_alpha/View/Deshboard/notificationController.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:driver_app_alpha/Routes/app_pages.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:driver_app_alpha/Component/preload_navigation.dart';
import '../../Component/Network/API.dart';

class JobAlertScreenn extends StatefulWidget {
  const JobAlertScreenn({Key? key}) : super(key: key);

  @override
  State<JobAlertScreenn> createState() => _JobAlertScreennState();
}

class _JobAlertScreennState extends State<JobAlertScreenn>  {
  late final String bookingId;

  final Notificationcontroller controller =
  Get.put(Notificationcontroller());

  final AudioPlayer _audioPlayer = AudioPlayer();

  int _secondsRemaining = 60;
  Timer? _timer;
  bool _isSoundStarted = false; // ✅ ADD THIS
  // @override
  // void initState() {
  //   super.initState();
  //
  //   /// ✅ SAFE ARGUMENT HANDLING (NO CRASH EVER)
  //   final args = Get.arguments;
  //
  //   if (args is Map) {
  //     bookingId = args['booking_id']?.toString() ?? '';
  //   } else {
  //     bookingId = args?.toString() ?? '';
  //   }
  //
  //   /// API CALLS
  //   controller.GetCheckModel(bookingId);
  //   if (bookingId.isNotEmpty) {
  //     controller.GetJobBYNotification(bookingId);
  //   }
  //
  //   _startSound();
  //   _startCountdown();
  // }
  final Deshboard deshboardController = Get.isRegistered<Deshboard>()
      ? Get.find<Deshboard>()
      : Get.put(Deshboard());
  WebSocketChannel? _channel;
  bool _hideDecline = false;
  @override
  void initState() {
    super.initState();
    _loadInitialFeaturesAndInitSocket();
    WakelockPlus.enable(); // Screen ON


    /// ✅ SAFE ARGUMENT HANDLING
    final args = Get.arguments;
    if (args is Map) {
      bookingId = args['booking_id']?.toString() ?? '';
    } else {
      bookingId = args?.toString() ?? '';
    }
    // _startSound();
    // _startCountdown();


    /// 👇 Heavy work delay pe shift
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadInitialFeaturesAndInitSocket() async {
    _applyFeaturesFromApi();
    await deshboardController.GetDriverFeature();
    _applyFeaturesFromApi();
    _initFeaturesWebSocket();
  }

  void _applyFeaturesFromApi() {
    final f = deshboardController.currentFeatures;
    if (f != null && f.hideDecline != null && mounted) {
      setState(() {
        _hideDecline = f.hideDecline == true;
      });
    }
  }
  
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
          if (data != null && data['hide_decline'] != null && mounted) {
            setState(() {
              _hideDecline = data['hide_decline'] == true;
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
  /// 👇 Separate function for heavy work
  void _loadData() async {
    if (bookingId.isEmpty) return;

    /// short delay to ensure UI renders
    await Future.delayed(Duration(milliseconds: 200));

    /// Parallel API calls (non-blocking)
    await Future.wait<dynamic>([
      controller.GetCheckModel(bookingId),
      controller.GetJobBYNotification(bookingId),
    ]);

    /// Start sound and countdown after API done
    // _startSound();
    // _startCountdown();
  }
  /// 🔊 SOUND LOOP
  void _startSound() async {
    await _audioPlayer.setReleaseMode(ReleaseMode.loop);
    await _audioPlayer.play(
      AssetSource('alert.mp3'),
      volume: 1.0,
    );
  }

  // /// ⏱️ COUNTDOWN
  // void _startCountdown() {
  //   _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
  //     if (_secondsRemaining > 0) {
  //       setState(() => _secondsRemaining--);
  //     } else {
  //       timer.cancel();
  //       _audioPlayer.stop();
  //       Get.offAllNamed(Routes.driverDashboard);
  //     }
  //   });
  // }
  /// ⏱️ COUNTDOWN
  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        timer.cancel();
        _audioPlayer.stop();

        // ✅ New Logic: Check if status is 'fob'
        final booking = controller.getNotificationJobModelById?.booking;

        if (booking?.bookingStatus?.bookingStatus == 'fob') {
          // Agar 'fob' hai toh kuch mat karo, screen yahin ruki rahegi
          print("Timer finished: FOB status detected, staying on screen.");
        } else {
          controller.JobMissied(4, bookingId,booking?.fareMeter);

          // Werna purana kaam: Dashboard par wapas bhej do

        }
      }
    });
  }

  void _stopEverything() {

    _timer?.cancel();
    _audioPlayer.stop();
  }

  @override
  void dispose() {
    _stopEverything();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return false;
      },
      child:




      GetBuilder<Notificationcontroller>(
        builder: (_controller) {
          /// 🔴 checkModel loading
          ///
          ///

          if(Api().sp.read('session_status')== "logged_out"){
            return  Scaffold(

              body: Center(child: GestureDetector(
                  onTap: (){
                    Get.offAllNamed(Routes.SelectCompany);
                    // Get.back();
                  },

                  child:Container(
                    padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)], // green gradient
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),

                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),

                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.login,
                          color: Colors.white,
                          size: 30,
                        ),

                        SizedBox(width: 12),

                        Text(
                          "Please Login",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  )

                //Container(
                //   padding: EdgeInsets.all(10),
                //   decoration: BoxDecoration(
                //     borderRadius: BorderRadius.all(Radius.circular(15)),
                //     color: Colors.grey
                //   ),
                //   child: Text("Please logIn ",
                //     style: TextStyle(
                //       fontSize: 35,
                //       fontWeight: FontWeight.w800,
                //     ),),
                // ),
              )),
            );
          }

          if (_controller.checkModel == null) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          /// ❌ JOB RECOVERED
          // if (_controller.checkModel!.bookingStatus == false) {
          //   _stopEverything();
          //
          //   return Scaffold(
          //     body: Center(
          //       child: Column(
          //         mainAxisAlignment: MainAxisAlignment.center,
          //         children: [
          //           const Text(
          //             "JOB RECOVERED",
          //             style: TextStyle(
          //               fontSize: 35,
          //               fontWeight: FontWeight.w800,
          //             ),
          //           ),
          //           ElevatedButton.icon(
          //             onPressed: () {
          //               Get.offAllNamed(Routes.driverDashboard);
          //             },
          //             style: ElevatedButton.styleFrom(
          //               backgroundColor:  HexColor('#568805'),
          //               padding:  EdgeInsets.symmetric(vertical: 20),
          //               shape: RoundedRectangleBorder(
          //                 borderRadius: BorderRadius.circular(12),
          //               ),
          //             ),
          //             icon: const Icon(Icons.check, color: Colors.white),
          //             label: const Text(
          //               "Go to Dashboard   ",
          //               style: TextStyle(fontSize: 20, color: Colors.white),
          //             ),
          //           ),
          //         ],
          //       ),
          //     ),
          //   );
          // }

          if (_controller.checkModel!.bookingStatusId == 15||_controller.checkModel!.bookingStatusId == 3||_controller.checkModel!.bookingStatusId == 6||_controller.checkModel!.bookingStatusId == 10||_controller.checkModel!.bookingStatusId == 11) {
            _stopEverything();

            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Responded",
                      style: TextStyle(
                        fontSize: 35,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {

                        Get.offAllNamed(Routes.driverDashboard);

                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor:  HexColor('#568805'),
                        padding:  EdgeInsets.symmetric(vertical: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.check, color: Colors.white),
                      label: const Text(
                        "Go to Dashboard   ",
                        style: TextStyle(fontSize: 20, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (_controller.checkModel!.bookingStatusId == 5) {
            _stopEverything();

            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Recovered",
                      style: TextStyle(
                        fontSize: 35,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    ElevatedButton.icon(
                      onPressed: () {
                        Get.offAllNamed(Routes.driverDashboard);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor:  HexColor('#568805'),
                        padding:  EdgeInsets.symmetric(vertical: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.check, color: Colors.white),
                      label: const Text(
                        "Go to Dashboard   ",
                        style: TextStyle(fontSize: 20, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final response = _controller.getNotificationJobModelById;
          final booking = response?.booking;

          /// 🔴 booking loading
          if (booking == null) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          /// ✅ SOUND ONLY WHEN DATA READY
          if (!_isSoundStarted) {
            _isSoundStarted = true;
            _startSound();
            _startCountdown();
          }

          return booking.driver==null?Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Recovered",
                    style: TextStyle(
                      fontSize: 35,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  ElevatedButton.icon(
                    onPressed: () {
                      Get.offAllNamed(Routes.driverDashboard);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor:  HexColor('#568805'),
                      padding:  EdgeInsets.symmetric(vertical: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.check, color: Colors.white),
                    label: const Text(
                      "Go to Dashboard   ",
                      style: TextStyle(fontSize: 20, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ):Scaffold(
            backgroundColor: HexColor('#A0A0A0'),
            body: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                /// COUNTDOWN UI

                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.3,
                  child: booking.bookingStatus!.bookingStatus=="fob"?
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [

                      Text(
                        _secondsRemaining.toString(),
                        style: const TextStyle(
                          fontSize: 80,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Text(
                        "seconds",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),SizedBox(height: 10,),
                      Text(
                        "Follow On Job",
                        style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: Colors.black
                        ),
                      )
                    ],
                  ): booking.bookingStatus!.bookingStatus=="future"?
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [

                      Text(
                        _secondsRemaining.toString(),
                        style: const TextStyle(
                          fontSize: 80,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Text(
                        "seconds",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),SizedBox(height: 10,),
                      Text(
                        "FUTURE JOB",
                        style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: Colors.black
                        ),
                      )
                    ],
                  ):  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [

                      Text(
                        _secondsRemaining.toString(),
                        style: const TextStyle(
                          fontSize: 80,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Text(
                        "seconds",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                /// RIDE DETAILS
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      _DetailRow(

                        icon: Icons.calendar_today,
                        label: "Date & Time:",
                        value: "${booking.pickupDate != null ? booking.pickupDate.toString().split(' ')[0] : ''}  ${booking.pickupTime ?? ''}",

                      ),
                      const SizedBox(height: 10),
                      _DetailRow(
                        icon: Icons.route,
                        label: "Journey Type:",
                        value: booking.journeyType?.journeyType!.toUpperCase() ?? "",
                      ),

                      const SizedBox(height: 10),

                      _DetailRow(
                        icon: Icons.location_on,
                        label: "Pickup:",
                        value: booking.pickup ?? '',
                      ),

                      const SizedBox(height: 8),

                      booking.flightNumber!=null?_DetailRow(
                        icon: Icons.numbers,
                        label: "FlightNumber:",
                        value: booking.flightNumber ?? '',
                      ):SizedBox.shrink(),

                      booking.arrivingFrom!=null?_DetailRow(
                        icon: Icons.share_arrival_time,
                        label: "Arrival Time:",
                        value: booking.arrivingFrom ?? '',
                      ):SizedBox.shrink(),

                      const SizedBox(height: 8),


                      /// VIA POINTS
                      if (booking.viapoints != null &&
                          booking.viapoints!.isNotEmpty)
                        for (int i = 0; i < booking.viapoints!.length; i++) ...[
                          _DetailRow(
                            icon: Icons.alt_route,
                            label: "Via ${i + 1}:",
                            value: booking.viapoints![i].viapoint ?? '',
                          ),
                          const SizedBox(height: 6),
                        ],

                      _DetailRow(
                        icon: Icons.location_on_outlined,
                        label: "Dropoff:",
                        value: booking.dropoff ?? '',
                      ),
                    ],
                  ),
                ),

                /// BUTTONS
                booking.bookingStatus!.bookingStatus == "fob"
                    ? Padding(
                        padding: const EdgeInsets.all(16),
                        child: Obx(() {
                          final bool isBusy =
                              _controller.JobAcceptRejectLoader.value;
                          final bool isAccepting = isBusy &&
                              _controller.activeAction.value == 'accept';
                          final bool isRejecting = isBusy &&
                              _controller.activeAction.value == 'reject';
                          return Row(
                            children: [
                              /// ACCEPT
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: isBusy
                                      ? null
                                      : () {
                                          _controller.JobAcceptRejectfoolowon(
                                            15,
                                            bookingId,
                                            booking.fareMeter,
                                          );
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: HexColor('#568805'),
                                    disabledBackgroundColor:
                                        HexColor('#568805'),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 20),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  icon: isAccepting
                                      ? const ButtonLoadingSpinner(size: 20)
                                      : const Icon(Icons.check,
                                          color: Colors.white),
                                  label: Text(
                                    isAccepting ? "Loading..." : "Accept",
                                    style: const TextStyle(
                                        fontSize: 20, color: Colors.white),
                                  ),
                                ),
                              ),

                              const SizedBox(width: 12),

                              /// REJECT
                              if (!_hideDecline)
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: isBusy
                                        ? null
                                        : () {
                                            _controller.JobAcceptRejectfoolowon(
                                              5,
                                              bookingId,
                                              booking.fareMeter,
                                            );
                                          },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: HexColor('#880606'),
                                      disabledBackgroundColor:
                                          HexColor('#880606'),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 20),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    icon: isRejecting
                                        ? const ButtonLoadingSpinner(size: 20)
                                        : const Icon(Icons.close,
                                            color: Colors.white),
                                    label: Text(
                                      isRejecting ? "Loading..." : "Reject",
                                      style: const TextStyle(
                                          fontSize: 20, color: Colors.white),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        }),
                      )
                    : Padding(
                        padding: const EdgeInsets.all(16),
                        child: Obx(() {
                          final bool isBusy =
                              _controller.JobAcceptRejectLoader.value;
                          final bool isAccepting = isBusy &&
                              _controller.activeAction.value == 'accept';
                          final bool isRejecting = isBusy &&
                              _controller.activeAction.value == 'reject';
                          return Row(
                            children: [
                              /// ACCEPT
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: isBusy
                                      ? null
                                      : () {
                                          if (booking.bookingStatus!
                                                  .bookingStatus ==
                                              "future") {
                                            _controller.JobFuture(
                                              15,
                                              bookingId,
                                              booking.fareMeter,
                                            );
                                          } else {
                                            _controller.JobAcceptReject(
                                              15,
                                              bookingId,
                                              booking.fareMeter,
                                            );
                                          }
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: HexColor('#568805'),
                                    disabledBackgroundColor:
                                        HexColor('#568805'),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 20),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  icon: isAccepting
                                      ? const ButtonLoadingSpinner(size: 20)
                                      : const Icon(Icons.check,
                                          color: Colors.white),
                                  label: Text(
                                    isAccepting ? "Loading..." : "Accept",
                                    style: const TextStyle(
                                        fontSize: 20, color: Colors.white),
                                  ),
                                ),
                              ),

                              const SizedBox(width: 12),

                              /// REJECT
                              if (!_hideDecline)
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: isBusy
                                        ? null
                                        : () {
                                            if (booking.bookingStatus!
                                                    .bookingStatus ==
                                                "fob") {
                                              _controller
                                                  .JobAcceptRejectfoolowon(
                                                5,
                                                bookingId,
                                                booking.fareMeter,
                                              );
                                            } else {
                                              _stopEverything();
                                              _controller.JobAcceptReject(
                                                5,
                                                bookingId,
                                                booking.fareMeter,
                                              );
                                            }
                                          },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: HexColor('#880606'),
                                      disabledBackgroundColor:
                                          HexColor('#880606'),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 20),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    icon: isRejecting
                                        ? const ButtonLoadingSpinner(size: 20)
                                        : const Icon(Icons.close,
                                            color: Colors.white),
                                    label: Text(
                                      isRejecting ? "Loading..." : "Reject",
                                      style: const TextStyle(
                                          fontSize: 20, color: Colors.white),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        }),
                      ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// DETAIL ROW
class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 16, color: Colors.black),
              children: [
                TextSpan(
                  text: "$label ",
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                  ),
                ),
                TextSpan(
                  text: value,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// HEX COLOR
class HexColor extends Color {
  HexColor(String hex) : super(_fromHex(hex));

  static int _fromHex(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return int.parse(hex, radix: 16);
  }
}
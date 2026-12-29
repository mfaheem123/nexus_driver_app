import 'dart:convert';
import 'package:bot_toast/bot_toast.dart';
import 'package:driver_app_alpha/Component/Network/API.dart';
import 'package:driver_app_alpha/Component/preload_navigation.dart';
import 'package:driver_app_alpha/Component/textStyle.dart';
import 'package:driver_app_alpha/Component/notification_disclosure_dialog.dart';
import 'package:driver_app_alpha/Controller/navigationController.dart';
import 'package:driver_app_alpha/Routes/app_pages.dart';
import 'package:driver_app_alpha/View/Deshboard/BottomScreens/Job/jobDetailsScreen.dart';
import 'package:driver_app_alpha/View/Deshboard/BottomScreens/MyEarning/my_earning.dart';
import 'package:driver_app_alpha/View/Deshboard/BottomScreens/ProfileScreen/profileScreen.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/DriverDeshboard/controller/controller.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Setting/BookingList/list.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Statistics/Statictis/statictics.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Message/Controller/driver_chat_controller.dart';

class DriverDashboard extends StatefulWidget {
  @override
  State<DriverDashboard> createState() =>   _DriverDashboardState();
}

final AmountController amountController = Get.find<AmountController>();

class _DriverDashboardState extends State<DriverDashboard> {

  int _currentIndex = 0;

  final List<Widget> _pages = [

     DashboardHome(),

     JobDetailsScreen(),

     MyEarningsScreen(),

    // Center(child: Text('Your Trips')),
    ProfileScreen(),
  ];
  @override
  void initState() {
    super.initState();

    // Screen ko sone se rokna
    WakelockPlus.enable();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return WillPopScope(
      onWillPop: () async {
        return false; // ❌ Back disable
      },
      child: SafeArea(
        child: Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          body: _pages[_currentIndex], // ✅ This is now correct
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              if (index == 2) return; // ❌ My Earnings disable

              setState(() {
                _currentIndex = index;
              });
            },

            backgroundColor: const Color.fromARGB(255, 91, 19, 128),
            selectedItemColor: Colors.white,
            unselectedItemColor: Colors.white70,
            type: BottomNavigationBarType.fixed,
            iconSize: 29,
            selectedFontSize: 15,
            unselectedFontSize: 15,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
              BottomNavigationBarItem(
                icon: Icon(Icons.assignment),
                label: 'Jobs',
              ),
              BottomNavigationBarItem(
                icon:   Icon(Icons.pie_chart),
                label: 'My Earnings',
              ),
              BottomNavigationBarItem(icon: Icon(Icons.person),
                  label: 'Profile'),
            ],
          ),
        ),
      ),
    );
  }
}

// 👇 Moved your dashboard UI to a separate widget
// class DashboardHome extends StatefulWidget {
//   const DashboardHome({super.key});
//
//   @override
//   State<DashboardHome> createState() => _DashboardHomeState();
// }
//
// class _DashboardHomeState extends State<DashboardHome> {
//   Deshboard controller = Get.isRegistered<Deshboard>()
//       ? Get.find<Deshboard>()
//       : Get.put(Deshboard());
//   final TimerController timerController = Get.find();
//
//   bool isBreakActive = false;
//
//   bool isPanicActive = false;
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
//   double? latitude;
//   double? longitude;
//   String currentAddress = "Getting Address...";
//
//   Future<void> getCurrentLocation() async {
//
//     Position position = await Geolocator.getCurrentPosition(
//       desiredAccuracy: LocationAccuracy.high,
//     );
//
//     // lat lng save
//     latitude = position.latitude;
//     longitude = position.longitude;
//
//     // address convert
//     List<Placemark> placemarks =
//     await placemarkFromCoordinates(latitude!, longitude!);
//
//     Placemark place = placemarks[0];
//
//     currentAddress =
//     // "${place.name}, "
//         "${place.street},"
//         " ${place.subLocality}, "
//         "${place.locality}, "
//     "${place.administrativeArea}, "
//         "${place.postalCode},"
//             " ${place.country}";
//
//     setState(() {});
//   }
//   @override
//   void initState() {
//     super.initState();
// getCurrentLocation();
//   }
//
//   // @override
//   // void initState() {
//   //   super.initState();
//   // }
//
//   @override
//   Widget build(BuildContext context) {
//
//     String? imageUrl = controller.driverDetailsModel?.driver?.image;
//     final theme = Theme.of(context);
//     return GetBuilder<Deshboard>(
//
//       initState: (v) {
//         controller.GetotalEarning();
//         controller.driverDetail();
//         controller.jobStatusCheck();
//         // controller.GetDriverFeature();
//       },
//
//       builder: (controller) {
//         return controller.getDriverLoader == true || controller.totalEarningLoader==true
//             ? const Center(child: CircularProgressIndicator())
//             : Column(
//                 children: [
//                   Container(
//                     color: const Color.fromARGB(255, 91, 19, 128),
//                     padding: const EdgeInsets.only(
//                       top: 10,
//                       left: 20,
//                       right: 20,
//                       bottom: 15,
//                     ),
//
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text(
//                           'Driver Dashboard',
//                           style: gilroySemiBold(
//                             color: Colors.white,
//                             fontSize: 25,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//
//                                                GestureDetector(
//                           onTap: () {
//                             showDialog(
//                               context: context,
//                               builder: (context) {
//                                 return AlertDialog(
//                                   backgroundColor: Colors.white,
//                                   shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(20),
//                                   ),
//                                   title: const Row(
//                                     children: [
//                                       Icon(
//                                         Icons.logout,
//                                         color: Colors.redAccent,
//                                       ),
//                                       SizedBox(width: 10),
//                                       Text(
//                                         "Logout",
//                                         style: TextStyle(
//                                           fontWeight: FontWeight.bold,
//                                           fontSize: 20,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                   content: const Text(
//                                     "Are you sure you want to logout?",
//                                     style: TextStyle(fontSize: 16),
//                                   ),
//                                   actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                                   actions: [
//                                     // NO BUTTON
//                                     TextButton(
//                                       onPressed: () => Navigator.pop(context),
//                                       style: TextButton.styleFrom(
//                                         backgroundColor: Colors.grey.shade200,
//                                         shape: RoundedRectangleBorder(
//                                           borderRadius: BorderRadius.circular(12),
//                                         ),
//                                         padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//                                       ),
//                                       child: const Text(
//                                         "No",
//                                         style: TextStyle(color: Colors.black87, fontSize: 16),
//                                       ),
//                                     ),
//
//                                     // YES BUTTON
//                                     ElevatedButton(
//                                       onPressed: () {
//                                         Navigator.pop(context);
//                                         controller.logOutConfirmation();
//                                       },
//                                       style: ElevatedButton.styleFrom(
//                                         backgroundColor: Colors.redAccent,
//                                         shape: RoundedRectangleBorder(
//                                           borderRadius: BorderRadius.circular(12),
//                                         ),
//                                         padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//                                         elevation: 2,
//                                       ),
//                                       child: const Text(
//                                         "Yes",
//                                         style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//                                       ),
//                                     ),
//                                   ],
//                                 );
//                               },
//                             );
//                           },
//                           child: Container(
//                             decoration: const BoxDecoration(
//                               shape: BoxShape.circle,
//                               color: Colors.redAccent,
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.black26,
//                                   blurRadius: 6,
//                                   offset: Offset(0, 3),
//                                 ),
//                               ],
//                             ),
//                             padding: const EdgeInsets.all(10),
//                             child: const Icon(
//                               Icons.power_settings_new,
//                               size: 28,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ),
//                       ],
//                     )
//
//                     // Row(
//                     //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     //   children: [
//                     //
//                     //     Text(
//                     //       'Driver Dashboard',
//                     //       style: gilroySemiBold(
//                     //         color: Colors.white,
//                     //         fontSize: 25,
//                     //         fontWeight: FontWeight.bold,
//                     //       ),
//                     //     ),
//                     //
//                     //     GestureDetector(
//                     //       onTap: () {
//                     //
//                     //         controller.logOutConfirmation();
//                     //
//                     //       },
//                     //       child: Container(
//                     //         decoration: const BoxDecoration(
//                     //           shape: BoxShape.circle,
//                     //           color: Colors.red,
//                     //         ),
//                     //         padding: const EdgeInsets.all(6),
//                     //         child: const Icon(
//                     //           Icons.power_settings_new,
//                     //           size: 25,
//                     //           color: Colors.white,
//                     //         ),
//                     //       ),
//                     //     ),
//                     //   ],
//                     // ),
//                   ),
//
//                   Container(
//                     padding: const EdgeInsets.only(
//                       top: 10,
//                       bottom: 10,
//                       left: 17,
//                       right: 17,
//                     ),
//                     decoration: BoxDecoration(
//                       color: theme.cardColor,
//
//                       ///-----------------------------------------------
//
//                       borderRadius: const BorderRadius.vertical(
//                         bottom: Radius.circular(30),
//                       ),
//                     ),
//                     child: Column(
//                       children: [
//                         Row(
//                           children: [
//
//                              CircleAvatar(
//                               radius: 30,
//                               backgroundImage: NetworkImage(controller.driverDetailsModel!.driver!.image.toString() ),
//                               // AssetImage('assets/profile.jpg'),
//                             ),
//
//                             const SizedBox(width: 15),
//
//                             Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//
//                                 Text(
//                                   'Welcome Back !',
//                                   style: gilroyBold(
//                                     fontSize: 17,
//                                     fontWeight: FontWeight.bold,
//                                     color: theme.textTheme.bodyMedium!.color,
//                                   ),
//                                 ),
//
//                                 Text(
//                                   controller.driverDetailsModel!.driver!.username??"Guest" ,
//                                   style: gilroyMedium(
//                                     fontSize: 15,
//                                     color: theme.textTheme.bodyMedium!.color,
//                                   ),
//                                 ),
//
//                                 Row(
//                                   children: [
//                                     const Icon(Icons.badge_outlined),
//                                     Text(
//                                       controller.driverDetailsModel!.driver!.rank.toString() ?? "0",
//                                       style: gilroyMedium(
//                                         fontSize: 13,
//                                         color: theme.textTheme.bodyMedium!.color,
//
//                                       ),
//                                     ),
//                                     const SizedBox(width: 30),
//                                     Icon(
//                                       Icons.assignment,
//                                       color: theme.textTheme.bodyMedium!.color,
//                                     ),
//                                     Obx(
//                                       () => Text(
//                                         amountController.hideAmount.value
//                                             ? "*****"
//                                             : controller.totalEarningModel!.driverEarning!.totalEarning.toString() ,
//                                         style: gilroyMedium(
//                                           fontSize: 13,
//                                           color:
//                                               theme.textTheme.bodyMedium!.color,
//                                         ),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//
//                             const Spacer(),/**/
//
//                             Padding(
//                               padding: const EdgeInsets.only(right: 8.0),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.center,
//                                 children: [
//
//
//                                   GestureDetector(
//                                     onTap: () {
//                                       callPassenger('01424202020');
//                                     },
//                                     child: const CircleAvatar(
//                                       radius: 18,
//                                       backgroundColor: Colors.green,
//                                       child: Icon(
//                                         Icons.call,
//                                         color: Colors.white,
//                                         size: 24,
//                                       ),
//                                     ),
//                                   ),
//                                   SizedBox(height: 3,),
//                                   Text("Office",
//                                     style: gilroyMedium(
//                                       fontSize: 12,
//                                       color: theme.textTheme.bodyMedium!.color,
//                                     ),
//                                   ),
//                                       // GestureDetector(
//                                       //   onTap: () {
//                                       //     Get.toNamed(Routes.notificationsScreen);
//                                       //   },
//                                       //   child:
//                                       //   CircleAvatar(
//                                       //     radius: 18,
//                                       //     backgroundColor: Colors.white,
//                                       //     child: Icon(
//                                       //       Icons.notifications,
//                                       //       // color: theme.textTheme.bodyMedium!.color,
//                                       //       color: Colors.white,
//                                       //       size: 24,
//                                       //     ),
//                                       //   ),
//                                       //
//                                       // ),
//
//
//
//                                   // const SizedBox(height: 20),
//                                   // GestureDetector(
//                                   //   onTap: () {
//                                   //     callPassenger('02036030511');
//                                   //   },
//                                   //   child: CircleAvatar(
//                                   //     radius: 18,
//                                   //     backgroundColor: Colors.green,
//                                   //     child: const Icon(
//                                   //       Icons.call,
//                                   //       color: Colors.white,
//                                   //       size: 24,
//                                   //     ),
//                                   //   ),
//                                   // ),
//                                   // SizedBox(height: 3,),
//                                   // Text("Office",
//                                   //   style: gilroyMedium(
//                                   //     fontSize: 12,
//                                   //     color: theme.textTheme.bodyMedium!.color,
//                                   //   ),
//                                   // )
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//
//                         const SizedBox(height: 15),
//                         Row(
//                           children: [
//                             const Icon(
//                               Icons.location_on,
//                               size: 25,
//                               color: Colors.green,
//                             ),
//                             const SizedBox(width: 10),
//                             Expanded(
//                               child: Text(
//                                currentAddress,
//                                 overflow: TextOverflow.ellipsis,
//                                 maxLines: 2,
//                                 style: gilroyMedium(
//                                   fontSize: 13,
//                                   color: theme.textTheme.bodyMedium!.color,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//
//                         // Row(
//                         //   children: [
//                         //     const Icon(
//                         //       Icons.location_on,
//                         //       size: 25,
//                         //       color: Colors.green,
//                         //     ),
//                         //     const SizedBox(width: 10),
//                         //     Text(
//                         //        controller.driverDetailsModel!.driver!.address ??  "No Address" ,
//                         //       style: gilroyMedium(
//                         //         fontSize: 13,
//                         //         color: theme.textTheme.bodyMedium!.color,
//                         //       ),
//                         //     ),
//                         //   ],
//                         // ),
//
//
//                         const SizedBox(height: 5),
//                         Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 20,
//                             vertical: 13,
//                           ),
//                           decoration: BoxDecoration(
//                             color: theme
//                                 .inputDecorationTheme
//                                 .fillColor, //--------------------------------------------------------
//                             borderRadius: BorderRadius.circular(30),
//                           ),
//
//                           child: Row(
//                             children: [
//                               const Icon(
//                                 Icons.timer,
//                                 color: Colors.green,
//                                 size: 25,
//                               ),
//                               const SizedBox(width: 10),
//                               Obx(() => Text(
//                                 timerController.formatTime(timerController.seconds.value),
//                                 style: gilroyMedium(
//                                   fontSize: 15,
//                                   color: theme.textTheme.bodyMedium!.color,
//                                 ),
//                               )),
//                               const Spacer(),
//                               const Icon(
//                                 Icons.grid_view,
//                                 color: Color.fromARGB(255, 91, 19, 128),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//
//                   const SizedBox(height: 5),
//
//                   Expanded(
//                     child: Padding(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 80,
//                         vertical: 5.0,
//                       ),
//                       child: GridView.count(
//                         crossAxisCount: 2,
//                         crossAxisSpacing: 15,
//                         mainAxisSpacing: 15,
//                         children: [
//                           GestureDetector(
//                             // onTap: () => Get.toNamed('/MessageScreen'),
//                             child: _buildDashboardButton(
//                               Icons.email,
//                               'Messages',
//                               // badge: true,
//                             ),
//                           ),
//
//                           GestureDetector(
//                             onTap: () => Get.toNamed(Routes.BookingScreen),
//                             child:controller.jobStatusCheckModel!.hasActiveBooking==true? _buildDashboardButton(
//                               Icons.task_alt,
//                               'Booking',
//                               badge: true
//                             ):_buildDashboardButton(
//                                 Icons.task_alt,
//                                 'Booking',
//
//                             ),
//                           ),
//
//                           // ✅ Break button toggle
//
//                           GestureDetector(
//                             onTap: () {
//                               setState(() {
//                                 isBreakActive = !isBreakActive;
//                               });
//                               controller.onBreakApi();
//                               // Get.toNamed(Routes.BreakScreen);
//                             },
//                             child: _buildDashboardButton(
//                               Icons.coffee,
//                               'Break',
//                               active: isBreakActive,
//                             ),
//                           ),
//
//                           GestureDetector(
//                             onTap: () => Get.to(const SettingsScreen()),
//                             child: _buildDashboardButton(
//                               Icons.settings,
//                               'Settings',
//                             ),
//                           ),
//
//                           GestureDetector(
//                             onTap: () {
//                               // Get.toNamed(Routes.PlotScreen);
//                             },
//
//                             child: _buildDashboardButton(
//                               Icons.north_east,
//                               'Plots',
//                               check: true,
//                             ),
//                           ),
//
//                           // ✅ Panic button toggle
//
//                           GestureDetector(
//                             onTap:() async {
//
//                               bool newStatus = !isPanicActive;
//
//                               setState(() {
//                                 isPanicActive = newStatus;
//                               });
//
//                               await controller.panicApi(newStatus);
//
//                             },
//                             child: _buildDashboardButton(
//                               Icons.warning,
//                               'Panic',
//                               active: isPanicActive,
//                             ),
//                           ),
//
//                           // GestureDetector(
//                           //   onTap: () {
//                           //     setState(() {
//                           //       isPanicActive = !isPanicActive;
//                           //     });
//                           //   },
//                           //   child: _buildDashboardButton(
//                           //     Icons.warning,
//                           //     'Panic',
//                           //     active: isPanicActive,
//                           //   ),
//                           // ),
//
//                           // Statistics Button-----------
//
//                           GestureDetector(
//                             // onTap: () => Get.toNamed(Routes.fareMeterScreen),
//                             child: _buildDashboardButton(
//                               null,
//                               'Multi Job',
//                               imagePath: 'assets/car-sharing.png',
//                             ),
//                           ),
//
//                           GestureDetector(
//                             // onTap: () => Get.to(const StaticticsScreen()),
//                             child: _buildDashboardButton(
//                               null,
//                               "Statistics",
//                               imagePath: 'assets/static.png',
//                             ),
//                           ),
//
//                           GestureDetector(
//                             // onTap: () => Get.to(const FlagDownScreen()),
//                             child: _buildDashboardButton(
//                               null,
//                               'Flag Down',
//                               imagePath: 'assets/flagDown2.png',
//                             ),
//                           ),
//
//                           GestureDetector(
//                             // onTap: () => Get.to(const DriverPaymentScreen()),
//                             child: _buildDashboardButton(
//                               null,
//                               "Driver Pay",
//                               imagePath: 'assets/driverpay.png',
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               );
//       },
//     );
//   }
//
//   Widget _buildDashboardButton(
//     IconData? icon,
//     String title, {
//     String? imagePath, // ✅ New parameter for image
//     bool badge = false,
//     bool check = false,
//     bool active = false,
//   }) {
//     return Stack(
//       children: [
//         Container(
//           decoration: BoxDecoration(
//             color: active ? Colors.red : const Color.fromARGB(255, 91, 19, 128),
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: Center(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 // ✅ Show image if given, otherwise show icon
//                 if (imagePath != null)
//                   Image.asset(
//                     imagePath,
//                     height: 40,
//                     width: 40,
//                     fit: BoxFit.contain,
//                   )
//                 else if (icon != null)
//
//                   Icon(icon, color: Colors.white, size: 40),
//
//                 const SizedBox(height: 10),
//                 Text(
//                   title,
//                   style: gilroyMedium(color: Colors.white, fontSize: 15),
//                 ),
//               ],
//             ),
//           ),
//         ),
//
//         if (badge)
//           Positioned(
//             top: 10,
//             right: 10,
//             child: CircleAvatar(
//               radius: 8,
//               backgroundColor: Colors.green,
//               child: Text(
//                 '',
//                 style: gilroyMedium(fontSize: 10, color: Colors.white),
//               ),
//             ),
//           ),
//         if (check)
//           const Positioned(
//             top: 10,
//             right: 10,
//             child: CircleAvatar(
//               radius: 8,
//               backgroundColor: Colors.white,
//               child: Icon(
//                 Icons.check,
//                 size: 12,
//                 color: Color.fromARGB(255, 91, 19, 128),
//               ),
//             ),
//           ),
//       ],
//     );
//   }
// }


///=============================================
//
// class DashboardHome extends StatefulWidget {
//   const DashboardHome({super.key});
//
//   @override
//   State<DashboardHome> createState() => _DashboardHomeState();
// }
//
// class _DashboardHomeState extends State<DashboardHome> {
//   Deshboard controller = Get.isRegistered<Deshboard>()
//       ? Get.find<Deshboard>()
//       : Get.put(Deshboard());
//   final TimerController timerController = Get.find();
//
//   bool isBreakActive = false;
//   bool isPanicActive = false; // Yeh UI state control karega
//
//   // WebSocket Channel Variable
//   WebSocketChannel? _panicChannel;
//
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
//   double? latitude;
//   double? longitude;
//   String currentAddress = "Getting Address...";
//
//   Future<void> getCurrentLocation() async {
//     Position position = await Geolocator.getCurrentPosition(
//       desiredAccuracy: LocationAccuracy.high,
//     );
//
//     latitude = position.latitude;
//     longitude = position.longitude;
//
//     List<Placemark> placemarks =
//     await placemarkFromCoordinates(latitude!, longitude!);
//
//     Placemark place = placemarks[0];
//
//     currentAddress = "${place.street},"
//         " ${place.subLocality}, "
//         "${place.locality}, "
//         "${place.administrativeArea}, "
//         "${place.postalCode},"
//         " ${place.country}";
//
//     if (mounted) {
//       setState(() {});
//     }
//   }
//
//   // Socket Connection aur Listener Setup
//   void initPanicSocket() {
//     // Dynamic Driver ID: Agar controller me data hai to wahan se uthaega, warna fallback 167 par jayega
//     // final String driverId = controller.driverDetailsModel?.driver?.id?.toString() ?? "167";
//     final String socketUrl = "wss://www.nexustechnologys.com/websocket/panic-driver?driverId=${Api().sp.read('id')}";
//     // final String socketUrl = "ws://158.220.92.206:5000/websocket/panic-driver?driverId=${Api().sp.read('id')}";
//
//     try {
//       _panicChannel = IOWebSocketChannel.connect(Uri.parse(socketUrl));
//
//       // Server se aane wale data ko listen karna
//       _panicChannel!.stream.listen((message) {
//         print("Socket Received Raw: $message");
//         try {
//           // Dynamic decoding handle karne k liye
//           final Map<String, dynamic> response = message is String
//               ? jsonDecode(message)
//               : message;
//
//           // Event check karna 'PANIC_STATUS'
//           if (response['event'] == "PANIC_STATUS") {
//             final data = response['data'];
//             if (data != null) {
//               bool serverPanicStatus = data['panic'] ?? false;
//
//               print("Parsed Panic Status From Server: $serverPanicStatus");
//
//               // Agar server keh raha hai panic false hai, aur hamara UI abhi true hai
//               if (serverPanicStatus == false && isPanicActive == true) {
//                 if (mounted) {
//                   setState(() {
//                     isPanicActive = false;
//                   });
//                   print("UI Updated: Panic turned OFF via Socket.");
//                 }
//               }
//             }
//           }
//         } catch (e) {
//           print("Error parsing socket JSON: $e");
//         }
//       }, onError: (error) {
//         print("Socket Error: $error");
//       }, onDone: () {
//         print("Socket Connection Closed. Reconnecting can be placed here.");
//       });
//     } catch (e) {
//       print("Failed to connect to socket: $e");
//     }
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     getCurrentLocation();
//     initPanicSocket();
//   }
//
//   @override
//   void dispose() {
//     _panicChannel?.sink.close();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     return GetBuilder<Deshboard>(
//       initState: (v) {
//         controller.GetotalEarning();
//         controller.driverDetail();
//         controller.jobStatusCheck();
//       },
//       builder: (controller) {
//         return controller.getDriverLoader == true || controller.totalEarningLoader == true
//             ? const Center(child: CircularProgressIndicator())
//             : Column(
//           children: [
//             // App Bar / Top Section
//             Container(
//               color: const Color.fromARGB(255, 91, 19, 128),
//               padding: const EdgeInsets.only(top: 10, left: 20, right: 20, bottom: 15),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     'Driver Dashboard',
//                     style: gilroySemiBold(
//                       color: Colors.white,
//                       fontSize: 25,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   GestureDetector(
//                     onTap: () {
//                       showDialog(
//                         context: context,
//                         builder: (context) {
//                           return AlertDialog(
//                             backgroundColor: Colors.white,
//                             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//                             title: const Row(
//                               children: [
//                                 Icon(Icons.logout, color: Colors.redAccent),
//                                 SizedBox(width: 10),
//                                 Text("Logout", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
//                               ],
//                             ),
//                             content: const Text("Are you sure you want to logout?", style: TextStyle(fontSize: 16)),
//                             actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                             actions: [
//                               TextButton(
//                                 onPressed: () => Navigator.pop(context),
//                                 style: TextButton.styleFrom(
//                                   backgroundColor: Colors.grey.shade200,
//                                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                                   padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//                                 ),
//                                 child: const Text("No", style: TextStyle(color: Colors.black87, fontSize: 16)),
//                               ),
//                               ElevatedButton(
//                                 onPressed: () {
//                                   Navigator.pop(context);
//                                   controller.logOutConfirmation();
//                                 },
//                                 style: ElevatedButton.styleFrom(
//                                   backgroundColor: Colors.redAccent,
//                                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                                   padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//                                   elevation: 2,
//                                 ),
//                                 child: const Text("Yes", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//                               ),
//                             ],
//                           );
//                         },
//                       );
//                     },
//                     child: Container(
//                       decoration: const BoxDecoration(
//                         shape: BoxShape.circle,
//                         color: Colors.redAccent,
//                         boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3))],
//                       ),
//                       padding: const EdgeInsets.all(10),
//                       child: const Icon(Icons.power_settings_new, size: 28, color: Colors.white),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//
//             // Profile & Location Section
//             Container(
//               padding: const EdgeInsets.only(top: 10, bottom: 10, left: 17, right: 17),
//               decoration: BoxDecoration(
//                 color: theme.cardColor,
//                 borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
//               ),
//               child: Column(
//                 children: [
//                   Row(
//                     children: [
//                       CircleAvatar(
//                         radius: 30,
//                         backgroundImage: NetworkImage(controller.driverDetailsModel!.driver!.image.toString()),
//                       ),
//                       const SizedBox(width: 15),
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text('Welcome Back !', style: gilroyBold(fontSize: 17, fontWeight: FontWeight.bold, color: theme.textTheme.bodyMedium!.color)),
//                           Text(controller.driverDetailsModel!.driver!.username ?? "Guest", style: gilroyMedium(fontSize: 15, color: theme.textTheme.bodyMedium!.color)),
//                           Row(
//                             children: [
//                               const Icon(Icons.badge_outlined),
//                               Text(controller.driverDetailsModel!.driver!.rank.toString() ?? "0", style: gilroyMedium(fontSize: 13, color: theme.textTheme.bodyMedium!.color)),
//                               const SizedBox(width: 30),
//                               Icon(Icons.assignment, color: theme.textTheme.bodyMedium!.color),
//                               Obx(() => Text(
//                                 amountController.hideAmount.value ? "*****" : controller.totalEarningModel!.driverEarning!.totalEarning.toString(),
//                                 style: gilroyMedium(fontSize: 13, color: theme.textTheme.bodyMedium!.color),
//                               )),
//                             ],
//                           ),
//                         ],
//                       ),
//                       const Spacer(),
//                       Padding(
//                         padding: const EdgeInsets.only(right: 8.0),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.center,
//                           children: [
//                             GestureDetector(
//                               onTap: () => callPassenger('01424202020'),
//                               child: const CircleAvatar(
//                                 radius: 18,
//                                 backgroundColor: Colors.green,
//                                 child: Icon(Icons.call, color: Colors.white, size: 24),
//                               ),
//                             ),
//                             const SizedBox(height: 3),
//                             Text("Office", style: gilroyMedium(fontSize: 12, color: theme.textTheme.bodyMedium!.color)),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 15),
//                   Row(
//                     children: [
//                       const Icon(Icons.location_on, size: 25, color: Colors.green),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: Text(
//                           currentAddress,
//                           overflow: TextOverflow.ellipsis,
//                           maxLines: 2,
//                           style: gilroyMedium(fontSize: 13, color: theme.textTheme.bodyMedium!.color),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 5),
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
//                     decoration: BoxDecoration(
//                       color: theme.inputDecorationTheme.fillColor,
//                       borderRadius: BorderRadius.circular(30),
//                     ),
//                     child: Row(
//                       children: [
//                         const Icon(Icons.timer, color: Colors.green, size: 25),
//                         const SizedBox(width: 10),
//                         Obx(() => Text(
//                           timerController.formatTime(timerController.seconds.value),
//                           style: gilroyMedium(fontSize: 15, color: theme.textTheme.bodyMedium!.color),
//                         )),
//                         const Spacer(),
//                         const Icon(Icons.grid_view, color: Color.fromARGB(255, 91, 19, 128)),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//
//             const SizedBox(height: 5),
//
//             // Grid Buttons Section
//             Expanded(
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 5.0),
//                 child: GridView.count(
//                   crossAxisCount: 2,
//                   crossAxisSpacing: 15,
//                   mainAxisSpacing: 15,
//                   children: [
//                     GestureDetector(
//                       child: _buildDashboardButton(Icons.email, 'Messages'),
//                     ),
//                     GestureDetector(
//                       onTap: () => Get.toNamed(Routes.BookingScreen),
//                       child: controller.jobStatusCheckModel!.hasActiveBooking == true
//                           ? _buildDashboardButton(Icons.task_alt, 'Booking', badge: true)
//                           : _buildDashboardButton(Icons.task_alt, 'Booking'),
//                     ),
//                     GestureDetector(
//                       onTap: () {
//                         setState(() {
//                           isBreakActive = !isBreakActive;
//                         });
//                         controller.onBreakApi();
//                       },
//                       child: _buildDashboardButton(Icons.coffee, 'Break', active: isBreakActive),
//                     ),
//                     GestureDetector(
//                       onTap: () => Get.to(const SettingsScreen()),
//                       child: _buildDashboardButton(Icons.settings, 'Settings'),
//                     ),
//                     GestureDetector(
//                       child: _buildDashboardButton(Icons.north_east, 'Plots', check: true),
//                     ),
//
//                     // Panic Button (State strictly controlled by widget variable)
//                     GestureDetector(
//                       onTap: () async {
//                         bool newStatus = !isPanicActive;
//                         setState(() {
//                           isPanicActive = newStatus;
//                         });
//                         await controller.panicApi(newStatus);
//                       },
//                       child: _buildDashboardButton(Icons.warning, 'Panic', active: isPanicActive),
//                     ),
//
//                     GestureDetector(
//                       child: _buildDashboardButton(null, 'Multi Job', imagePath: 'assets/car-sharing.png'),
//                     ),
//                     GestureDetector(
//                       onTap: () => Get.to(const StaticticsScreen()),
//                       child: _buildDashboardButton(null, "Statistics", imagePath: 'assets/static.png'),
//                     ),
//                     GestureDetector(
//                       child: _buildDashboardButton(null, 'Flag Down', imagePath: 'assets/flagDown2.png'),
//                     ),
//                     GestureDetector(
//                       child: _buildDashboardButton(null, "Driver Pay", imagePath: 'assets/driverpay.png'),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   Widget _buildDashboardButton(
//       IconData? icon,
//       String title, {
//         String? imagePath,
//         bool badge = false,
//         bool check = false,
//         bool active = false,
//       }) {
//     return Stack(
//       children: [
//         Container(
//           decoration: BoxDecoration(
//             color: active ? Colors.red : const Color.fromARGB(255, 91, 19, 128),
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: Center(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 if (imagePath != null)
//                   Image.asset(imagePath, height: 40, width: 40, fit: BoxFit.contain)
//                 else if (icon != null)
//                   Icon(icon, color: Colors.white, size: 40),
//                 const SizedBox(height: 10),
//                 Text(title, style: gilroyMedium(color: Colors.white, fontSize: 15)),
//               ],
//             ),
//           ),
//         ),
//         if (badge)
//           const Positioned(
//             top: 10,
//             right: 10,
//             child: CircleAvatar(
//               radius: 8,
//               backgroundColor: Colors.green,
//               child: Text('', style: TextStyle(fontSize: 10, color: Colors.white)),
//             ),
//           ),
//         if (check)
//           const Positioned(
//             top: 10,
//             right: 10,
//             child: CircleAvatar(
//               radius: 8,
//               backgroundColor: Colors.white,
//               child: Icon(Icons.check, size: 12, color: Color.fromARGB(255, 91, 19, 128)),
//             ),
//           ),
//       ],
//     );
//   }
// }
///=============================================


//
// class DashboardHome extends StatefulWidget {
//   const DashboardHome({super.key});
//
//   @override
//   State<DashboardHome> createState() => _DashboardHomeState();
// }
//
// class _DashboardHomeState extends State<DashboardHome> {
//   Deshboard controller = Get.isRegistered<Deshboard>()
//       ? Get.find<Deshboard>()
//       : Get.put(Deshboard());
//   final TimerController timerController = Get.find();
//
//   bool isBreakActive = false;
//   bool isPanicActive = false;
//
//   WebSocketChannel? _panicChannel;
//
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
//   double? latitude;
//   double? longitude;
//   String currentAddress = "Getting Address...";
//
//   Future<void> getCurrentLocation() async {
//     Position position = await Geolocator.getCurrentPosition(
//       desiredAccuracy: LocationAccuracy.high,
//     );
//
//     latitude = position.latitude;
//     longitude = position.longitude;
//
//     List<Placemark> placemarks =
//     await placemarkFromCoordinates(latitude!, longitude!);
//
//     Placemark place = placemarks[0];
//
//     currentAddress = "${place.street},"
//         " ${place.subLocality}, "
//         "${place.locality}, "
//         "${place.administrativeArea}, "
//         "${place.postalCode},"
//         " ${place.country}";
//
//     if (mounted) {
//       setState(() {});
//     }
//   }
//
//   void initPanicSocket() {
//     final String socketUrl = "wss://www.nexustechnologys.com/websocket/panic-driver?driverId=${Api().sp.read('id')}";
//
//     try {
//       _panicChannel = IOWebSocketChannel.connect(Uri.parse(socketUrl));
//
//       _panicChannel!.stream.listen((message) {
//         print("Socket Received Raw: $message");
//         try {
//           final Map<String, dynamic> response = message is String
//               ? jsonDecode(message)
//               : message;
//
//           if (response['event'] == "PANIC_STATUS") {
//             final data = response['data'];
//             if (data != null) {
//               bool serverPanicStatus = data['panic'] ?? false;
//
//               print("Parsed Panic Status From Server: $serverPanicStatus");
//
//               if (serverPanicStatus == false && isPanicActive == true) {
//                 if (mounted) {
//                   setState(() {
//                     isPanicActive = false;
//                   });
//                   print("UI Updated: Panic turned OFF via Socket.");
//                 }
//               }
//             }
//           }
//         } catch (e) {
//           print("Error parsing socket JSON: $e");
//         }
//       }, onError: (error) {
//         print("Socket Error: $error");
//       }, onDone: () {
//         print("Socket Connection Closed.");
//       });
//     } catch (e) {
//       print("Failed to connect to socket: $e");
//     }
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     getCurrentLocation();
//     initPanicSocket();
//   }
//
//   @override
//   void dispose() {
//     _panicChannel?.sink.close();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     return GetBuilder<Deshboard>(
//       initState: (v) {
//         controller.GetotalEarning();
//         controller.driverDetail();
//         controller.jobStatusCheck();
//         // Nayi API call update fetch karne k liye
//         controller.GetDriverFeature();
//         controller.GettodayEarning();
//       },
//       builder: (controller) {
//         return controller.getDriverLoader == true || controller.todayEarningLoader == true
//             ? const Center(child: CircularProgressIndicator())
//             : Column(
//           children: [
//             // App Bar / Top Section
//             Container(
//               color: const Color.fromARGB(255, 91, 19, 128),
//               padding: const EdgeInsets.only(top: 10, left: 20, right: 20, bottom: 15),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     'Driver Dashboard',
//                     style: gilroySemiBold(
//                       color: Colors.white,
//                       fontSize: 25,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   GestureDetector(
//                     onTap: () {
//                       showDialog(
//                         context: context,
//                         builder: (context) {
//                           return AlertDialog(
//                             backgroundColor: Colors.white,
//                             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//                             title: const Row(
//                               children: [
//                                 Icon(Icons.logout, color: Colors.redAccent),
//                                 SizedBox(width: 10),
//                                 Text("Logout", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
//                               ],
//                             ),
//                             content: const Text("Are you sure you want to logout?", style: TextStyle(fontSize: 16)),
//                             actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                             actions: [
//                               TextButton(
//                                 onPressed: () => Navigator.pop(context),
//                                 style: TextButton.styleFrom(
//                                   backgroundColor: Colors.grey.shade200,
//                                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                                   padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//                                 ),
//                                 child: const Text("No", style: TextStyle(color: Colors.black87, fontSize: 16)),
//                               ),
//                               ElevatedButton(
//                                 onPressed: () {
//                                   Navigator.pop(context);
//                                   controller.logOutConfirmation();
//                                 },
//                                 style: ElevatedButton.styleFrom(
//                                   backgroundColor: Colors.redAccent,
//                                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                                   padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//                                   elevation: 2,
//                                 ),
//                                 child: const Text("Yes", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//                               ),
//                             ],
//                           );
//                         },
//                       );
//                     },
//                     child: Container(
//                       decoration: const BoxDecoration(
//                         shape: BoxShape.circle,
//                         color: Colors.redAccent,
//                         boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3))],
//                       ),
//                       padding: const EdgeInsets.all(10),
//                       child: const Icon(Icons.power_settings_new, size: 28, color: Colors.white),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//
//             // Profile & Location Section
//             Container(
//               padding: const EdgeInsets.only(top: 10, bottom: 10, left: 17, right: 17),
//               decoration: BoxDecoration(
//                 color: theme.cardColor,
//                 borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
//               ),
//               child: Column(
//                 children: [
//                   Row(
//                     children: [
//                       CircleAvatar(
//                         radius: 30,
//                         backgroundImage: NetworkImage(controller.driverDetailsModel!.driver!.image.toString()),
//                       ),
//                       const SizedBox(width: 15),
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text('Welcome Back !', style: gilroyBold(fontSize: 17, fontWeight: FontWeight.bold, color: theme.textTheme.bodyMedium!.color)),
//                           Text(controller.driverDetailsModel!.driver!.username ?? "Guest", style: gilroyMedium(fontSize: 15, color: theme.textTheme.bodyMedium!.color)),
//                           Row(
//                             children: [
//                               const Icon(Icons.badge_outlined),
//                               Text(controller.driverDetailsModel!.driver!.rank.toString() ?? "0", style: gilroyMedium(fontSize: 13, color: theme.textTheme.bodyMedium!.color)),
//                               const SizedBox(width: 30),
//                               Icon(Icons.assignment, color: theme.textTheme.bodyMedium!.color),
//
//                               // 🔥 FIXED ERROR LINE: Ab yeh purane model ke structure me crash nahi karega
//                               Obx(() => Text(
//                                 amountController.hideAmount.value
//                                     ? "*****"
//                                     : (controller.todayEarningModel?.driverEarning!.todayEarning.toString()?? "100").toString(),
//                                 style: gilroyMedium(fontSize: 13, color: theme.textTheme.bodyMedium!.color),
//                               )),
//                             ],
//                           ),
//                         ],
//                       ),
//                       const Spacer(),
//                       Padding(
//                         padding: const EdgeInsets.only(right: 8.0),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.center,
//                           children: [
//                             GestureDetector(
//                               onTap: () => callPassenger('01424202020'),
//                               child: const CircleAvatar(
//                                 radius: 18,
//                                 backgroundColor: Colors.green,
//                                 child: Icon(Icons.call, color: Colors.white, size: 24),
//                               ),
//                             ),
//                             const SizedBox(height: 3),
//                             Text("Office", style: gilroyMedium(fontSize: 12, color: theme.textTheme.bodyMedium!.color)),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 15),
//                   Row(
//                     children: [
//                       const Icon(Icons.location_on, size: 25, color: Colors.green),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: Text(
//                           currentAddress,
//                           overflow: TextOverflow.ellipsis,
//                           maxLines: 2,
//                           style: gilroyMedium(fontSize: 13, color: theme.textTheme.bodyMedium!.color),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 5),
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
//                     decoration: BoxDecoration(
//                       color: theme.inputDecorationTheme.fillColor,
//                       borderRadius: BorderRadius.circular(30),
//                     ),
//                     child: Row(
//                       children: [
//                         const Icon(Icons.timer, color: Colors.green, size: 25),
//                         const SizedBox(width: 10),
//                         Obx(() => Text(
//                           timerController.formatTime(timerController.seconds.value),
//                           style: gilroyMedium(fontSize: 15, color: theme.textTheme.bodyMedium!.color),
//                         )),
//                         const Spacer(),
//                         const Icon(Icons.grid_view, color: Color.fromARGB(255, 91, 19, 128)),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//
//             const SizedBox(height: 5),
//
//             // Grid Buttons Section
//             Expanded(
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 5.0),
//                 child: GridView.count(
//                   crossAxisCount: 2,
//                   crossAxisSpacing: 15,
//                   mainAxisSpacing: 15,
//                   children: [
//                     GestureDetector(
//                       child: _buildDashboardButton(Icons.email, 'Messages'),
//                     ),
//                     GestureDetector(
//                       onTap: () => Get.toNamed(Routes.BookingScreen),
//                       child: controller.jobStatusCheckModel!.hasActiveBooking == true
//                           ? _buildDashboardButton(Icons.task_alt, 'Booking', badge: true)
//                           : _buildDashboardButton(Icons.task_alt, 'Booking'),
//                     ),
//
//                     // BREAK BUTTON
//                     GestureDetector(
//                       onTap: () {
//                         final appFeatures = controller.getDriverFeatureModel?.appFeatures;
//                         bool hideBreak = false;
//
//                         if (appFeatures != null && appFeatures.isNotEmpty) {
//                           hideBreak = appFeatures.first.features?.hideBreak ?? false;
//                         }
//
//                         print("--- DEBUG BREAK FLAG FROM MODEL: $hideBreak ---");
//
//                         if (hideBreak == false) {
//                           final localValue = Api().sp.read('hideBreak');
//                           print("--- DEBUG BREAK FLAG FROM STORAGE: $localValue ---");
//                           if (localValue == true || localValue == 'true' || localValue == 1) {
//                             hideBreak = true;
//                           }
//                         }
//
//                         if (hideBreak == true) {
//                           print("Popup Triggered!");
//                           BotToast.showSimpleNotification(
//                             title: "Permission Denied",
//                             backgroundColor: Colors.redAccent,
//                             titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
//                             duration: const Duration(seconds: 3),
//                           );
//                         } else {
//                           print("Normal Break Action Triggered!");
//                           setState(() {
//                             isBreakActive = !isBreakActive;
//                           });
//                           controller.onBreakApi();
//                         }
//                       },
//                       child: _buildDashboardButton(Icons.coffee, 'Break', active: isBreakActive),
//                     ),
//
//                     GestureDetector(
//                       onTap: () => Get.to(const SettingsScreen()),
//                       child: _buildDashboardButton(Icons.settings, 'Settings'),
//                     ),
//                     GestureDetector(
//                       child: _buildDashboardButton(Icons.north_east, 'Plots', check: true),
//                     ),
//
//                     // Panic Button
//                     GestureDetector(
//                       onTap: () async {
//                         bool newStatus = !isPanicActive;
//                         setState(() {
//                           isPanicActive = newStatus;
//                         });
//                         await controller.panicApi(newStatus);
//                       },
//                       child: _buildDashboardButton(Icons.warning, 'Panic', active: isPanicActive),
//                     ),
//
//                     GestureDetector(
//                       child: _buildDashboardButton(null, 'Multi Job', imagePath: 'assets/car-sharing.png'),
//                     ),
//                     GestureDetector(
//                       onTap: () => Get.to(const StaticticsScreen()),
//                       child: _buildDashboardButton(null, "Statistics", imagePath: 'assets/static.png'),
//                     ),
//                     GestureDetector(
//                       child: _buildDashboardButton(null, 'Flag Down', imagePath: 'assets/flagDown2.png'),
//                     ),
//                     GestureDetector(
//                       child: _buildDashboardButton(null, "Driver Pay", imagePath: 'assets/driverpay.png'),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   Widget _buildDashboardButton(
//       IconData? icon,
//       String title, {
//         String? imagePath,
//         bool badge = false,
//         bool check = false,
//         bool active = false,
//       }) {
//     return Stack(
//       children: [
//         Container(
//           decoration: BoxDecoration(
//             color: active ? Colors.red : const Color.fromARGB(255, 91, 19, 128),
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: Center(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 if (imagePath != null)
//                   Image.asset(imagePath, height: 40, width: 40, fit: BoxFit.contain)
//                 else if (icon != null)
//                   Icon(icon, color: Colors.white, size: 40),
//                 const SizedBox(height: 10),
//                 Text(title, style: gilroyMedium(color: Colors.white, fontSize: 15)),
//               ],
//             ),
//           ),
//         ),
//         if (badge)
//           const Positioned(
//             top: 10,
//             right: 10,
//             child: CircleAvatar(
//               radius: 8,
//               backgroundColor: Colors.green,
//               child: Text('', style: TextStyle(fontSize: 10, color: Colors.white)),
//             ),
//           ),
//         if (check)
//           const Positioned(
//             top: 10,
//             right: 10,
//             child: CircleAvatar(
//               radius: 8,
//               backgroundColor: Colors.white,
//               child: Icon(Icons.check, size: 12, color: Color.fromARGB(255, 91, 19, 128)),
//             ),
//           ),
//       ],
//     );
//   }
// }



// Note: Apne baki imports (Geolocator, BotToast, etc.) yahan rehne dein.
class DashboardHome extends StatefulWidget {
  const DashboardHome({super.key});

  @override
  State<DashboardHome> createState() => _DashboardHomeState();
}

class _DashboardHomeState extends State<DashboardHome> {
  Deshboard controller = Get.isRegistered<Deshboard>()
      ? Get.find<Deshboard>()
      : Get.put(Deshboard());
  final TimerController timerController = Get.find();

  bool isBreakActive = false;
  bool isPanicActive = false;
  String? _loadingTile;
  WebSocketChannel? _channel;

  Future<void> _navigateWithTileLoader(
    String tileKey,
    Future<void> Function() preload,
    VoidCallback navigate,
  ) async {
    if (_loadingTile != null) return;
    setState(() => _loadingTile = tileKey);
    try {
      await preload();
    } catch (e) {
      debugPrint('Preload error for $tileKey: $e');
    } finally {
      if (mounted) {
        setState(() => _loadingTile = null);
      }
    }
    if (mounted) navigate();
  }
  WebSocketChannel? _panicChannel;
  WebSocketChannel? _breakChannel;

  // Shuru me inko null rakhein taake pehli bar direct API challe, phir socket override kare
  bool? _socketHideBreak;
  bool? _socketHidePanic;

  Future<void> callPassenger(String? number) async {
    await Api().makeCompanyPhoneCall(fallbackNumber: number);
  }

  double? latitude;
  double? longitude;
  String currentAddress = "Getting Address...";
  String currentZone = "";

  Future<void> getCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 5),
        ),
      );

      latitude = position.latitude;
      longitude = position.longitude;
      if (Get.isRegistered<TimerController>()) {
        Get.find<TimerController>().ensureBackgroundTrackingStarted();
      }
    } catch (_) {
      try {
        Position? lastPos = await Geolocator.getLastKnownPosition();
        if (lastPos != null) {
          latitude = lastPos.latitude;
          longitude = lastPos.longitude;
        }
      } catch (_) {}
    }

    if (latitude != null && longitude != null) {
      // 1. Native Geocoder
      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(latitude!, longitude!)
            .timeout(const Duration(seconds: 4));

        if (placemarks.isNotEmpty) {
          Placemark place = placemarks[0];
          currentAddress = "${place.street},"
              " ${place.subLocality}, "
              "${place.locality}, "
              "${place.administrativeArea}, "
              "${place.postalCode},"
              " ${place.country}";

          for (var p in placemarks) {
            if (p.postalCode != null && p.postalCode!.trim().isNotEmpty) {
              currentZone = p.postalCode!.trim();
              break;
            }
          }
        }
      } catch (e) {
        debugPrint("Placemark error in dashboard: $e");
      }

      // 2. HTTP Fallback if currentZone is still empty
      if (currentZone.isEmpty) {
        try {
          final dio = Dio(BaseOptions(
            connectTimeout: const Duration(seconds: 4),
            receiveTimeout: const Duration(seconds: 4),
            headers: {'User-Agent': 'NexusDriverApp/1.0'},
          ));
          final res = await dio.get(
            'https://nominatim.openstreetmap.org/reverse',
            queryParameters: {
              'format': 'jsonv2',
              'lat': latitude,
              'lon': longitude,
              'addressdetails': '1',
            },
          );
          if (res.statusCode == 200 && res.data != null) {
            final addr = res.data['address'];
            if (addr != null && addr['postcode'] != null) {
              currentZone = addr['postcode'].toString().trim();
            }
          }
        } catch (_) {}
      }

      if (currentZone.isNotEmpty) {
        Api().sp.write('last_known_zone', currentZone);
      }
    }

    if (currentZone.isEmpty) {
      currentZone = Api().sp.read('last_known_zone') ?? "";
    }

    if (mounted) {
      setState(() {});
    }
  }

  void initPanicSocket() {
    // final String socketUrl = "ws://158.220.92.206:5000/websocket/panic-driver?driverId=${Api().sp.read('id')}";
    final String socketUrl = "wss://www.nexustechnologys.com/websocket/panic-driver?driverId=${Api().sp.read('id')}";

    try {
      _panicChannel = IOWebSocketChannel.connect(Uri.parse(socketUrl));

      _panicChannel!.stream.listen((message) {
        print("Panic Socket Received Raw: $message");
        try {
          final Map<String, dynamic> response = message is String
              ? jsonDecode(message)
              : message;

          if (response['event'] == "PANIC_STATUS") {
            final data = response['data'];
            if (data != null) {
              bool serverPanicStatus = data['panic'] ?? false;

              print("Parsed Panic Status From Server: $serverPanicStatus");

              if (serverPanicStatus == false && isPanicActive == true) {
                if (mounted) {
                  setState(() {
                    isPanicActive = false;
                  });
                  print("UI Updated: Panic turned OFF via Socket.");
                }
              }
            }
          }
        } catch (e) {
          print("Error parsing panic socket JSON: $e");
        }
      }, onError: (error) {
        print("Panic Socket Error: $error");
      }, onDone: () {
        print("Panic Socket Connection Closed.");
      });

    } catch (e) {
      print("Failed to connect to panic socket: $e");
    }
  }

  // 🔥 Bulletproof Break Socket Connection with Type Casting
  void initBreakSocket() {
    // final String socketUrl = "ws://158.220.92.206:5000/websocket/break-driver?driverId=${Api().sp.read('id')}";
    final String socketUrl = "wss://www.nexustechnologys.com/websocket/break-driver?driverId=${Api().sp.read('id')}";

    try {
      _breakChannel = IOWebSocketChannel.connect(Uri.parse(socketUrl));

      _breakChannel!.stream.listen((message) {
        print("Break Socket Received Raw: $message");
        try {
          final Map<String, dynamic> response = message is String
              ? jsonDecode(message)
              : message;

          if (response['event'] == "BREAK_STATUS") {
            final data = response['data'];
            if (data != null) {
              final rawBreakValue = data['break'];

              bool serverBreakStatus = false;
              if (rawBreakValue == true || rawBreakValue == "true" || rawBreakValue == 1 || rawBreakValue == "1") {
                serverBreakStatus = true;
              }

              print("Parsed Break Status From Server -> Raw: $rawBreakValue | Boolean converted: $serverBreakStatus");

              if (mounted) {
                setState(() {
                  isBreakActive = serverBreakStatus;
                });
                print("UI Force Updated via Socket -> isBreakActive set to: $isBreakActive");
              }
            }
          }
        } catch (e) {
          print("Error parsing break socket JSON: $e");
        }
      }, onError: (error) {
        print("Break Socket Error: $error");
      }, onDone: () {
        print("Break Socket Connection Closed.");
      });
    } catch (e) {
      print("Failed to connect to break socket: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    currentZone = Api().sp.read('last_known_zone') ?? "";
    if (!Get.isRegistered<DriverChatController>()) {
      Get.put(DriverChatController(), permanent: true);
    }
    getCurrentLocation();
    initPanicSocket();
    initBreakSocket();
    _socketHideBreak = controller.currentFeatures?.hideBreak;
    _socketHidePanic = controller.currentFeatures?.disablePanicButon;
    _loadInitialFeaturesFromApi();
    _initFeaturesWebSocket();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await showNotificationDisclosureDialog();
    });
  }

  /// Load Break/Panic visibility from API on login.
  /// Socket will override these values in real time after first message.
  Future<void> _loadInitialFeaturesFromApi() async {
    try {
      await controller.GetDriverFeature();
      final features = controller.getDriverFeatureModel?.appFeatures;
      if (features != null && features.isNotEmpty) {
        final f = features.first.features;
        if (f != null && mounted) {
          setState(() {
            _socketHideBreak  = f.hideBreak ?? false;
            _socketHidePanic  = f.disablePanicButon ?? false;
          });
          print("Initial API Features → hideBreak: $_socketHideBreak | hidePanic: $_socketHidePanic");
        }
      }
    } catch (e) {
      print("_loadInitialFeaturesFromApi error: $e");
    }
  }

  void _initFeaturesWebSocket() {
    // final String wsUrl = "ws://158.220.92.206:5000/websocket/driver-app-features?driver_id=${Api().sp.read('id')}";
    final String wsUrl = "wss://www.nexustechnologys.com/websocket/driver-app-features?driver_id=${Api().sp.read('id')}";

    try {
      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));

      _channel!.stream.listen((message) {
        print("Features Socket Received Raw: $message");
        try {
          final Map<String, dynamic> response = message is String
              ? jsonDecode(message)
              : message;

          if (response['event'] == "driver_app_features_updated") {
            final data = response['data'];
            if (data == null) return;

            if (data is Map) {
              controller.updateFeaturesFromSocket(Map<String, dynamic>.from(data));
            }

            if (mounted) {
              setState(() {
                if (data['hide_break'] != null) {
                  _socketHideBreak = data['hide_break'] == true;
                  Api().sp.write('hideBreak', _socketHideBreak);
                }

                if (data['disable_panic_buton'] != null) {
                  _socketHidePanic = data['disable_panic_buton'] == true;
                  Api().sp.write('hidePanic', _socketHidePanic);
                }
              });
            }

            print("Socket State Updated -> Hide Break: $_socketHideBreak | Hide Panic: $_socketHidePanic");
          }
        } catch (e) {
          debugPrint("Error parsing Features Socket JSON: $e");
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

  Future<void> _confirmGoOffline() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Go offline?"),
        content: const Text(
          "Your live location will stop being shared with dispatch and you may not receive new jobs.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Stay Online"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Go Offline", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirmed == true) timerController.goOffline();
  }

  Widget _buildOnlineToggle() {
    const Color purple = Color.fromARGB(255, 91, 19, 128);
    return Obx(() {
      final bool online = timerController.isOnline.value;
      final bool busy = timerController.isChangingOnlineStatus.value;
      final Color statusColor = online ? Colors.green : Colors.redAccent;
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(17, 8, 17, 8),
        padding: const EdgeInsets.fromLTRB(16, 6, 12, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(Icons.circle, size: 10, color: statusColor),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          "Driver status:",
                          style: gilroyMedium(fontSize: 15, color: Colors.black87),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: statusColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          online ? "Online" : "Offline",
                          style: gilroyBold(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Semantics(
                  label: "Driver online status",
                  child: Switch(
                    value: online,
                    activeThumbColor: Colors.white,
                    activeTrackColor: purple,
                    inactiveThumbColor: Colors.white,
                    inactiveTrackColor: Colors.redAccent,
                    trackOutlineColor:
                        const WidgetStatePropertyAll(Colors.transparent),
                    onChanged: busy
                        ? null
                        : (value) => value
                            ? timerController.goOnline()
                            : _confirmGoOffline(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                online
                    ? "Your live location is shared with the CabFlow dispatch system"
                    : "Your live location is not shared. Go online to receive jobs",
                maxLines: 1,
                style: gilroyMedium(fontSize: 11, color: Colors.black54),
              ),
            ),
          ],
        ),
      );
    });
  }

  @override
  void dispose() {
    _panicChannel?.sink.close();
    _breakChannel?.sink.close();
    _channel?.sink.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GetBuilder<Deshboard>(
      initState: (v) {
        if (controller.totalEarningModel == null) controller.GetotalEarning();
        if (controller.driverDetailsModel == null) controller.driverDetail();
        if (controller.jobStatusCheckModel == null) controller.jobStatusCheck();
        if (controller.currentFeatures == null) controller.GetDriverFeature();
        if (controller.todayEarningModel == null) controller.GettodayEarning();
      },
      builder: (controller) {
        final bool isInitialDashboardLoading =
            (controller.getDriverLoader.value && controller.driverDetailsModel == null) ||
            (controller.todayEarningLoader.value && controller.todayEarningModel == null);
        return isInitialDashboardLoading
            ? const Center(child: CircularProgressIndicator())
            : Container(
          color: Colors.white,
          child: Column(
            children: [
              // App Bar / Top Section
              Container(
                color: const Color.fromARGB(255, 91, 19, 128),
                padding: const EdgeInsets.only(top: 10, left: 20, right: 20, bottom: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Driver Dashboard',
                      style: gilroySemiBold(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              title: const Row(
                                children: [
                                  Icon(Icons.logout, color: Colors.redAccent),
                                  SizedBox(width: 10),
                                  Text("Logout", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                                ],
                              ),
                              content: const Text("Are you sure you want to logout?", style: TextStyle(fontSize: 16)),
                              actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  style: TextButton.styleFrom(
                                    backgroundColor: Colors.grey.shade200,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                  ),
                                  child: const Text("No", style: TextStyle(color: Colors.black87, fontSize: 16)),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    controller.logOutConfirmation();
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.redAccent,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                    elevation: 2,
                                  ),
                                  child: const Text("Yes", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            );
                          },
                        );
                      },

                      child: Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.redAccent,
                          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3))],
                        ),
                        padding: const EdgeInsets.all(10),
                        child: const Icon(Icons.power_settings_new, size: 28, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),

              // Profile & Location Section
              Container(
                padding: const EdgeInsets.only(top: 10, bottom: 10, left: 17, right: 17),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundImage: (controller.driverDetailsModel?.driver?.image != null && controller.driverDetailsModel!.driver!.image.toString().isNotEmpty)
                              ? NetworkImage(controller.driverDetailsModel!.driver!.image.toString())
                              : null,
                        ),
                        const SizedBox(width: 15),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Welcome Back !', style: gilroyBold(fontSize: 17, fontWeight: FontWeight.bold, color: theme.textTheme.bodyMedium!.color)),
                            Text(controller.driverDetailsModel?.driver?.username ?? "Guest", style: gilroyMedium(fontSize: 15, color: theme.textTheme.bodyMedium!.color)),
                            Row(
                              children: [
                                const Icon(Icons.badge_outlined),
                                Text(controller.driverDetailsModel?.driver?.rank?.toString() ?? "0", style: gilroyMedium(fontSize: 13, color: theme.textTheme.bodyMedium!.color)),
                                const SizedBox(width: 30),
                                Icon(Icons.assignment, color: theme.textTheme.bodyMedium!.color),
                                Obx(() => Text(
                                  amountController.hideAmount.value
                                      ? "*****"
                                      : (controller.todayEarningModel?.driverEarning?.todayEarning?.toString() ?? "100"),
                                  style: gilroyMedium(fontSize: 13, color: theme.textTheme.bodyMedium!.color),
                                )),
                              ],
                            ),
                          ],
                        ),
                        const Spacer(),
                        Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              GestureDetector(
                                onTap: () => callPassenger('01424202020'),
                                child: const CircleAvatar(
                                  radius: 18,
                                  backgroundColor: Colors.green,
                                  child: Icon(Icons.call, color: Colors.white, size: 24),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text("Office", style: gilroyMedium(fontSize: 12, color: theme.textTheme.bodyMedium!.color)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        SizedBox(width: 20,),
                        const Icon(Icons.location_on, size: 25, color: Colors.green),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            currentZone.isNotEmpty
                                ? "Zone: $currentZone"
                                : (controller.driverDetailsModel?.driver?.zone != null &&
                                        controller.driverDetailsModel!.driver!.zone.toString().isNotEmpty)
                                    ? "Zone: ${controller.driverDetailsModel!.driver!.zone}"
                                    : (Api().sp.read('last_known_zone') != null &&
                                            Api().sp.read('last_known_zone').toString().isNotEmpty)
                                        ? "Zone: ${Api().sp.read('last_known_zone')}"
                                        : "Zone: Getting Zone...",
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: gilroyBold(fontSize: 14, color: theme.textTheme.bodyMedium!.color),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                      decoration: BoxDecoration(
                        color: theme.inputDecorationTheme.fillColor,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.timer, color: Colors.green, size: 25),
                          const SizedBox(width: 10),
                          Obx(() => Text(
                            timerController.formatTime(timerController.seconds.value),
                            style: gilroyMedium(fontSize: 15, color: theme.textTheme.bodyMedium!.color),
                          )),
                          const Spacer(),
                          const Icon(Icons.grid_view, color: Color.fromARGB(255, 91, 19, 128)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              _buildOnlineToggle(),

              // Grid Buttons Section
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 5.0),
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    children: [
                      GestureDetector(
                        onTap: () => Get.toNamed(Routes.DeshBoardMessageScreen),
                        onDoubleTap: () => Get.toNamed(Routes.DeshBoardMessageScreen),
                        child: Obx(() {
                          final chatCtrl = Get.isRegistered<DriverChatController>()
                              ? Get.find<DriverChatController>()
                              : null;
                          final hasUnread = (chatCtrl?.totalUnreadCount.value ?? 0) > 0;
                          return _buildDashboardButton(
                            Icons.email,
                            'Messages',
                            badge: hasUnread,
                          );
                        }),
                      ),
                      GestureDetector(
                        onTap: () => _navigateWithTileLoader(
                          'Booking',
                          () async {
                            await controller.jobStatusCheck();
                          },
                          () => Get.toNamed(Routes.BookingScreen),
                        ),
                        child: controller.jobStatusCheckModel?.hasActiveBooking == true
                            ? _buildDashboardButton(
                                Icons.task_alt,
                                'Booking',
                                badge: true,
                                isLoading: _loadingTile == 'Booking',
                              )
                            : _buildDashboardButton(
                                Icons.task_alt,
                                'Booking',
                                isLoading: _loadingTile == 'Booking',
                              ),
                      ),

                      // BREAK BUTTON (Priority sequence + Dynamic Red/Blue color with 2-Sec Auto Reset)
                      GestureDetector(
                        onTap: () {
                          // _socketHideBreak is pre-loaded from API on login and overridden by socket in real time
                          final bool hideBreak = _socketHideBreak ?? false;
                          print("Break Check → hideBreak: $hideBreak");

                          if (hideBreak) {
                            BotToast.showSimpleNotification(
                              title: "Permission Denied",
                              backgroundColor: Colors.redAccent,
                              titleStyle: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              duration: const Duration(seconds: 3),
                            );
                            return;
                          }

                          // 🔥 State ko instantly Active (Red) karein
                          setState(() {
                            isBreakActive = true;
                          });

                          controller.onBreakApi();

                          // 🔥 2 seconds ke baad state automatically false (Blue) ho jayegi
                          Future.delayed(const Duration(seconds: 2), () {
                            if (mounted) {
                              setState(() {
                                isBreakActive = false;
                              });
                              print("2 Seconds Timer: Manual break active status reset to false.");
                            }
                          });
                        },
                        child: _buildDashboardButton(
                          Icons.coffee,
                          "Break",
                          active: isBreakActive,
                          isBreakButton: true, // Break Button trigger
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Get.to( SettingsScreen()),
                        child: _buildDashboardButton(Icons.settings, 'Settings'),
                      ),
                      GestureDetector(
                        onTap: () => _navigateWithTileLoader(
                          'Plots',
                          preloadPlotData,
                          () => Get.toNamed(Routes.PlotScreen),
                        ),
                        child: _buildDashboardButton(
                          Icons.north_east,
                          'Plots',
                          check: true,
                          isLoading: _loadingTile == 'Plots',
                        ),
                      ),

                      // PANIC BUTTON (Smart check implemented)
                      GestureDetector(
                        onTap: () async {
                          bool hidePanic = false;

                          // _socketHidePanic is pre-loaded from API on login and overridden by socket in real time
                          hidePanic = _socketHidePanic ?? false;
                          print("Panic Check → hidePanic: $hidePanic");

                          if (hidePanic) {
                            BotToast.showSimpleNotification(
                              title: "Permission Denied",
                              backgroundColor: Colors.redAccent,
                              titleStyle: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              duration: const Duration(seconds: 3),
                            );
                          } else {
                            bool newStatus = !isPanicActive;
                            setState(() {
                              isPanicActive = newStatus;
                            });
                            await controller.panicApi(newStatus);
                          }
                        },
                        child: _buildDashboardButton(Icons.warning, 'Panic', active: isPanicActive),
                      ),

                      // GestureDetector(
                      //   child: _buildDashboardButton(null, 'Multi Job', imagePath: 'assets/car-sharing.png'),
                      // ),
                      GestureDetector(
                        onTap: () => _navigateWithTileLoader(
                          'Statistics',
                          preloadStatisticsData,
                          () => Get.to(() => const StaticticsScreen()),
                        ),
                        child: _buildDashboardButton(
                          null,
                          "Statistics",
                          imagePath: 'assets/static.png',
                          isLoading: _loadingTile == 'Statistics',
                        ),
                      ),
                      GestureDetector(
                        child: _buildDashboardButton(null, 'Flag Down', imagePath: 'assets/flagDown2.png'),
                      ),
                      // GestureDetector(
                      //   child: _buildDashboardButton(null, "Driver Pay", imagePath: 'assets/driverpay.png'),
                      // ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // 🔥 THEEK KIYA GAYA HISA: isBreakButton par active hone par RED aur inactive hone par BLUE (Colors.blue) hoga!
  Widget _buildDashboardButton(
      IconData? icon,
      String title, {
        String? imagePath,
        bool badge = false,
        bool check = false,
        bool active = false,
        bool isBreakButton = false,
        bool isLoading = false,
      }) {

    Color buttonColor;
    if (isBreakButton) {
      // ✅ Active (true) par RED, Inactive (false) hone par BLUE!
      buttonColor = active ? Colors.red : const Color.fromARGB(255, 91, 19, 128);
    } else {
      buttonColor = active ? Colors.red : const Color.fromARGB(255, 91, 19, 128);
    }

    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: buttonColor, // Dynamic color successfully applied
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isLoading)
                  const SizedBox(
                    height: 40,
                    width: 40,
                    child: Center(child: ButtonLoadingSpinner(size: 28)),
                  )
                else if (imagePath != null)
                  Image.asset(imagePath, height: 40, width: 40, fit: BoxFit.contain)
                else if (icon != null)
                  Icon(icon, color: Colors.white, size: 40),
                const SizedBox(height: 10),
                Text(title, style: gilroyMedium(color: Colors.white, fontSize: 15)),
              ],
            ),
          ),
        ),
        if (badge)
          const Positioned(
            top: 10,
            right: 10,
            child: CircleAvatar(
              radius: 8,
              backgroundColor: Colors.green,
              child: Text('', style: TextStyle(fontSize: 10, color: Colors.white)),
            ),
          ),
        if (check)
          const Positioned(
            top: 10,
            right: 10,
            child: CircleAvatar(
              radius: 8,
              backgroundColor: Colors.white,
              child: Icon(Icons.check, size: 12, color: Color.fromARGB(255, 91, 19, 128)),
            ),
          ),
      ],
    );
  }
}
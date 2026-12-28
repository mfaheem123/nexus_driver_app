// import 'package:driver_app_alpha/Component/booking_card.dart';
// import 'package:driver_app_alpha/Component/textStyle.dart';
// import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/controller/bottamNavController.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// import '../../DriverDeshboard/DriverDeshboard/controller/controller.dart';
//
// class JobDetailsScreen extends StatelessWidget {
//   JobDetailsScreen({super.key});
//
//   final bottamNavController controller =
//   Get.put(bottamNavController());
//
//   final Deshboard _deshboard =
//   Get.put(Deshboard());
//
//
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//
//     return GetBuilder<bottamNavController>(
//       builder: (controller) {
//         return Scaffold(
//           appBar: AppBar(
//             leading: Icon(Icons.arrow_back,
//             color: Color.fromARGB(255, 91, 19, 128),
//             ),
//             toolbarHeight: 65,
//             centerTitle: true,
//             title: Text(
//               'JOB DETAILS',
//               style: gilroySemiBold(
//                 color: Colors.white,
//                 fontSize: 25,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             backgroundColor: const Color.fromARGB(255, 91, 19, 128),
//           ),
//
//           body: Column(
//             children: [
//
//               /// -------- Profile Header --------
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 child: Row(
//                   children: [
//
//                     CircleAvatar(
//                       radius: 30,
//                       backgroundImage: NetworkImage(_deshboard.driverDetailsModel!.driver!.image.toString() ),
//                       // AssetImage('assets/profile.jpg'),
//                     ),
//                     // CircleAvatar(
//                     //   radius: 25,
//                     //   backgroundImage: AssetImage('assets/profile.jpg'),
//                     // ),
//                     const SizedBox(width: 10),
//                     const Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // Text("Hi, John",
//                         //     style: TextStyle(fontWeight: FontWeight.bold)),
//                         Text(
//                           "Congratulation, You have done your job.",
//                           style: TextStyle(fontSize: 13),
//                         ),
//                         Text(
//                           "Here you have your job details",
//                           style: TextStyle(fontSize: 13),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//
//               /// -------- Date Filter --------
//               Padding(
//                 padding:
//                 const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
//                 child: DropdownButtonFormField<int>(
//                   value: controller.selectedDays,
//                   items: const [
//                     DropdownMenuItem(value: 7, child: Text("Last 7 Days")),
//                     DropdownMenuItem(value: 15, child: Text("Last 15 Days")),
//                     DropdownMenuItem(value: 30, child: Text("Last 30 Days")),
//                   ],
//                   onChanged: (value) {
//                     if (value != null) {
//                       controller.driverDetail(value);
//                     }
//                   },
//                   decoration: InputDecoration(
//                     hintText: "Select Days",
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                   ),
//                 ),
//               ),
//
//               /// -------- Loader --------
//               if (controller.jobHistoryLoader.value)
//                 const Expanded(
//                   child: Center(child: CircularProgressIndicator()),
//                 )
//
//               /// -------- Job List --------
//               else
//                 Expanded(
//                   child: controller.jobHistoryModel?.bookings == null ||
//                       controller.jobHistoryModel!.bookings!.isEmpty
//                       ? const Center(child: Text("No Jobs Found"))
//                       : ListView.builder(
//                     padding: const EdgeInsets.all(10),
//                     itemCount:
//                     controller.jobHistoryModel!.bookings!.length,
//                     itemBuilder: (context, index) {
//                       final booking =
//                       controller.jobHistoryModel!.bookings![index];
//
//                       final String via1 =
//                       booking.viapoints != null &&
//                           booking.viapoints!.isNotEmpty
//                           ? booking.viapoints![0].toString()
//                           : "";
//
//                       final String via2 =
//                       booking.viapoints != null &&
//                           booking.viapoints!.length > 1
//                           ? booking.viapoints![1].toString()
//                           : "";
//
//                       return Card(
//                         elevation: 3,
//                         margin: const EdgeInsets.only(bottom: 10),
//                         child: Padding(
//                           padding: const EdgeInsets.all(12),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//
//                               /// Pickup
//                               _locationRow(
//                                 icon: Icons.location_on,
//                                 text: booking.pickup ?? "N/A",
//                                 color: Colors.green,
//                               ),
//
//                               /// VIA 1
//                               if (via1.isNotEmpty)
//                                 _locationRow(
//                                   icon: Icons.more_horiz,
//                                   text: via1,
//                                   color: Colors.orange,
//                                 )
//                               else
//                                 const SizedBox.shrink(),
//
//                               /// VIA 2
//                               if (via2.isNotEmpty)
//                                 _locationRow(
//                                   icon: Icons.more_horiz,
//                                   text: via2,
//                                   color: Colors.orange,
//                                 )
//                               else
//                                 const SizedBox.shrink(),
//
//                               /// Dropoff
//                               _locationRow(
//                                 icon: Icons.flag,
//                                 text: booking.dropoff ?? "N/A",
//                                 color: Colors.red,
//                               ),
//
//                               const SizedBox(height: 8),
//                               const Divider(),
//
//                               /// Date + Fare
//                               Row(
//                                 mainAxisAlignment:
//                                 MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Text(
//                                     booking.pickupDate ?? "",
//                                     style:
//                                     const TextStyle(fontSize: 12),
//                                   ),
//                                   Text(
//                                     "Fare : ${booking.totalCharges ?? '0'}£",
//                                     style: const TextStyle(
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                 ),
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   /// -------- Reusable Location Row (RenderFlex Safe) --------
//   Widget _locationRow({
//     required IconData icon,
//     required String text,
//     required Color color,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 4),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(icon, size: 18, color: color),
//           const SizedBox(width: 6),
//           Expanded(
//             child: Text(
//               text,
//               maxLines: 2,
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
//
import 'package:driver_app_alpha/Component/booking_card.dart';
import 'package:driver_app_alpha/Component/textStyle.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/controller/bottamNavController.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../DriverDeshboard/DriverDeshboard/controller/controller.dart';

class JobDetailsScreen extends StatelessWidget {
  JobDetailsScreen({super.key});

  final bottamNavController controller = Get.put(bottamNavController());
  final Deshboard _deshboard = Get.put(Deshboard());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GetBuilder<bottamNavController>(
      init: controller,
      initState: (_) {
        controller.driverDetail(controller.selectedDays);
      },
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(
            leading: const Icon(
              Icons.arrow_back,
              color: Color.fromARGB(255, 91, 19, 128),
            ),
            toolbarHeight: 65,
            centerTitle: true,
            title: Text(
              'JOB DETAILS',
              style: gilroySemiBold(
                color: Colors.white,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: const Color.fromARGB(255, 91, 19, 128),
          ),
          body: Column(
            children: [
              /// -------- Profile Header --------
              Container(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundImage: NetworkImage(
                        _deshboard.driverDetailsModel?.driver?.image?.toString() ?? "",
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Congratulation, You have done your job.",
                          style: TextStyle(fontSize: 13),
                        ),
                        Text(
                          "Here you have your job details",
                          style: TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              /// -------- Date Filter --------
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
                child: DropdownButtonFormField<int>(
                  key: ValueKey(controller.selectedDays),
                  value: controller.selectedDays,
                  dropdownColor: Colors.white,
                  iconEnabledColor: Colors.white,
                  iconDisabledColor: Colors.white,
                  icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 24),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  selectedItemBuilder: (BuildContext context) {
                    return const [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Last 7 Days",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Last 15 Days",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Last 30 Days",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ];
                  },
                  items: [
                    DropdownMenuItem(
                      value: 7,
                      child: controller.selectedDays == 7
                          ? Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color.fromARGB(255, 91, 19, 128),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                "Last 7 Days",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            )
                          : const Text(
                              "Last 7 Days",
                              style: TextStyle(
                                color: Colors.black87,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                    ),
                    DropdownMenuItem(
                      value: 15,
                      child: controller.selectedDays == 15
                          ? Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color.fromARGB(255, 91, 19, 128),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                "Last 15 Days",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            )
                          : const Text(
                              "Last 15 Days",
                              style: TextStyle(
                                color: Colors.black87,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                    ),
                    DropdownMenuItem(
                      value: 30,
                      child: controller.selectedDays == 30
                          ? Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color.fromARGB(255, 91, 19, 128),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                "Last 30 Days",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            )
                          : const Text(
                              "Last 30 Days",
                              style: TextStyle(
                                color: Colors.black87,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      controller.driverDetail(value);
                    }
                  },
                  decoration: InputDecoration(
                    hintText: "Select Days",
                    hintStyle: const TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: const Color.fromARGB(255, 91, 19, 128),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Colors.white, width: 1.2),
                    ),
                  ),
                ),
              ),

              /// -------- Loader --------
              if (controller.jobHistoryLoader.value)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )

              /// -------- Job List --------
              else
                Expanded(
                  child: controller.jobHistoryModel?.bookings == null ||
                      controller.jobHistoryModel!.bookings!.isEmpty
                      ? const Center(child: Text("No Jobs Found"))
                      : ListView.builder(
                    padding: const EdgeInsets.all(10),
                    itemCount: controller.jobHistoryModel!.bookings!.length,
                    itemBuilder: (context, index) {
                      final booking = controller.jobHistoryModel!.bookings![index];

                      // Safe extraction with smart fallback
                      final String via1 = booking.viapoints != null && booking.viapoints!.isNotEmpty
                          ? _getViaAddress(booking.viapoints![0])
                          : "";

                      final String via2 = booking.viapoints != null && booking.viapoints!.length > 1
                          ? _getViaAddress(booking.viapoints![1])
                          : "";

                      return Card(
                        elevation: 3,
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              /// Pickup
                              _locationRow(
                                icon: Icons.location_on,
                                text: booking.pickup ?? "N/A",
                                color: Colors.green,
                              ),

                              /// VIA 1
                              if (via1.isNotEmpty)
                                _locationRow(
                                  icon: Icons.more_horiz,
                                  text: via1,
                                  color: Colors.orange,
                                )
                              else
                                const SizedBox.shrink(),

                              /// VIA 2
                              if (via2.isNotEmpty)
                                _locationRow(
                                  icon: Icons.more_horiz,
                                  text: via2,
                                  color: Colors.orange,
                                )
                              else
                                const SizedBox.shrink(),

                              /// Dropoff
                              _locationRow(
                                icon: Icons.flag,
                                text: booking.dropoff ?? "N/A",
                                color: Colors.red,
                              ),

                              const SizedBox(height: 8),
                              const Divider(),

                              /// Date + Fare
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    booking.pickupDate ?? "",
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  Text(
                                    "Fare : ${booking.totalCharges ?? '0'}£",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  /// -------- Reusable Location Row --------
  Widget _locationRow({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  /// -------- Smart Helper Function --------
  String _getViaAddress(dynamic viaPoint) {
    if (viaPoint == null) return "";

    if (viaPoint is Map) {
      // 1. Sabse pehle aam keys check karega
      final commonKeys = ['address', 'name', 'location', 'viapoint', 'text', 'title', 'pickup', 'dropoff'];
      for (var key in commonKeys) {
        if (viaPoint[key] != null && viaPoint[key].toString().trim().isNotEmpty) {
          return viaPoint[key].toString();
        }
      }

      // 2. Fallback: Agar koi key match na ho, to pure Map me se pehla lamba text utha lega (jo id/lat/lng na ho)
      for (var value in viaPoint.values) {
        if (value != null && value is String && value.trim().length > 5) {
          return value.toString();
        }
      }
    }

    // 3. Agar direct string format me hi hai to direct return karega
    return viaPoint.toString();
  }
}
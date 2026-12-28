// import 'package:driver_app_alpha/Component/color.dart';
// import 'package:driver_app_alpha/Component/textStyle.dart';
// import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/Booking_Widget/declined.dart';
// import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/Booking_Widget/fob.dart';
// import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/Booking_Widget/future.dart';
// import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/Booking_Widget/missed.dart';
// import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/Booking_Widget/past.dart';
// import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/Booking_Widget/present.dart';
// import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/DriverDeshboard/controller/controller.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// class Booking_Screen extends StatefulWidget {
//   const Booking_Screen({super.key});
//
//   @override
//   State<Booking_Screen> createState() => _Booking_ScreenState();
// }
//
// class _Booking_ScreenState extends State<Booking_Screen> {
//   Deshboard controller = Get.isRegistered<Deshboard>()
//       ? Get.find<Deshboard>()
//       : Get.put(Deshboard());
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     return GetBuilder(
//       initState: (v){
//         controller.jobStatusCheck();
//       },
//       builder: (context) {
//         return controller.jobStatusCheckModel==null?CircularProgressIndicator():Scaffold(
//           appBar: AppBar(
//             toolbarHeight: 80,
//             leading: IconButton(
//               onPressed: () {
//                 Get.back();
//               },
//               icon: const Icon(
//                 Icons.arrow_back,
//                 size: 25,
//                 color: DynamicColors.whiteColor,
//               ),
//             ),
//             backgroundColor: const Color.fromARGB(255, 91, 19, 128),
//             title: Text(
//               'Bookings',
//               style: gilroySemiBold(
//                 color: Colors.white,
//                 fontSize: 25,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             centerTitle: true,
//           ),
//           body: Padding(
//             padding: const EdgeInsets.only(left: 15.0, right: 15.0, top: 30.0),
//             child: GridView.builder(
//               scrollDirection: Axis.vertical,
//               physics: const BouncingScrollPhysics(),
//               shrinkWrap: true,
//               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 2,
//                 crossAxisSpacing: 15,
//                 mainAxisSpacing: 15,
//               ),
//               itemCount: 6,
//               itemBuilder: (context, index) {
//                 return Container(
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(20.0),
//                     color: theme.inputDecorationTheme.fillColor,
//                   ),
//                   // alignment: Alignment.center,
//                   child: GestureDetector(
//                     behavior: HitTestBehavior.opaque,
//                     onTap: () {
//                       final tappedText = CardText.allText[index];
//                       if (tappedText == "Present") {
//                         Get.to(() => const PresentScreen());
//                       } else if (tappedText == "Past") {
//                         Get.to(() => PastScreen());
//                       } else if (tappedText == "Future") {
//                         Get.to(() => const FutureScreen());
//                       } else if (tappedText == "FOB") {
//                         Get.to(() => const FobSreen());
//                       } else if (tappedText == "Missed") {
//                         Get.to(() => const MissedScreen());
//                       } else if (tappedText == "Declined") {
//                         Get.to(() => const DeclinedScreen());
//                       }
//                     },
//                     child: CardButton(
//                       CardText.allText[index],
//                       CardIcons.allIcons[index],
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//         );
//       }
//     );
//   }
//
//   Widget CardButton(String titile, IconData Cicon) {
//     return Padding(
//       padding: EdgeInsets.all(15.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//
//         children: [
//           Text(
//             titile,
//             style: gilroySemiBold(
//               color: const Color.fromARGB(204, 131, 25, 184),
//               fontWeight: FontWeight.bold,
//               fontSize: 20,
//             ),
//           ),
//           Divider(thickness: 3, endIndent: 120, indent: 4.5),
//           const Spacer(),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.end,
//             children: [
//               Container(
//                 decoration: BoxDecoration(
//                   border: BoxBorder.fromLTRB(
//                     left: const BorderSide(
//                       color: Color.fromARGB(255, 91, 19, 128),
//                       width: 1.0,
//                     ),
//                     bottom: const BorderSide(
//                       color: Color.fromARGB(255, 91, 19, 128),
//                       width: 1.0,
//                     ),
//                   ),
//                   //  BoxBorder.fromBorderSide(BorderSide(color: Colors.black))
//                 ),
//                 child: Icon(Cicon, size: 35, color: DynamicColors.greenColor),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// //   Card k under jo text or icon arha hai wo hai ye
//
// class CardIcons {
//   static const IconData present = Icons.calendar_month;
//   static const IconData past = Icons.calendar_month;
//   static const IconData futureIcon = Icons.calendar_month;
//   static const IconData fOB = Icons.calendar_month;
//   static const IconData missed = Icons.calendar_month;
//   static const IconData declined = Icons.calendar_month;
//
//   static const List<IconData> allIcons = [
//     present,
//     past,
//     futureIcon,
//     fOB,
//     missed,
//     declined,
//   ];
// }
//
// class CardText {
//   static const String present = "Present";
//   static const String past = "Past";
//   static const String futurE = "Future";
//   static const String fOB = "FOB";
//   static const String missed = "Missed";
//   static const String declined = "Declined";
//
//   static const List<String> allText = [
//     present,
//     past,
//     futurE,
//     fOB,
//     missed,
//     declined,
//   ];
// }


import 'package:bot_toast/bot_toast.dart';
import 'package:driver_app_alpha/Component/color.dart';
import 'package:driver_app_alpha/Component/preload_navigation.dart';
import 'package:driver_app_alpha/Component/textStyle.dart';
import 'package:driver_app_alpha/Component/Network/API.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/Booking_Widget/declined.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/Booking_Widget/fob.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/Booking_Widget/future.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/Booking_Widget/missed.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/Booking_Widget/past.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/Booking_Widget/present.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/DriverDeshboard/controller/controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../routes/app_pages.dart';

class Booking_Screen extends StatefulWidget {
  const Booking_Screen({super.key});

  @override
  State<Booking_Screen> createState() => _Booking_ScreenState();
}

class _Booking_ScreenState extends State<Booking_Screen> {
  Deshboard controller = Get.isRegistered<Deshboard>()
      ? Get.find<Deshboard>()
      : Get.put(Deshboard());
  String? _loadingCard;

  Future<void> _openCardWithLoader(
    String cardName,
    Future<void> Function() action,
  ) async {
    if (_loadingCard != null) return;
    setState(() => _loadingCard = cardName);
    try {
      await action();
    } catch (e) {
      BotToast.showText(text: 'Error: $e');
    } finally {
      if (mounted) {
        setState(() => _loadingCard = null);
      }
    }
  }

  /// Fetches the booking details to determine whether to navigate to the
  /// regular RideInfo screen or the FareMeter screen.
  Future<void> _openPresentBooking(String bookingId) async {
    await _openCardWithLoader('Present', () async {
      final response = await Api().get(
        'bookings/get-driver-customer-by-id/$bookingId',
      );

      if (response.statusCode == 200) {
        final booking = response.data?['booking'];
        final bool isFareMeter = booking?['fare_meter'] == true;
        final String vehicleTypeId =
            (booking?['vehicle_type_id'] ?? '').toString();

        await preloadBookingForRide(
          bookingId,
          loadMeterConfig: isFareMeter,
          vehicleTypeId: vehicleTypeId,
        );

        if (isFareMeter) {
          Get.offAllNamed(
            Routes.fareMeterScreen,
            arguments: {
              'booking_id': bookingId,
              'id': vehicleTypeId,
            },
          );
        } else {
          Get.offAllNamed(
            Routes.rideInfoScreen,
            arguments: {
              'booking_id': bookingId,
            },
          );
        }
      } else {
        BotToast.showText(text: 'Failed to load booking details. Please try again.');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GetBuilder<Deshboard>(
      initState: (v) {
        controller.jobStatusCheck();
      },
      builder: (context) {
        if (controller.jobStatusCheckModel == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 80,
            leading: IconButton(
              onPressed: () {
                Get.back();
              },
              icon: const Icon(
                Icons.arrow_back,
                size: 25,
                color: DynamicColors.whiteColor,
              ),
            ),
            backgroundColor: const Color.fromARGB(255, 91, 19, 128),
            title: Text(
              'Bookings',
              style: gilroySemiBold(
                color: Colors.white,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
          ),
          body: Padding(
            padding: const EdgeInsets.only(left: 15.0, right: 15.0, top: 30.0),
            child: GridView.builder(
              scrollDirection: Axis.vertical,
              physics: const BouncingScrollPhysics(),
              shrinkWrap: true,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
              ),
              itemCount: 6,
              itemBuilder: (context, index) {
                final tappedText = CardText.allText[index];

                // Only "Present" card turns red if hasBookingStatus is true
                bool isPresentCardRed = tappedText == "Present" &&
                    controller.jobStatusCheckModel!.hasActiveBooking!;

                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (tappedText == "Present") {
                      if (isPresentCardRed) {
                        final bookingId =
                            controller.jobStatusCheckModel!.bookingId ?? '';
                        if (bookingId.isNotEmpty) {
                          _openPresentBooking(bookingId);
                        } else {
                          BotToast.showText(text: 'Booking ID not found.');
                        }
                      } else {
                        BotToast.showText(text: 'You Don\'t Have Any Current Job');
                      }
                    } else if (tappedText == "Past") {
                      _openCardWithLoader('Past', () async {
                        await controller.GetPassBookings(navigate: false);
                        Get.to(() => PastScreen());
                      });
                    } else if (tappedText == "Future") {
                      _openCardWithLoader('Future', () async {
                        final futureCtrl = Get.isRegistered<FutureController>()
                            ? Get.find<FutureController>()
                            : Get.put(FutureController());
                        await futureCtrl.ensureLoaded();
                        Get.to(() => const FutureScreen());
                      });
                    } else if (tappedText == "FOB") {
                      _openCardWithLoader('FOB', () async {
                        await controller.fobHistory();
                        Get.to(() => FobSreen());
                      });
                    } else if (tappedText == "Missed") {
                      _openCardWithLoader('Missed', () async {
                        await controller.getMissBooking(navigate: false);
                        Get.to(() => MissedScreen());
                      });
                    } else if (tappedText == "Declined") {
                      _openCardWithLoader('Declined', () async {
                        await controller.declinedMissBooking(navigate: false);
                        Get.to(() => DeclinedScreen());
                      });
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20.0),
                      color: isPresentCardRed
                          ? Colors.green
                      // Color.fromARGB(204, 131, 25, 184)
                          : theme.inputDecorationTheme.fillColor,
                    ),
                    child: CardButton(
                      CardText.allText[index],
                      CardIcons.allIcons[index],
                      isPresentCardRed,
                      isLoading: _loadingCard == tappedText,
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget CardButton(
    String title,
    IconData cIcon,
    bool isPresentCardRed, {
    bool isLoading = false,
  }) {
    return Padding(
      padding: const EdgeInsets.all(15.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: gilroySemiBold(
              color: isPresentCardRed ? Colors.white : const Color.fromARGB(204, 131, 25, 184),
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          Divider(
            thickness: 3,
            endIndent: 120,
            indent: 4.5,
            color: isPresentCardRed ? Colors.white : const Color.fromARGB(204, 131, 25, 184),
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                decoration: const BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: Color.fromARGB(255, 91, 19, 128),
                      width: 1.0,
                    ),
                    bottom: BorderSide(
                      color: Color.fromARGB(255, 91, 19, 128),
                      width: 1.0,
                    ),
                  ),
                ),
                child: isLoading
                    ? Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: ButtonLoadingSpinner(
                          size: 25,
                          color: isPresentCardRed
                              ? Colors.white
                              : DynamicColors.greenColor,
                        ),
                      )
                    : Icon(
                        cIcon,
                        size: 35,
                        color: isPresentCardRed
                            ? Colors.white
                            : DynamicColors.greenColor,
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CardIcons {
  static const IconData present = Icons.calendar_month;
  static const IconData past = Icons.calendar_month;
  static const IconData futureIcon = Icons.calendar_month;
  static const IconData fOB = Icons.calendar_month;
  static const IconData missed = Icons.calendar_month;
  static const IconData declined = Icons.calendar_month;

  static const List<IconData> allIcons = [
    present,
    past,
    futureIcon,
    fOB,
    missed,
    declined,
  ];
}

class CardText {
  static const String present = "Present";
  static const String past = "Past";
  static const String futurE = "Future";
  static const String fOB = "FOB";
  static const String missed = "Missed";
  static const String declined = "Declined";

  static const List<String> allText = [
    present,
    past,
    futurE,
    fOB,
    missed,
    declined,
  ];
}
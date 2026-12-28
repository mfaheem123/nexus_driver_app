import 'package:driver_app_alpha/Component/booking_card.dart';
import 'package:driver_app_alpha/Component/color.dart';
import 'package:driver_app_alpha/Component/textStyle.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Booking/FareMeter/JobInvitationScreen.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/DriverDeshboard/controller/controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FobSreen extends StatelessWidget {
   FobSreen({super.key});
  final controller = Get.put(Deshboard());

  @override
  Widget build(BuildContext context) {
    if (controller.fobHistoryModel == null && !controller.fobHistoryLoader.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.fobHistory();
      });
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'Follow On Job',
          style: gilroySemiBold(
            color: Colors.white,
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 91, 19, 128),
        leading: IconButton(
          onPressed: () {
            Get.back();
          },
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),

      body: GetBuilder<Deshboard>(
        builder: (controller) {

          /// Loader
          if (controller.fobHistoryLoader.value) {
            return const Center(child: CircularProgressIndicator());
          }

          /// Empty Data
          if (controller.fobHistoryModel?.bookings == null ||
              controller.fobHistoryModel!.bookings!.isEmpty) {
            return const Center(child: Text("No Missed Bookings"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: controller.fobHistoryModel!.bookings!.length,
            itemBuilder: (context, index) {

              var booking = controller.fobHistoryModel!.bookings![index];
              /// Via Point 1
              String via1 = "";
              if (booking.viapoints != null && booking.viapoints!.isNotEmpty) {
                var v = booking.viapoints![0];
                via1 = v is Map ? (v["name"] ?? "") : v.toString();
              }

              /// Via Point 2
              String via2 = "";
              if (booking.viapoints != null && booking.viapoints!.length > 1) {
                var v = booking.viapoints![1];
                via2 = v is Map ? (v["name"] ?? "") : v.toString();
              }


              return Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CustomBookingCard(
                    PicUp_Location: booking.pickup ?? "",
                    status: booking.bookingStatus!.bookingStatus  ?? "",
                    Via_1_Location: via1,
                    Via_2_Location: via2,
                    Drop_of_Location: booking.dropoff ?? "",
                    bookingDate: booking.pickupDate ?? "",
                    fare: "Fare : ${booking.totalCharges ?? "0"}£",
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

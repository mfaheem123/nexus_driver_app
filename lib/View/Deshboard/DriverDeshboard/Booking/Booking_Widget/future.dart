import 'package:driver_app_alpha/Component/Network/API.dart';
import 'package:driver_app_alpha/Component/booking_card.dart';
import 'package:driver_app_alpha/Component/preload_navigation.dart';
import 'package:driver_app_alpha/Component/textStyle.dart';
import 'package:driver_app_alpha/Routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FutureController extends GetxController {
  var isLoading = false.obs;
  var futureBookings = <dynamic>[].obs;
  var openingBookingId = "".obs;
  Future<void>? _initialLoadFuture;

  @override
  void onInit() {
    super.onInit();
    _initialLoadFuture = fetchFutureBookings();
  }

  Future<void> ensureLoaded() async {
    if (_initialLoadFuture != null) {
      await _initialLoadFuture;
      return;
    }
    _initialLoadFuture = fetchFutureBookings();
    await _initialLoadFuture;
  }

  Future<void> fetchFutureBookings() async {
    try {
      isLoading.value = true;
      dynamic driverId = Api().sp.read('id');
      if (driverId == null || driverId.toString().isEmpty) {
        driverId = "177";
      }

      String url = "bookings/future-history/$driverId";
      var response = await Api().get(url);

      if (response != null && response.data != null) {
        dynamic responseData = response.data;
        if (responseData is Map && responseData['bookings'] != null) {
          futureBookings.value = List<dynamic>.from(responseData['bookings']);
        } else if (response is Map && response['bookings'] != null) {
          futureBookings.value = List<dynamic>.from(response['bookings']);
        }
      }
    } catch (e) {
      // Handled silently
    } finally {
      isLoading.value = false;
    }
  }
}

class FutureScreen extends StatelessWidget {
  const FutureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(FutureController());

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'Future Booking',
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
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (controller.futureBookings.isEmpty) {
          return RefreshIndicator(
            onRefresh: () => controller.fetchFutureBookings(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(height: MediaQuery.of(context).size.height * 0.3),
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.calendar_month_outlined,
                        size: 60,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "No Future Bookings",
                        style: gilroyMedium(
                          fontSize: 18,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => controller.fetchFutureBookings(),
          child: ListView.builder(
            padding: const EdgeInsets.all(10.0),
            itemCount: controller.futureBookings.length,
            itemBuilder: (context, index) {
              final booking = controller.futureBookings[index];

              // Via Points
              String via1 = "";
              String via2 = "";
              if (booking['viapoints'] != null && booking['viapoints'] is List) {
                final vias = booking['viapoints'] as List;
                if (vias.isNotEmpty) {
                  via1 = vias[0] is Map ? (vias[0]['name']?.toString() ?? "") : vias[0].toString();
                }
                if (vias.length > 1) {
                  via2 = vias[1] is Map ? (vias[1]['name']?.toString() ?? "") : vias[1].toString();
                }
              }

              // Pickup Date & Time
              String pickupDate = booking['pickup_date']?.toString() ?? "";
              String pickupTime = booking['pickup_time']?.toString() ?? "";
              String bookingDate = "$pickupDate $pickupTime".trim();
              if (bookingDate.isEmpty) {
                bookingDate = "N/A";
              }

              // Fare
              String fareVal = booking['total_charges']?.toString() ??
                  booking['fares']?.toString() ??
                  "0";

              // Status
              String status = "waiting";
              if (booking['booking_status'] != null && booking['booking_status'] is Map) {
                status = booking['booking_status']['booking_status']?.toString() ?? "waiting";
              }

              return Card(
                elevation: 3,
                borderOnForeground: true,
                child: InkWell(
                  onTap: () async {
                    final String id = booking['id']?.toString() ?? '';
                    if (id.isEmpty || controller.openingBookingId.value.isNotEmpty) {
                      return;
                    }
                    controller.openingBookingId.value = id;
                    try {
                      await preloadBookingForRide(id);
                      Get.toNamed(
                        Routes.rideInfoScreen,
                        arguments: {
                          'booking_id': id,
                        },
                      );
                    } finally {
                      controller.openingBookingId.value = "";
                    }
                  },
                  child: Obx(() {
                    final bool isOpening =
                        controller.openingBookingId.value ==
                            (booking['id']?.toString() ?? '');
                    return Stack(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: CustomBookingCard(
                            PicUp_Location:
                                booking['pickup']?.toString() ?? "Pick Up Location",
                            Via_1_Location: via1,
                            Via_2_Location: via2,
                            Drop_of_Location:
                                booking['dropoff']?.toString() ?? "Drop Of Location",
                            bookingDate: bookingDate,
                            fare: "Fare : $fareVal£",
                            status: status,
                          ),
                        ),
                        if (isOpening)
                          Positioned.fill(
                            child: Container(
                              color: Colors.black26,
                              child: const Center(
                                child: ButtonLoadingSpinner(
                                  color: Color.fromARGB(255, 91, 19, 128),
                                  size: 28,
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  }),
                ),
              );
            },
          ),
        );
      }),
    );
  }
}

import 'package:driver_app_alpha/Component/Network/API.dart';
import 'package:driver_app_alpha/Component/preload_navigation.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import '../../Routes/app_pages.dart';
import 'DriverDeshboard/Booking/FareMeter/RideInfoScreen.dart';
import 'DriverDeshboard/DriverDeshboard/controller/controller.dart';
import 'check_job_Model.dart';
import 'getNotificationModelByID.dart';

class Notificationcontroller extends GetxController {


  GetNotificationJobModelById? getNotificationJobModelById;


  GetJobBYNotification(String id)async{

    var response = await Api().get("bookings/get-driver-customer-by-id/${id}",);
    if (response.statusCode == 200) {
      getNotificationJobModelById = GetNotificationJobModelById.fromJson(response.data);
    }

    update();

  }


  CheckModel? checkModel;

  GetCheckModel(String id)async{

    var response = await Api().get("bookings/check-status/${id}",);
    if (response.statusCode == 200) {
      checkModel = CheckModel.fromJson(response.data);
    }

    update();

  }



  RxBool JobAcceptRejectLoader = false.obs;
  RxString activeAction = ''.obs;

  JobAcceptReject(int statusId, String jobId, bool? jobtype) async {
    JobAcceptRejectLoader.value = true;
    activeAction.value = statusId == 15 ? 'accept' : 'reject';

    try {
      final formData = {
        "booking_status_id": statusId,
      };

      final response = await Api().post(
        formData,
        "bookings/status/$jobId",
        auth: false,
        isProgressShow: true,
      );

      if (response != null && response.statusCode == 200) {
        print("✅ Job status updated successfully");

        /// 👇 ACCEPT
        if (statusId == 15) {
          await Get.find<TimerController>().goOnlineForJob();
          await preloadBookingForRide(jobId);
          if (jobtype == false) {
            Get.offAllNamed(
              Routes.rideInfoScreen,
              arguments: {
                'booking_id': jobId,
              },
            );
          } else {
            Get.offAllNamed(
              Routes.RideInfoFareMeter,
              arguments: {
                'booking_id': jobId,
              },
            );
          }
        }

        /// 👇 REJECT
        else if (statusId == 5) {
          Get.offAllNamed(Routes.driverDashboard);
        }
      }
    } finally {
      JobAcceptRejectLoader.value = false;
      activeAction.value = '';
    }
  }
  JobFuture(int statusId, String jobId, bool? jobtype) async {
    JobAcceptRejectLoader.value = true;
    activeAction.value = statusId == 15 ? 'accept' : 'reject';

    try {
      final formData = {
        "booking_status_id": statusId,
      };

      final response = await Api().post(
        formData,
        "bookings/status/$jobId",
        auth: false,
        isProgressShow: true,
      );

      if (response != null && response.statusCode == 200) {
        print("✅ Job status updated successfully");
        Get.offAllNamed(Routes.driverDashboard);
      }
    } finally {
      JobAcceptRejectLoader.value = false;
      activeAction.value = '';
    }
  }
  JobMissied(int statusId, String jobId,bool? jobtype) async {

    JobAcceptRejectLoader.value = true;

    final formData = {
      "booking_status_id": statusId,
    };

    final response = await Api().post(
      formData,
      "bookings/status/$jobId",
      auth: false,
    );

    if (response.statusCode == 200) {
      print("✅ Job status updated successfully");
      //
      // /// 👇 ACCEPT
      // if (statusId == 15) {
      //   if(jobtype == false){
      //
      //     Get.offAllNamed(
      //       Routes.rideInfoScreen,
      //       arguments: {
      //         'booking_id': jobId,
      //       },
      //     );
      //   }
      //   else
      //   {
      //     // Get.toNamed(Routes.fareMeterScreen);
      //     Get.offAllNamed(
      //       Routes.RideInfoFareMeter,
      //       arguments: {
      //         'booking_id': jobId,
      //       },
      //     );
      //   }
      //
      //
      // }

      /// 👇 REJECT
      // else if (statusId == 5) {
      Get.offAllNamed(Routes.driverDashboard);
      // }
    }

    JobAcceptRejectLoader.value = false;
  }
  JobAcceptRejectfoolowon(int statusId, String jobId, bool? jobtype) async {
    JobAcceptRejectLoader.value = true;
    activeAction.value = statusId == 15 ? 'accept' : 'reject';

    try {
      final formData = {
        "booking_status_id": statusId,
      };

      final response = await Api().post(
        formData,
        "bookings/status/$jobId",
        auth: false,
        isProgressShow: true,
      );

      if (response != null && response.statusCode == 200) {
        print("✅ Job status updated successfully");
        Get.back();
      }
    } finally {
      JobAcceptRejectLoader.value = false;
      activeAction.value = '';
    }
  }


  GetFobStatus(String driverId) async {
    try {
      // API call bilkul aapke pattern par
      var response = await Api().get("bookings/driver-fob/$driverId");

      if (response.statusCode == 200) {
        // Direct response data check kar rahe hain (ya aap model bhi bana sakte hain)
        bool isFob = response.data['fob'] ?? false;
        String? newBookingId = response.data['booking_id']?.toString();

        if (isFob == true && newBookingId != null) {
          await preloadBookingForRide(newBookingId);
          // Agar FOB true hai toh naye safar par bhejein
          Get.offAllNamed(
            Routes.RideInfoFareMeter,
            arguments: {
              'booking_id': newBookingId,
            },
          );
        }
      }
    } catch (e) {
      print("FOB Check Error: $e");
    }

    update(); // UI refresh ke liye agar koi loading state dikhani ho
  }

}
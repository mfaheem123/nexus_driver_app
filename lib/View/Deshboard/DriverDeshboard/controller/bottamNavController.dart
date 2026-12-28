import 'dart:async';
import 'dart:convert';

import 'package:driver_app_alpha/Component/Network/API.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/model/jobHistoryModel.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../../Location/location_controller.dart';

class bottamNavController extends GetxController {
  JobHistoryModel? jobHistoryModel;
  RxBool jobHistoryLoader = false.obs;

  int selectedDays = 7; // default 7 days

  @override
  void onInit() {
    super.onInit();
    driverDetail(selectedDays);
  }

  Future<void> driverDetail(int days) async {
    selectedDays = days;
    jobHistoryLoader(true);
    update();

    var response = await Api().get(
      'bookings/getbydriverid/${Api().sp.read('id')}?lastdays=$days',
      auth: true,
    );

    if (response.statusCode == 200) {
      jobHistoryModel = JobHistoryModel.fromJson(response.data);
    }

    jobHistoryLoader(false);
    update();
  }
}
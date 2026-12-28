import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../Component/Network/API.dart';

class StatisticsController extends GetxController {
  // Dates
  var startDate = Rx<DateTime>(DateTime(DateTime.now().year, DateTime.now().month, 1));
  var endDate = Rx<DateTime>(DateTime.now());

  var startDateController = TextEditingController().obs;
  var endDateController = TextEditingController().obs;

  // Payment Types
  var paymentTypes = <Map<String, dynamic>>[].obs;
  var selectedPaymentTypeId = "all".obs;

  // Loading States
  var isLoadingPaymentTypes = false.obs;
  var isLoadingStatistics = false.obs;

  // Statistics Data
  var summaryCards = <String, dynamic>{}.obs;
  var totals = <String, dynamic>{}.obs;
  var bookingsList = <dynamic>[].obs;

  Future<void>? _initialLoadFuture;

  @override
  void onInit() {
    super.onInit();
    _initDates();
    _initialLoadFuture = Future.wait([
      fetchPaymentTypes(),
      fetchStatistics(),
    ]);
  }

  /// Ensures initial payment types and statistics are loaded without duplicate calls.
  Future<void> ensureLoaded() async {
    if (_initialLoadFuture != null) {
      await _initialLoadFuture;
      return;
    }
    _initialLoadFuture = Future.wait([
      fetchPaymentTypes(),
      fetchStatistics(),
    ]);
    await _initialLoadFuture;
  }

  void _initDates() {
    startDateController.value.text = formatDate(startDate.value);
    endDateController.value.text = formatDate(endDate.value);
  }

  String formatDate(DateTime date) {
    String year = date.year.toString();
    String month = date.month.toString().padLeft(2, '0');
    String day = date.day.toString().padLeft(2, '0');
    return "$year-$month-$day";
  }

  Future<void> pickStartDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: startDate.value,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (pickedDate != null) {
      startDate.value = pickedDate;
      startDateController.value.text = formatDate(pickedDate);
    }
  }

  Future<void> pickEndDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: endDate.value,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (pickedDate != null) {
      endDate.value = pickedDate;
      endDateController.value.text = formatDate(pickedDate);
    }
  }

  Future<void> fetchPaymentTypes() async {
    try {
      isLoadingPaymentTypes.value = true;
      var response = await Api().get("enumerations/payment-types/");
      
      List<Map<String, dynamic>> loadedTypes = [
        {"id": "all", "name": "Select Type"}
      ];

      if (response != null && response.data != null) {
        var data = response.data;
        List<dynamic>? list;
        if (data is Map && data.containsKey('payment_types')) {
          list = data['payment_types'];
        } else if (response.data is Map && response.data.containsKey('payment_types')) {
          list = response.data['payment_types'];
        }
        
        if (list != null) {
          for (var item in list) {
            loadedTypes.add({
              "id": item['id'].toString(),
              "name": item['name'].toString(),
              "background_color": item['background_color'],
              "foreground_color": item['foreground_color'],
            });
          }
        }
      }
      paymentTypes.value = loadedTypes;
    } catch (e) {
      paymentTypes.value = [
        {"id": "all", "name": "Select Type"}
      ];
    } finally {
      isLoadingPaymentTypes.value = false;
    }
  }

  Future<void> fetchStatistics() async {
    try {
      isLoadingStatistics.value = true;
      dynamic driverId = Api().sp.read('id');
      if (driverId == null || driverId.toString().isEmpty) {
        driverId = "178";
      }

      String fromDate = formatDate(startDate.value);
      String toDate = formatDate(endDate.value);
      String paymentTypeId = selectedPaymentTypeId.value;

      String url = "bookings/driver-statistics/$driverId?from_date=$fromDate&to_date=$toDate&payment_type_id=$paymentTypeId";

      var response = await Api().get(url);

      if (response != null && response.data != null) {
        dynamic responseData = response.data;

        if (responseData is Map<String, dynamic>) {
          summaryCards.value = responseData['summary_cards'] ?? {};
          totals.value = responseData['totals'] ?? {};
          bookingsList.value = responseData['data'] ?? [];
        } else if (response is Map) {
          summaryCards.value = response['summary_cards'] ?? {};
          totals.value = response['totals'] ?? {};
          bookingsList.value = response['data'] ?? [];
        }
      }
    } catch (e) {
      // Handled silently
    } finally {
      isLoadingStatistics.value = false;
    }
  }

  void onCalculatePressed() {
    fetchStatistics();
  }

  void onRefreshPressed() {
    startDate.value = DateTime(DateTime.now().year, DateTime.now().month, 1);
    endDate.value = DateTime.now();
    selectedPaymentTypeId.value = "all";
    _initDates();
    fetchStatistics();
  }
}

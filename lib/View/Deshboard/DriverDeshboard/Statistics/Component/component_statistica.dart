import 'package:driver_app_alpha/Component/color.dart';
import 'package:driver_app_alpha/Component/textStyle.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Controller/statistics_controller.dart';

class ListOfCash extends StatelessWidget {
  const ListOfCash({super.key});

  String _formatPaymentName(String? name) {
    if (name == null || name.isEmpty) return "Cash";
    return name.split(' ').map((word) {
      if (word.isEmpty) return '';
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  String _formatAmount(dynamic val) {
    if (val == null) return "0.00";
    double? d = double.tryParse(val.toString());
    if (d != null) {
      return d.toStringAsFixed(2);
    }
    return val.toString();
  }

  String _formatDateTime(String? dateStr, String? timeStr) {
    if (dateStr == null || dateStr.isEmpty) return timeStr ?? "";
    List<String> parts = dateStr.split('-');
    String formattedDate = dateStr;
    if (parts.length == 3) {
      String month = parts[1].padLeft(2, '0');
      String day = parts[2].padLeft(2, '0');
      formattedDate = "$month-$day";
    }
    if (timeStr != null && timeStr.isNotEmpty) {
      return "$formattedDate | $timeStr";
    }
    return formattedDate;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = Get.find<StatisticsController>();

    return Obx(() {
      if (controller.isLoadingStatistics.value) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 40.0),
          child: Center(
            child: CircularProgressIndicator(color: Colors.green),
          ),
        );
      }

      if (controller.bookingsList.isEmpty) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 40.0),
          child: Center(
            child: Text(
              "No bookings statistics found",
              style: gilroyMedium(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ),
        );
      }

      return ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
        itemCount: controller.bookingsList.length,
        shrinkWrap: true,
        separatorBuilder: (BuildContext context, int index) {
          return const SizedBox(height: 10.0);
        },
        itemBuilder: (BuildContext context, int index) {
          var item = controller.bookingsList[index];
          String refNum = item['reference_number']?.toString() ?? item['id']?.toString() ?? '';
          String amount = _formatAmount(item['fares'] ?? item['total_charges']);
          String dateTime = _formatDateTime(item['pickup_date']?.toString(), item['pickup_time']?.toString());
          
          String payName = "Cash";
          if (item['payment_type'] != null && item['payment_type'] is Map) {
            payName = _formatPaymentName(item['payment_type']['name']?.toString());
          }

          return Container(
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8F5E9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.receipt_long_outlined,
                    color: Color(0xFF2E7D32),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "# $refNum",
                        style: gilroyBold(
                          fontSize: 16,
                          color: theme.textTheme.bodyMedium?.color ?? Colors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dateTime,
                        style: gilroyRegular(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      "£$amount",
                      style: gilroyBold(
                        fontSize: 16,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      payName,
                      style: gilroySemiBold(
                        fontSize: 14,
                        color: DynamicColors.greenColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    });
  }
}

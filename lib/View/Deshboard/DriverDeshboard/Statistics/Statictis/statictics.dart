import 'package:driver_app_alpha/Component/color.dart';
import 'package:driver_app_alpha/Component/textStyle.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Statistics/Component/component_statistica.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Controller/statistics_controller.dart';

class StaticticsScreen extends StatelessWidget {
  const StaticticsScreen({super.key});

  String _formatAmount(dynamic val) {
    if (val == null) return "0.00";
    double? d = double.tryParse(val.toString());
    return d != null ? d.toStringAsFixed(2) : "0.00";
  }

  int _formatCount(dynamic val) {
    if (val == null) return 0;
    return int.tryParse(val.toString()) ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(StatisticsController());
    final theme = Theme.of(context);
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              // Top Purple Section (App Theme)
            Container(
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 91, 19, 128),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(20),
                ),
              ),
              padding: const EdgeInsets.only(left: 13, right: 16, top: 12, bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // App Bar Row
                  Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          Get.back();
                        },
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 28.0,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Statistics',
                        style: gilroySemiBold(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () {
                          controller.onRefreshPressed();
                        },
                        icon: const Icon(
                          Icons.refresh,
                          color: Colors.white,
                          size: 26.0,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Custom Date Range Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 38.0),
                        child: Text(
                          "Custom Date Range:",
                          style: gilroyMedium(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Date Pickers + Calculate Button Row
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_month,
                        size: 30.0,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          children: [
                            // Start Date
                            SizedBox(
                              height: 38.0,
                              child: Obx(
                                () => TextField(
                                  controller: controller.startDateController.value,
                                  readOnly: true,
                                  style: gilroyMedium(fontSize: 13, color: Colors.black),
                                  decoration: InputDecoration(
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                                    hintText: "Start Date",
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                  onTap: () {
                                    controller.pickStartDate(context);
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(height: 8.0),

                            // End Date
                            SizedBox(
                              height: 38.0,
                              child: Obx(
                                () => TextField(
                                  controller: controller.endDateController.value,
                                  readOnly: true,
                                  style: gilroyMedium(fontSize: 13, color: Colors.black),
                                  decoration: InputDecoration(
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                                    hintText: "End Date",
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                  onTap: () {
                                    controller.pickEndDate(context);
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Calculate Button
                      SizedBox(
                        height: 84,
                        width: width * 0.28,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: DynamicColors.greenColor,
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 3,
                          ),
                          onPressed: () {
                            controller.onCalculatePressed();
                          },
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              "Calculate",
                              textAlign: TextAlign.center,
                              style: gilroyBold(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16.0),

                  // Select Payment Type Label
                  Padding(
                    padding: const EdgeInsets.only(left: 38.0, bottom: 6.0),
                    child: Text(
                      "Select Payment Type:",
                      style: gilroyMedium(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ),

                  // Dropdown Row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.payment,
                        size: 30.0,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 10.0),
                      Expanded(
                        child: Obx(() {
                          if (controller.isLoadingPaymentTypes.value) {
                            return Container(
                              height: 44,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Align(
                                alignment: Alignment.centerLeft,
                                child: SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: DynamicColors.greenColor),
                                ),
                              ),
                            );
                          }

                          return Container(
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: controller.selectedPaymentTypeId.value,
                                isExpanded: true,
                                icon: const Icon(Icons.arrow_drop_down, color: Colors.black),
                                items: controller.paymentTypes.map((item) {
                                  String rawName = item['name'].toString();
                                  String formattedName = rawName.split(' ').map((w) {
                                    if (w.isEmpty) return '';
                                    return w[0].toUpperCase() + w.substring(1).toLowerCase();
                                  }).join(' ');

                                  return DropdownMenuItem<String>(
                                    value: item['id'].toString(),
                                    child: Text(
                                      formattedName,
                                      style: gilroyMedium(
                                        fontSize: 14,
                                        color: Colors.black,
                                      ),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    controller.selectedPaymentTypeId.value = val;
                                    controller.fetchStatistics();
                                  }
                                },
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Summary Cards Grid (2x2)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Obx(() {
                var today = controller.summaryCards['today'] ?? {};
                var yesterday = controller.summaryCards['yesterday'] ?? {};
                var lastWeek = controller.summaryCards['last_week'] ?? {};
                var lastMonth = controller.summaryCards['last_month'] ?? {};

                return GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.3,
                  children: [
                    _buildSummaryCard(
                      title: "Today",
                      earnings: _formatAmount(today['earnings']),
                      bookings: _formatCount(today['bookings']),
                      theme: theme,
                    ),
                    _buildSummaryCard(
                      title: "Yesterday",
                      earnings: _formatAmount(yesterday['earnings']),
                      bookings: _formatCount(yesterday['bookings']),
                      theme: theme,
                    ),
                    _buildSummaryCard(
                      title: "Last Week",
                      earnings: _formatAmount(lastWeek['earnings']),
                      bookings: _formatCount(lastWeek['bookings']),
                      theme: theme,
                    ),
                    _buildSummaryCard(
                      title: "Last Month",
                      earnings: _formatAmount(lastMonth['earnings']),
                      bookings: _formatCount(lastMonth['bookings']),
                      theme: theme,
                    ),
                  ],
                );
              }),
            ),

            const SizedBox(height: 8),

            // Bookings List Section
            const ListOfCash(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    ),
  );
}

  Widget _buildSummaryCard({
    required String title,
    required String earnings,
    required int bookings,
    required ThemeData theme,
  }) {
    bool hasData = earnings != "0.00" || bookings > 0;

    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: gilroyMedium(
              fontSize: 14,
              color: theme.textTheme.bodyMedium?.color ?? Colors.black87,
            ),
          ),
          Text(
            "£$earnings",
            style: gilroyBold(
              fontSize: 20,
              color: theme.textTheme.bodyMedium?.color ?? Colors.black,
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: hasData ? 0.4 : 0.0,
              backgroundColor: Colors.grey.shade200,
              color: DynamicColors.greenColor,
              minHeight: 4,
            ),
          ),
          Text(
            "$bookings Bookings",
            style: gilroyRegular(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}

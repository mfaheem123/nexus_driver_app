import 'package:bot_toast/bot_toast.dart';
import 'package:driver_app_alpha/Component/Network/API.dart';
import 'package:driver_app_alpha/Component/textStyle.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/DriverDeshboard/controller/controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controller/plot_controller.dart';
import 'model/plot_zone_model.dart';
import 'zone_map_screen.dart';

class PlotScreen extends StatefulWidget {
  const PlotScreen({super.key});

  @override
  State<PlotScreen> createState() => _PlotScreenState();
}

class _PlotScreenState extends State<PlotScreen> {
  final Deshboard controller = Get.isRegistered<Deshboard>()
      ? Get.find<Deshboard>()
      : Get.put(Deshboard());

  final PlotController plotController = Get.isRegistered<PlotController>()
      ? Get.find<PlotController>()
      : Get.put(PlotController());

  bool isPanicActive = false;
  bool isBreakActive = false;

  @override
  Widget build(BuildContext context) {
    final driver = controller.driverDetailsModel?.driver;
    final String driverCallSign = driver?.username?.toString() ?? "111";
    final String currentZone = (driver?.zone != null && driver!.zone.toString().isNotEmpty)
        ? driver.zone.toString()
        : (Api().sp.read('last_known_zone') ?? "FREDRICK");
    final String rank = driver?.rank?.toString() ?? "1";

    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        elevation: 0.5,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87, size: 28),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black87),
            onPressed: () => plotController.fetchZoneAvailability(),
          ),
        ],
        centerTitle: true,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              driverCallSign,
              style: gilroyBold(fontSize: 18, color: Colors.black87),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Available",
                  style: gilroyMedium(fontSize: 13, color: Colors.black54),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFF28A745),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // ─── 1. CURRENT ZONE CARD ────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFE2E6EB),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    color: Colors.green,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Zone:",
                          style: gilroyMedium(fontSize: 12, color: Colors.black54),
                        ),
                        Obx(() {
                          final String displayZone =
                              plotController.selectedZoneName.value.isNotEmpty
                                  ? plotController.selectedZoneName.value
                                  : currentZone;
                          return Text(
                            displayZone.toUpperCase(),
                            maxLines: 2,
                            softWrap: true,
                            overflow: TextOverflow.visible,
                            style: gilroyBold(
                              fontSize: 16,
                              color: Colors.black87,
                              latterSpacing: 0.5,
                              textOverflow: TextOverflow.visible,
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.star, color: Color(0xFFF39C12), size: 18),
                  const SizedBox(width: 4),
                  Text(
                    "Rank $rank",
                    style: gilroyBold(fontSize: 14, color: Colors.black87),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      final int targetId = plotController.selectedZoneId.value ??
                          (plotController.zones.isNotEmpty
                              ? (plotController.zones[plotController.selectedPlotIndex.value].zoneId ?? 64)
                              : 64);
                      final String targetName = plotController.selectedZoneName.value.isNotEmpty
                          ? plotController.selectedZoneName.value
                          : currentZone;
                      Get.to(
                        () => ZoneMapScreen(
                          zoneId: targetId,
                          initialZoneName: targetName,
                        ),
                      );
                    },
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: Color(0xFF34495E),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ─── 2. TABLE HEADER ─────────────────────────────────────
          Container(
            color: const Color(0xFFE8ECEF),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  flex: 7,
                  child: Text(
                    "Plot",
                    style: gilroyBold(
                      fontSize: 16,
                      color: Colors.black87,
                      textOverflow: TextOverflow.visible,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD9534F),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        "J0",
                        style: gilroyBold(fontSize: 15, color: Colors.white),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Center(
                    child: Text(
                      "J15",
                      style: gilroyBold(fontSize: 16, color: Colors.black87),
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Center(
                    child: Text(
                      "J30",
                      style: gilroyBold(fontSize: 16, color: Colors.black87),
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Center(
                    child: Text(
                      "Drv",
                      style: gilroyBold(fontSize: 16, color: Colors.black87),
                    ),
                  ),
                ),
                const SizedBox(width: 32), // Alignment matching arrow buttons
              ],
            ),
          ),

          // ─── 3. PLOTS LIST (FROM API VIA PlotController) ───────────
          Expanded(
            child: Obx(() {
              if (plotController.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (plotController.zones.isEmpty) {
                return RefreshIndicator(
                  onRefresh: () => plotController.fetchZoneAvailability(),
                  child: ListView(
                    children: const [
                      SizedBox(height: 120),
                      Center(
                        child: Text(
                          "No Zones Available",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black54,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () => plotController.fetchZoneAvailability(),
                child: ListView.builder(
                  itemCount: plotController.zones.length,
                  itemBuilder: (context, index) {
                    final ZoneAvailabilityItem item = plotController.zones[index];
                    return Obx(() {
                      final bool isSelected =
                          index == plotController.selectedPlotIndex.value;

                      // Selected row has dark reddish-brown / burgundy (#4A2525) background with white text
                      // Otherwise zebra striping: alternating grey shades
                      final Color rowBg = isSelected
                          ? const Color.fromARGB(255, 91, 19, 128)
                          : (index % 2 == 0
                              ? const Color(0xFFEBEBEB)
                              : const Color(0xFFF7F7F7));

                      final Color textColor =
                          isSelected ? Colors.white : Colors.black87;

                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          plotController.selectPlot(index);
                        },
                        child: Container(
                          color: rowBg,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Plot / Zone Name
                              Expanded(
                                flex: 7,
                                child: Text(
                                  item.zoneName.toUpperCase(),
                                  maxLines: 3,
                                  softWrap: true,
                                  overflow: TextOverflow.visible,
                                  style: gilroyBold(
                                    fontSize: 13,
                                    color: textColor,
                                    latterSpacing: 0.2,
                                    textOverflow: TextOverflow.visible,
                                  ),
                                ),
                              ),
                              // J0
                              Expanded(
                                flex: 3,
                                child: Center(
                                  child: Text(
                                    item.j0Count,
                                    style: gilroyMedium(
                                        fontSize: 16, color: textColor),
                                  ),
                                ),
                              ),
                              // J15
                              Expanded(
                                flex: 3,
                                child: Center(
                                  child: Text(
                                    item.j15Count,
                                    style: gilroyMedium(
                                        fontSize: 16, color: textColor),
                                  ),
                                ),
                              ),
                              // J30
                              Expanded(
                                flex: 3,
                                child: Center(
                                  child: Text(
                                    item.j30Count,
                                    style: gilroyMedium(
                                        fontSize: 16, color: textColor),
                                  ),
                                ),
                              ),
                              // Drv
                              Expanded(
                                flex: 3,
                                child: Center(
                                  child: Text(
                                    item.availableDrivers,
                                    style: gilroyMedium(
                                        fontSize: 16, color: textColor),
                                  ),
                                ),
                              ),
                              // Right Chevron Action Button -> Calls Zone Map Screen
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  final int targetId = item.zoneId ??
                                      plotController.selectedZoneId.value ??
                                      64;
                                  Get.to(
                                    () => ZoneMapScreen(
                                      zoneId: targetId,
                                      initialZoneName: item.zoneName,
                                    ),
                                  );
                                },
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(6),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.white.withValues(alpha: 0.08),
                                        blurRadius: 2,
                                        offset: const Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.chevron_right,
                                      color: Colors.black,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    });
                  },
                ),
              );
            }),
          ),

          // ─── 4. BOTTOM ACTION DOCK ───────────────────────────────
          Container(
            color: const Color(0xFF0F325E),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E6EB),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  children: [
                    // Panic
                    Expanded(
                      child: GestureDetector(
                        onTap: () async {
                          setState(() {
                            isPanicActive = !isPanicActive;
                          });
                          await controller.panicApi(isPanicActive);
                          BotToast.showText(
                            text: isPanicActive ? "Panic Activated" : "Panic Deactivated",
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: isPanicActive ? Colors.red : Colors.white,
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.warning_amber_rounded,
                                size: 18,
                                color: isPanicActive ? Colors.white : Colors.black87,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                "Panic",
                                style: gilroyBold(
                                  fontSize: 13,
                                  color: isPanicActive ? Colors.white : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),

                    // Available (Active green indicator)
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF28A745),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.person, size: 18, color: Colors.white),
                            const SizedBox(width: 6),
                            Text(
                              "Available",
                              style: gilroyBold(fontSize: 13, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),

                    // Break
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            isBreakActive = !isBreakActive;
                          });
                          controller.onBreakApi();
                          BotToast.showText(
                            text: isBreakActive ? "Break Started" : "Break Ended",
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: isBreakActive ? Colors.orange : Colors.white,
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.coffee,
                                size: 18,
                                color: isBreakActive ? Colors.white : Colors.black87,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                "Break",
                                style: gilroyBold(
                                  fontSize: 13,
                                  color: isBreakActive ? Colors.white : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

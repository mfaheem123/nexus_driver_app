import 'package:bot_toast/bot_toast.dart';
import 'package:driver_app_alpha/Component/Network/API.dart';
import 'package:driver_app_alpha/Component/textStyle.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/DriverDeshboard/controller/controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'controller/zone_map_controller.dart';
import 'model/login_busy_driver_model.dart';

class ZoneMapScreen extends StatefulWidget {
  final int zoneId;
  final String? initialZoneName;

  const ZoneMapScreen({
    super.key,
    required this.zoneId,
    this.initialZoneName,
  });

  @override
  State<ZoneMapScreen> createState() => _ZoneMapScreenState();
}

class _ZoneMapScreenState extends State<ZoneMapScreen> {
  late final ZoneMapController zoneCtrl;
  final Deshboard controller = Get.isRegistered<Deshboard>()
      ? Get.find<Deshboard>()
      : Get.put(Deshboard());

  bool isPanicActive = false;
  bool isBreakActive = false;

  @override
  void initState() {
    super.initState();
    zoneCtrl = Get.put(
      ZoneMapController(
        zoneId: widget.zoneId,
        initialZoneName: widget.initialZoneName ?? "",
      ),
      tag: "zone_${widget.zoneId}",
    );
  }

  @override
  Widget build(BuildContext context) {
    final driver = controller.driverDetailsModel?.driver;
    final String driverCallSign = driver?.username?.toString() ?? "111";
    final String rank = driver?.rank?.toString() ?? "1";

    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        elevation: 0.5,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87, size: 24),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black87),
            onPressed: () => zoneCtrl.refreshAll(),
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
          // ─── 1. MAP VIEW WITH ZONE POLYGON & DRIVER MARKER ────────
          Expanded(
            child: Stack(
              children: [
                Obx(() {
                  final center = zoneCtrl.centerLatLng.value;
                  final points = zoneCtrl.polygonPoints.toList();

                  return FlutterMap(
                    mapController: zoneCtrl.mapController,
                    options: MapOptions(
                      initialCenter: center,
                      initialZoom: 14.5,
                      minZoom: 4,
                      maxZoom: 18,
                    ),
                    children: [
                      // OpenStreetMap Tiles
                      TileLayer(
                        urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                        userAgentPackageName: 'com.nexus.driver_app_alpha',
                      ),

                      // Zone Boundary Polygon
                      if (points.isNotEmpty)
                        PolygonLayer(
                          polygons: [
                            Polygon(
                              points: points,
                              color: const Color(0xFF1B4E89).withValues(alpha: 0.22),
                              borderColor: const Color(0xFF1B4E89),
                              borderStrokeWidth: 2.8,
                            ),
                          ],
                        ),

                      // Driver Pin Marker in Zone Center + Logged-in Driver Cars
                      MarkerLayer(
                        markers: [
                          // Main Driver / Zone Center Marker
                          Marker(
                            point: center,
                            width: 50,
                            height: 60,
                            child: _buildDriverMarker(),
                          ),
                          // Logged-in Drivers with Green Car Picture
                          ...zoneCtrl.loginDrivers
                              .where((d) =>
                                  d.latitude != null &&
                                  d.longitude != null &&
                                  d.latitude != 0.0 &&
                                  d.longitude != 0.0)
                              .map(
                                (driver) => Marker(
                                  point: LatLng(
                                      driver.latitude!, driver.longitude!),
                                  width: 48,
                                  height: 66,
                                  child: _buildCarMarker(driver),
                                ),
                              ),
                        ],
                      ),
                    ],
                  );
                }),

                // Loading Indicator overlay
                Obx(() {
                  if (zoneCtrl.isLoading.value ||
                      zoneCtrl.isLoadingDrivers.value) {
                    return Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 8),
                            Text(
                              "Loading...",
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }),

                // Recenter Floating Button
                Positioned(
                  top: 12,
                  left: 12,
                  child: FloatingActionButton.small(
                    heroTag: "recenter_zone_map",
                    backgroundColor: Colors.white,
                    elevation: 2,
                    onPressed: () => zoneCtrl.recenter(),
                    child: const Icon(Icons.my_location, color: Color(0xFF1B4E89)),
                  ),
                ),
              ],
            ),
          ),

          // ─── 2. BOTTOM ZONE CARD (WITH UP ARROW TO RETURN) ────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E6EB),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: Colors.black87,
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
                            final String name = zoneCtrl.zoneName.value.isNotEmpty
                                ? zoneCtrl.zoneName.value
                                : (widget.initialZoneName?.isNotEmpty == true
                                    ? widget.initialZoneName!
                                    : (Api().sp.read('last_known_zone') ?? "ZONE"));
                            return Text(
                              name.toUpperCase(),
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
                    const Icon(Icons.star, color: Color(0xFFF39C12), size: 18),
                    const SizedBox(width: 4),
                    Text(
                      "Rank $rank",
                      style: gilroyBold(fontSize: 14, color: Colors.black87),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: Color(0xFF34495E),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.keyboard_arrow_up,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ─── 3. BOTTOM ACTION DOCK ────────────────────────────────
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

  /// Builds the custom Chauffeur / Driver cap marker pin matching the screenshot
  Widget _buildDriverMarker() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF1B4E89), width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Center(
            child: Icon(
              Icons.local_police,
              color: Color(0xFF1B4E89),
              size: 22,
            ),
          ),
        ),
        ClipPath(
          clipper: _PinTriangleClipper(),
          child: Container(
            width: 10,
            height: 9,
            color: const Color(0xFF1B4E89),
          ),
        ),
      ],
    );
  }

  /// Builds the top-view green car marker for logged in drivers
  Widget _buildCarMarker(LoginDriverItem driver) {
    return GestureDetector(
      onTap: () {
        BotToast.showText(
          text:
              "Driver: ${driver.name} (${driver.username})\nVehicle: ${driver.vehicleNo ?? ''} ${driver.vehicleType ?? ''}\nStatus: ${driver.driverStatus ?? 'Available'}",
          duration: const Duration(seconds: 3),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Small callsign badge above the car
          if (driver.username.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: const Color(0xFF0F325E),
                borderRadius: BorderRadius.circular(4),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Text(
                driver.username,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          const SizedBox(height: 2),
          // Green car picture uploaded by the user
          Image.asset(
            'assets/green_car.png',
            width: 24,
            height: 44,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }
}

class _PinTriangleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(0, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width / 2, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

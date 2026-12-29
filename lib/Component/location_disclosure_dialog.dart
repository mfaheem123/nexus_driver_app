import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

/// Shows a prominent disclosure dialog explaining why location tracking is needed,
/// matching the exact layout and text required:
/// "To track your location while you are logged in, allow MyCabify Driver to use your location all of the time.
/// MyCabify Driver collects location data to enable customer's safety, zone updates, nearby base and tracking report even when the app is closed or not in use."
Future<bool> showLocationDisclosureDialog({BuildContext? context}) async {
  final targetContext = context ?? Get.context;
  if (targetContext == null) return true;



  final theme = Theme.of(targetContext);
  final isDark = theme.brightness == Brightness.dark;

  final result = await showDialog<bool>(
    context: targetContext,
    barrierDismissible: false,
    builder: (BuildContext ctx) {
      return PopScope(
        canPop: false,
        child: Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          backgroundColor: isDark ? const Color(0xff1E1E2C) : Colors.white,
          elevation: 8,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 1. Header: "Location Permission" and green (?) icon
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Location Permission",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : const Color(0xFF222222),
                        ),
                      ),
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Color.fromARGB(255, 91, 19, 128),
                            width: 1.8,
                          ),
                        ),
                        child: const Center(
                          child: Text(
                            "?",
                            style: TextStyle(
                              color: Color.fromARGB(255, 91, 19, 128),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // 2. Green location outline pin
                  const Icon(
                    Icons.location_on_outlined,
                    color: Color.fromARGB(255, 91, 19, 128),
                    size: 40,
                  ),

                  const SizedBox(height: 14),

                  // 3. "Use your location" pill card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.05)
                          : const Color(0xFFF7F8FA),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark
                            ? Colors.grey.shade700
                            : Colors.grey.shade200,
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        "Use your location",
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : const Color(0xFF222222),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 4. Main text box
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.05)
                          : const Color(0xFFF7F8FA),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark
                            ? Colors.grey.shade700
                            : Colors.grey.shade200,
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "CabFlow collects your location while you are online or on a job, even when the app is closed or not in use, for dispatch, zone updates, journey tracking and passenger safety. You go online when you log in. Tracking stops when you go offline or log out.",
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.45,
                            fontWeight: FontWeight.w400,
                            color: isDark
                                ? Colors.grey.shade300
                                : const Color(0xFF333333),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          "This data is processed under UK GDPR and the Data Protection Act 2018. You may withdraw consent at any time in your device settings, however this may prevent you from receiving bookings.",
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.45,
                            fontWeight: FontWeight.w400,
                            color: isDark
                                ? Colors.grey.shade300
                                : const Color(0xFF333333),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 5. Map preview graphic
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 90,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: AbsorbPointer(
                        child: FlutterMap(
                          options: const MapOptions(
                            initialCenter: LatLng(51.5074, -0.1278),
                            initialZoom: 13,
                          ),
                          children: [
                            TileLayer(
                              urlTemplate:
                                  "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                              userAgentPackageName: 'com.nexus.driver_app_alpha',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 6. Action buttons (DENY & ACCEPT)
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              side: BorderSide(
                                color: isDark
                                    ? Colors.grey.shade700
                                    : const Color(0xFFBDBDBD),
                                width: 1.5,
                              ),
                            ),
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: const Text(
                              "DENY",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFE53935),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              side: BorderSide(
                                color: isDark
                                    ? Colors.grey.shade700
                                    : const Color(0xFFBDBDBD),
                                width: 1.5,
                              ),
                            ),
                            onPressed: () => Navigator.of(ctx).pop(true),
                            child: const Text(
                              "ACCEPT",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color.fromARGB(255, 91, 19, 128),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  return result ?? false;
}

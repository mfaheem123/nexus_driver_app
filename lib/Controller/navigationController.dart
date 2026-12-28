import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:bot_toast/bot_toast.dart';
import '../Component/Network/API.dart';

class NavigationController extends GetxController {
  static const String navStorageKey = 'selected_navigation_type';

  // 1: Google, 2: Waze, 3: Here We Go, 4: All
  var groupValue = 1.obs;

  @override
  void onInit() {
    super.onInit();
    loadSavedNavigationType();
  }

  void loadSavedNavigationType() {
    final storedVal = Api().sp.read(navStorageKey);
    if (storedVal != null) {
      groupValue.value = int.tryParse(storedVal.toString()) ?? 1;
    }
  }

  void setNavigationType(int value) {
    groupValue.value = value;
    Api().sp.write(navStorageKey, value);
  }

  static int getSelectedNavigationType() {
    final storedVal = Api().sp.read(navStorageKey);
    if (storedVal != null) {
      return int.tryParse(storedVal.toString()) ?? 1;
    }
    return 1;
  }

  /// Main method to launch navigation based on user's SettingsScreen preference
  static Future<void> launchNavigation({
    String? lat,
    String? lng,
    String? address,
  }) async {
    final int navType = getSelectedNavigationType();
    switch (navType) {
      case 2:
        await launchWaze(lat: lat, lng: lng, address: address);
        break;
      // case 3:
      //   await launchHereWeGo(lat: lat, lng: lng, address: address);
      //   break;
      // case 4:
      //   showNavigationChooser(lat: lat, lng: lng, address: address);
      //   break;
      case 1:
      default:
        await launchGoogleMaps(lat: lat, lng: lng, address: address);
    }
  }

  /// Launch Google Maps navigation
  static Future<void> launchGoogleMaps({
    String? lat,
    String? lng,
    String? address,
  }) async {
    final bool hasCoords = lat != null &&
        lat.trim().isNotEmpty &&
        lat.trim() != "0" &&
        lng != null &&
        lng.trim().isNotEmpty &&
        lng.trim() != "0";
    final bool hasAddress = address != null && address.trim().isNotEmpty;

    if (!hasCoords && !hasAddress) {
      BotToast.showText(text: "Location coordinates not available");
      return;
    }

    final String dest =
        hasCoords ? '${lat.trim()},${lng.trim()}' : Uri.encodeComponent(address!.trim());

    try {
      if (Platform.isIOS) {
        final nativeUri =
            Uri.parse("comgooglemaps://?daddr=$dest&directionsmode=driving");
        if (await canLaunchUrl(nativeUri)) {
          await launchUrl(nativeUri, mode: LaunchMode.externalApplication);
          return;
        }
        final webUri =
            Uri.parse("https://www.google.com/maps/dir/?api=1&destination=$dest");
        if (await canLaunchUrl(webUri)) {
          await launchUrl(webUri, mode: LaunchMode.externalApplication);
          return;
        }
        final appleUri = Uri.parse("maps://?daddr=$dest");
        if (await canLaunchUrl(appleUri)) {
          await launchUrl(appleUri, mode: LaunchMode.externalApplication);
          return;
        }
      } else {
        // Android
        final nativeUri = Uri.parse("google.navigation:q=$dest&mode=d");
        if (await canLaunchUrl(nativeUri)) {
          await launchUrl(nativeUri, mode: LaunchMode.externalApplication);
          return;
        }
        final webUri =
            Uri.parse("https://www.google.com/maps/dir/?api=1&destination=$dest");
        if (await canLaunchUrl(webUri)) {
          await launchUrl(webUri, mode: LaunchMode.externalApplication);
          return;
        }
        final geoUri = Uri.parse("geo:0,0?q=$dest");
        if (await canLaunchUrl(geoUri)) {
          await launchUrl(geoUri, mode: LaunchMode.externalApplication);
          return;
        }
      }
    } catch (e) {
      debugPrint("Error launching Google Maps: $e");
    }

    // Fallback universal search URL
    try {
      final fallbackUri =
          Uri.parse("https://www.google.com/maps/search/?api=1&query=$dest");
      await launchUrl(fallbackUri, mode: LaunchMode.externalApplication);
    } catch (e) {
      BotToast.showText(text: "Could not open map");
    }
  }

  /// Launch Waze navigation
  static Future<void> launchWaze({
    String? lat,
    String? lng,
    String? address,
  }) async {
    final bool hasCoords = lat != null &&
        lat.trim().isNotEmpty &&
        lat.trim() != "0" &&
        lng != null &&
        lng.trim().isNotEmpty &&
        lng.trim() != "0";
    final bool hasAddress = address != null && address.trim().isNotEmpty;

    if (!hasCoords && !hasAddress) {
      BotToast.showText(text: "Location coordinates not available");
      return;
    }

    final String query = hasCoords
        ? "ll=${lat.trim()},${lng.trim()}"
        : "q=${Uri.encodeComponent(address!.trim())}";

    try {
      final nativeUri = Uri.parse("waze://?$query&navigate=yes");
      if (await canLaunchUrl(nativeUri)) {
        await launchUrl(nativeUri, mode: LaunchMode.externalApplication);
        return;
      }

      final webUri = Uri.parse("https://waze.com/ul?$query&navigate=yes");
      if (await canLaunchUrl(webUri)) {
        await launchUrl(webUri, mode: LaunchMode.externalApplication);
        return;
      }

      // Fallback to Google Maps if Waze is not installed
      BotToast.showText(text: "Waze not available, opening Google Maps");
      await launchGoogleMaps(lat: lat, lng: lng, address: address);
    } catch (e) {
      debugPrint("Error launching Waze: $e");
      await launchGoogleMaps(lat: lat, lng: lng, address: address);
    }
  }

  /// Launch Here WeGo navigation
  static Future<void> launchHereWeGo({
    String? lat,
    String? lng,
    String? address,
  }) async {
    final bool hasCoords = lat != null &&
        lat.trim().isNotEmpty &&
        lat.trim() != "0" &&
        lng != null &&
        lng.trim().isNotEmpty &&
        lng.trim() != "0";
    final bool hasAddress = address != null && address.trim().isNotEmpty;

    if (!hasCoords && !hasAddress) {
      BotToast.showText(text: "Location coordinates not available");
      return;
    }

    final String target = hasCoords
        ? "${lat.trim()},${lng.trim()}"
        : Uri.encodeComponent(address!.trim());

    try {
      final nativeUri = Uri.parse("here-route://$target");
      if (await canLaunchUrl(nativeUri)) {
        await launchUrl(nativeUri, mode: LaunchMode.externalApplication);
        return;
      }

      final webUri = Uri.parse(hasCoords
          ? "https://wego.here.com/directions/drive/mylocation/$target"
          : "https://wego.here.com/search/$target");
      if (await canLaunchUrl(webUri)) {
        await launchUrl(webUri, mode: LaunchMode.externalApplication);
        return;
      }

      // Fallback to Google Maps if Here WeGo is not installed
      BotToast.showText(text: "Here WeGo not available, opening Google Maps");
      await launchGoogleMaps(lat: lat, lng: lng, address: address);
    } catch (e) {
      debugPrint("Error launching Here WeGo: $e");
      await launchGoogleMaps(lat: lat, lng: lng, address: address);
    }
  }

  /// Launch Apple Maps navigation (iOS only)
  static Future<void> launchAppleMaps({
    String? lat,
    String? lng,
    String? address,
  }) async {
    final bool hasCoords = lat != null &&
        lat.trim().isNotEmpty &&
        lat.trim() != "0" &&
        lng != null &&
        lng.trim().isNotEmpty &&
        lng.trim() != "0";
    final bool hasAddress = address != null && address.trim().isNotEmpty;

    if (!hasCoords && !hasAddress) {
      BotToast.showText(text: "Location coordinates not available");
      return;
    }

    final String dest =
        hasCoords ? '${lat.trim()},${lng.trim()}' : Uri.encodeComponent(address!.trim());

    try {
      final appleUri = Uri.parse("maps://?daddr=$dest");
      if (await canLaunchUrl(appleUri)) {
        await launchUrl(appleUri, mode: LaunchMode.externalApplication);
        return;
      }
      await launchGoogleMaps(lat: lat, lng: lng, address: address);
    } catch (e) {
      await launchGoogleMaps(lat: lat, lng: lng, address: address);
    }
  }

  /// Show bottom sheet chooser when option 4 ("All") is selected
  static void showNavigationChooser({
    String? lat,
    String? lng,
    String? address,
  }) {
    final context = Get.context;
    final isDark = context != null
        ? Theme.of(context).brightness == Brightness.dark
        : false;
    final bgColor = isDark ? const Color(0xFF1E1E2C) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                "Choose Navigation App",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.map, color: Colors.blue, size: 24),
                ),
                title: Text(
                  "Google Maps",
                  style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
                ),
                trailing: const Icon(Icons.arrow_forward_ios,
                    size: 16, color: Colors.grey),
                onTap: () {
                  Get.back();
                  launchGoogleMaps(lat: lat, lng: lng, address: address);
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.cyan.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.navigation, color: Colors.cyan, size: 24),
                ),
                title: Text(
                  "Waze",
                  style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
                ),
                trailing: const Icon(Icons.arrow_forward_ios,
                    size: 16, color: Colors.grey),
                onTap: () {
                  Get.back();
                  launchWaze(lat: lat, lng: lng, address: address);
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.teal.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.explore, color: Colors.teal, size: 24),
                ),
                title: Text(
                  "Here We Go",
                  style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
                ),
                trailing: const Icon(Icons.arrow_forward_ios,
                    size: 16, color: Colors.grey),
                onTap: () {
                  Get.back();
                  launchHereWeGo(lat: lat, lng: lng, address: address);
                },
              ),
              if (Platform.isIOS)
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.purple.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child:
                        const Icon(Icons.apple, color: Colors.purple, size: 24),
                  ),
                  title: Text(
                    "Apple Maps",
                    style:
                        TextStyle(color: textColor, fontWeight: FontWeight.w600),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios,
                      size: 16, color: Colors.grey),
                  onTap: () {
                    Get.back();
                    launchAppleMaps(lat: lat, lng: lng, address: address);
                  },
                ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }
}

class AmountController extends GetxController {
  var hideAmount = false.obs;
}
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:permission_handler/permission_handler.dart' as handler;
import 'package:driver_app_alpha/Component/Network/API.dart';

bool _isNotificationDialogShowing = false;

/// Shows a prominent disclosure popup explaining why notification permission is needed,
/// matching the required design, and then prompts the system notification permission.
Future<bool> showNotificationDisclosureDialog({BuildContext? context}) async {
  if (_isNotificationDialogShowing) return false;

  // 1. Check if permission is already granted
  try {
    if (Platform.isAndroid) {
      final status = await handler.Permission.notification.status;
      if (status.isGranted) {
        return true;
      }
    } else if (Platform.isIOS) {
      final settings = await FirebaseMessaging.instance.getNotificationSettings();
      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        return true;
      }
    }
  } catch (e) {
    debugPrint("Notification permission status check error: $e");
  }

  final targetContext = context ?? Get.context;
  if (targetContext == null) return false;

  final theme = Theme.of(targetContext);
  final isDark = theme.brightness == Brightness.dark;

  _isNotificationDialogShowing = true;

  try {
    final result = await showDialog<bool>(
      context: targetContext,
      barrierDismissible: true,
      builder: (BuildContext ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          backgroundColor: isDark ? const Color(0xFF1E1E2C) : Colors.white,
          elevation: 10,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Green circle with ringing notification bell
                Container(
                  width: 84,
                  height: 84,
                  decoration: const BoxDecoration(
                    color: Color.fromARGB(255, 91, 19, 128),// Vivid emerald green
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.notifications_active_rounded,
                      size: 46,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Title
                Text(
                  "Enable Notifications",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF222222),
                  ),
                ),
                const SizedBox(height: 14),

                // Description
                Text(
                  "Enable notifications to get instant alerts for new ride requests, trip status, messages, and important updates about your account.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.45,
                    fontWeight: FontWeight.w400,
                    color: isDark ? Colors.grey.shade300 : const Color(0xFF4A4A4A),
                  ),
                ),
                const SizedBox(height: 26),

                // Pill Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromARGB(255, 91, 19, 128),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(ctx).pop(true);
                    },
                    child: const Text(
                      "Enable Notifications",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    // If user tapped "Enable Notifications"
    if (result == true) {
      try {
        await FirebaseMessaging.instance.requestPermission(
          alert: true,
          announcement: false,
          badge: true,
          carPlay: false,
          criticalAlert: false,
          provisional: false,
          sound: true,
        );

        await FirebaseMessaging.instance
            .setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );

        if (Platform.isAndroid) {
          await handler.Permission.notification.request();
        }

        Api().sp.write('notification_disclosure_prompted', true);
        return true;
      } catch (e) {
        debugPrint("Error requesting system notification permission: $e");
      }
    }
    return false;
  } finally {
    _isNotificationDialogShowing = false;
  }
}

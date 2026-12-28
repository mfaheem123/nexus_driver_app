import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:bot_toast/bot_toast.dart';

class NetworkController extends GetxController {
  final Connectivity _connectivity = Connectivity();
  CancelFunc? _cancelToast;

  /// True once BotToast navigator observer is fully registered.
  bool _uiReady = false;

  bool _wasOffline = false;

  @override
  void onInit() {
    super.onInit();

    // BotToast's navigator observer registers during the FIRST widget frame.
    // Wait for the first frame and give UI 2 seconds before subscribing.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(seconds: 2), () {
        if (!isClosed) {
          _uiReady = true;
          _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
        }
      });
    });
  }

  void _updateConnectionStatus(List<ConnectivityResult> result) {
    // Never call BotToast before it is initialized
    if (!_uiReady) return;

    try {
      if (result.contains(ConnectivityResult.none)) {
        _wasOffline = true;
        // Cancel any existing toast first
        _cancelToast?.call();
        _cancelToast = null;

        // Show persistent "No Internet" banner
        _cancelToast = BotToast.showCustomNotification(
          duration: const Duration(days: 1),
          toastBuilder: (cancelFunc) {
            return Card(
              color: Colors.redAccent,
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 50),
              child: const ListTile(
                leading: Icon(Icons.wifi_off, color: Colors.white),
                title: Text(
                  'No Internet Connection',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  'Please check your Internet.',
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            );
          },
        );
      } else {
        // Dismiss "No Internet" banner
        _cancelToast?.call();
        _cancelToast = null;

        // Only show "Back Online" if the device was actually offline before
        if (_wasOffline) {
          _wasOffline = false;
          BotToast.showSimpleNotification(
            title: 'Back Online!',
            backgroundColor: Colors.green,
            titleStyle: const TextStyle(color: Colors.white),
            duration: const Duration(seconds: 3),
          );
        }
      }
    } catch (e) {
      debugPrint('NetworkController BotToast error (safe to ignore): $e');
    }
  }

  @override
  void onClose() {
    _cancelToast?.call();
    super.onClose();
  }
}
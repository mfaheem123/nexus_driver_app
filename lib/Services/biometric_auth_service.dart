import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:driver_app_alpha/Component/Network/API.dart';

class BiometricAuthService {
  static final LocalAuthentication _auth = LocalAuthentication();

  static const String _keyBiometricEnabled = 'biometric_enabled';
  static const String _keyBiometricPassword = 'biometric_saved_password';
  static const String _keyBiometricUsername = 'biometric_saved_username';

  /// Check if biometric login is enabled by the user in settings
  /// Defaults to false (OFF by default until user explicitly enables it in settings)
  static bool isBiometricLoginEnabled() {
    final dynamic val = Api().sp.read(_keyBiometricEnabled);
    if (val == null) {
      return false; // default OFF
    }
    return val == true;
  }

  /// Toggle or set biometric login enabled/disabled
  static void setBiometricLoginEnabled(bool enabled) {
    Api().sp.write(_keyBiometricEnabled, enabled);
  }

  /// Check if device supports biometric authentication
  static Future<bool> isBiometricAvailable() async {
    try {
      final bool canAuthenticateWithBiometrics = await _auth.canCheckBiometrics;
      final bool canAuthenticate = canAuthenticateWithBiometrics || await _auth.isDeviceSupported();
      return canAuthenticate;
    } catch (_) {
      return false;
    }
  }

  /// Check available biometric types (fingerprint, face, etc.)
  static Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } catch (_) {
      return <BiometricType>[];
    }
  }

  /// Trigger biometric prompt (Fingerprint / FaceID)
  static Future<bool> authenticate({String reason = 'Scan your fingerprint to log into CabFlow Driver App'}) async {
    try {
      final bool isAvailable = await isBiometricAvailable();
      if (!isAvailable) return false;

      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false,
          useErrorDialogs: true,
        ),
      );
    } on PlatformException catch (_) {
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Save credentials securely in storage after successful login
  static void saveCredentials({required String username, required String password}) {
    if (username.trim().isEmpty || password.trim().isEmpty) return;
    Api().sp.write(_keyBiometricUsername, username.trim());
    Api().sp.write(_keyBiometricPassword, password.trim());
  }

  /// Check if saved credentials exist for biometric login
  static bool hasSavedCredentials() {
    final String? savedPass = Api().sp.read(_keyBiometricPassword);
    final String? savedUser = Api().sp.read(_keyBiometricUsername);
    return savedPass != null && savedPass.isNotEmpty && savedUser != null && savedUser.isNotEmpty;
  }

  /// Get saved credentials
  static Map<String, String>? getSavedCredentials() {
    final String? savedUser = Api().sp.read(_keyBiometricUsername);
    final String? savedPass = Api().sp.read(_keyBiometricPassword);
    if (savedUser != null && savedPass != null && savedUser.isNotEmpty && savedPass.isNotEmpty) {
      return {'username': savedUser, 'password': savedPass};
    }
    return null;
  }

  /// Clear saved biometric credentials
  static void clearCredentials() {
    Api().sp.remove(_keyBiometricUsername);
    Api().sp.remove(_keyBiometricPassword);
    Api().sp.remove(_keyBiometricEnabled);
  }
}


import 'package:driver_app_alpha/Component/Network/API.dart';
import 'package:driver_app_alpha/Component/location_disclosure_dialog.dart';
import 'package:driver_app_alpha/Component/preload_navigation.dart';
import 'package:driver_app_alpha/Component/textStyle.dart';
import 'package:driver_app_alpha/Routes/app_pages.dart';
import 'package:driver_app_alpha/Services/biometric_auth_service.dart';
import 'package:driver_app_alpha/View/Auth/Controller/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import '../../Component/color.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  bool _obscureText = true;
  bool _keepLoggedIn = true;
  bool _hasBiometricCredentials = false;
  bool _isBiometricEnabled = false;
  bool _isBiometricInProgress = false;

  AuthController controller = Get.find<AuthController>();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    controller.DriverUserName.text = Api().sp.read('selected_driver_name') ?? "";
    _checkBiometrics();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _autoTriggerBiometricLogin();
    });
  }

  void _checkBiometrics() {
    final hasCreds = BiometricAuthService.hasSavedCredentials();
    final isEnabled = BiometricAuthService.isBiometricLoginEnabled();
    if (mounted) {
      setState(() {
        _hasBiometricCredentials = hasCreds;
        _isBiometricEnabled = isEnabled;
      });
    }
  }

  Future<void> _autoTriggerBiometricLogin() async {
    if (!mounted ||
        !_isBiometricEnabled ||
        !_hasBiometricCredentials ||
        _isBiometricInProgress) {
      return;
    }
    final isAvailable = await BiometricAuthService.isBiometricAvailable();
    if (!mounted || !isAvailable) return;
    await _handleBiometricLogin();
  }

  Future<void> _handleBiometricLogin() async {
    if (_isBiometricInProgress) return;
    _isBiometricInProgress = true;
    try {
      final isAvailable = await BiometricAuthService.isBiometricAvailable();
      if (!isAvailable) {
        Get.snackbar(
          "Biometric Unavailable",
          "Your device does not support biometric or fingerprint authentication.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
        return;
      }

      if (!BiometricAuthService.hasSavedCredentials()) {
        Get.snackbar(
          "First Login Required",
          "Please log in with your password once to enable fingerprint login.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.amber.shade900,
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
        );
        return;
      }

      final authenticated = await BiometricAuthService.authenticate(
        reason: "Scan your fingerprint to log in to CabFlow Driver App",
      );

      if (authenticated && mounted) {
        final creds = BiometricAuthService.getSavedCredentials();
        if (creds != null) {
          if (controller.DriverUserName.text.trim().isEmpty) {
            controller.DriverUserName.text = creds['username'] ?? '';
          }
          controller.DriverPassword.text = creds['password'] ?? '';

          bool hasPermission = await _handleLocationPermission();
          if (hasPermission) {
            controller.authApi();
          }
        }
      }
    } finally {
      _isBiometricInProgress = false;
    }
  }

  // 🌍 UPDATED LOCATION METHOD WITH REDIRECT TOGGLES
  Future<bool> _handleLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    // 1. Check karein ke Mobile ka GPS system on hai ya nahi
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Get.snackbar(
        "Location Service Off",
        "Please turn on location services to continue logging in.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
        mainButton: TextButton(
          onPressed: () async {
            await Geolocator.openLocationSettings(); // Direct GPS Settings toggle screen open karega
          },
          child: const Text("TURN ON", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      );
      return false;
    }

    // 2. Permission check karein
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      final bool agreed = await showLocationDisclosureDialog();
      if (!agreed) {
        Get.snackbar(
          "Permission Required",
          "Location tracking is required to verify driver status and receive jobs.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
        return false;
      }
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        Get.snackbar(
          "Permission Denied",
          "App needs location access to verify driver login status.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
        return false;
      }
    }

    // 3. Agar permission permanently block kar di ho (Never Allow)
    if (permission == LocationPermission.deniedForever) {
      Get.snackbar(
        "Permission Blocked",
        "Location is permanently disabled for this app. Please enable it from settings.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        duration: const Duration(seconds: 6),
        mainButton: TextButton(
          onPressed: () async {
            await Geolocator.openAppSettings(); // Seedha is Mobile App ki specific permission screen open karega
          },
          child: const Text("SETTINGS", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      );
      return false;
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          child: SizedBox(
            height: MediaQuery.of(context).size.height,
            child: Column(
              children: [
                Expanded(
                  flex: 2,
                  child: Stack(
                    children: [
                      const Opacity(opacity: 0.2),
                      Container(
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage('assets/login.png'),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),

                      Positioned(
                        left: 20,
                        bottom: 40,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Log In",
                              style: gilroySemiBold(
                                color: DynamicColors.whiteColor,
                                fontSize: 30,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Please Sign in to Continue',
                              style: gilroyMedium(
                                color: Colors.white,
                                fontSize: 22,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Form Section
                // Expanded(
                //   flex: 3,
                //   child: Container(
                //     margin: const EdgeInsets.only(top: 0),
                //     decoration: BoxDecoration(
                //       color: theme.scaffoldBackgroundColor,
                //       borderRadius: const BorderRadius.only(
                //         topLeft: Radius.circular(30),
                //         topRight: Radius.circular(30),
                //       ),
                //     ),
                //     padding: const EdgeInsets.all(16),
                //     child: Form(
                //       key: _formKey,
                //       child: Column(
                //         mainAxisSize: MainAxisSize.min,
                //         children: [
                //           Container(
                //             width: 120,
                //             height: 5,
                //             decoration: BoxDecoration(
                //               color: Colors.deepPurple,
                //               borderRadius: BorderRadius.circular(10),
                //             ),
                //           ),
                //
                //           const SizedBox(height: 50),
                //
                //           /// Username Field with validation
                //           TextFormField(
                //             controller: controller.DriverUserName,
                //             readOnly: true,
                //             validator: (value) {
                //               if (value == null || value.trim().isEmpty) {
                //                 return 'Please enter username';
                //               }
                //               return null;
                //             },
                //             decoration: InputDecoration(
                //               prefixIcon: _buildPrefixIcon(Icons.person),
                //               hintText: 'Username',
                //               hintStyle: gilroyMedium(color: Colors.white),
                //               filled: true,
                //               fillColor: const Color.fromARGB(255, 91, 19, 128),
                //               border: OutlineInputBorder(
                //                 borderRadius: BorderRadius.circular(30),
                //                 borderSide: BorderSide.none,
                //               ),
                //               errorStyle: const TextStyle(color: Colors.redAccent),
                //             ),
                //             style: const TextStyle(color: Colors.white, fontSize: 22),
                //           ),
                //
                //           const SizedBox(height: 20),
                //
                //           /// Password Field with validation
                //           TextFormField(
                //             controller: controller.DriverPassword,
                //             obscureText: _obscureText,
                //             validator: (value) {
                //               if (value == null || value.trim().isEmpty) {
                //                 return 'Please enter password';
                //               }
                //               return null;
                //             },
                //             decoration: InputDecoration(
                //               prefixIcon: _buildPrefixIcon(Icons.lock),
                //               suffixIcon: IconButton(
                //                 icon: Icon(
                //                   _obscureText ? Icons.visibility_off : Icons.visibility,
                //                   color: Colors.white,
                //                 ),
                //                 onPressed: () {
                //                   setState(() {
                //                     _obscureText = !_obscureText;
                //                   });
                //                 },
                //               ),
                //               hintText: 'Password',
                //               hintStyle: gilroyMedium(color: Colors.white),
                //               filled: true,
                //               fillColor: const Color.fromARGB(255, 91, 19, 128),
                //               border: OutlineInputBorder(
                //                 borderRadius: BorderRadius.circular(30),
                //                 borderSide: BorderSide.none,
                //               ),
                //               errorStyle: const TextStyle(color: Colors.redAccent),
                //             ),
                //             style: const TextStyle(color: Colors.white, fontSize: 22),
                //           ),
                //
                //           const SizedBox(height: 20),
                //
                //           // Padding(
                //           //   padding: const EdgeInsets.only(left: 20, right: 10),
                //           //   child: Row(
                //           //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //           //     children: [
                //           //       Text(
                //           //         'Keep me Login',
                //           //         style: gilroyMedium(
                //           //           fontSize: 18,
                //           //           color: const Color.fromARGB(255, 91, 19, 128),
                //           //         ),
                //           //       ),
                //           //       Transform.scale(
                //           //         scale: 0.70,
                //           //         child: Switch(
                //           //           value: _keepLoggedIn,
                //           //           onChanged: (value) {
                //           //             setState(() {
                //           //               _keepLoggedIn = value;
                //           //             });
                //           //           },
                //           //           activeColor: Colors.green,
                //           //         ),
                //           //       ),
                //           //     ],
                //           //   ),
                //           // ),
                //           //
                //           // const SizedBox(height: 20),
                //
                //           /// Login Button
                //           ElevatedButton(
                //             onPressed: () async {
                //               if (_formKey.currentState!.validate()) {
                //                 bool hasPermission = await _handleLocationPermission();
                //                 if (hasPermission) {
                //                   controller.authApi();
                //                 }
                //               }
                //             },
                //             style: ElevatedButton.styleFrom(
                //               backgroundColor: const Color.fromARGB(255, 63, 172, 67),
                //               shape: RoundedRectangleBorder(
                //                 borderRadius: BorderRadius.circular(30),
                //               ),
                //               padding: const EdgeInsets.symmetric(
                //                 horizontal: 100,
                //                 vertical: 15,
                //               ),
                //             ),
                //             child: Text(
                //               'Login',
                //               style: gilroyMedium(
                //                 color: Colors.white,
                //                 fontSize: 25,
                //               ),
                //             ),
                //           ),
                //           const SizedBox(height: 10),
                //           ElevatedButton(
                //             onPressed: () async {
                //               Get.offAllNamed(Routes.SelectCompany);
                //             },
                //             style: ElevatedButton.styleFrom(
                //               backgroundColor:  const Color.fromARGB(255, 91, 19, 128),
                //               shape: RoundedRectangleBorder(
                //                 borderRadius: BorderRadius.circular(30),
                //               ),
                //               padding: const EdgeInsets.symmetric(
                //                 horizontal: 100,
                //                 vertical: 15,
                //               ),
                //             ),
                //             child: Text(
                //               'Authenticate',
                //               style: gilroyMedium(
                //                 color: Colors.white,
                //                 fontSize: 20,
                //               ),
                //             ),
                //           ),
                //         ],
                //       ),
                //     ),
                //   ),
                // ),
                // Form Section
                Expanded(
                  flex: 3,
                  child: Container(
                    margin: const EdgeInsets.only(top: 0),
                    decoration: BoxDecoration(
                      color: theme.scaffoldBackgroundColor,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 100,
                              height: 5,
                              decoration: BoxDecoration(
                                color: Colors.deepPurple,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),

                            const SizedBox(height: 20),

                          /// Username Field with validation
                          TextFormField(
                            controller: controller.DriverUserName,
                            readOnly: true,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter username';
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              prefixIcon: _buildPrefixIcon(Icons.person),
                              hintText: 'Username',
                              hintStyle: gilroyMedium(color: Colors.white),
                              filled: true,
                              fillColor: const Color.fromARGB(255, 91, 19, 128),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: BorderSide.none,
                              ),
                              errorStyle: const TextStyle(color: Colors.redAccent),
                            ),
                            style: const TextStyle(color: Colors.white, fontSize: 22),
                          ),

                          const SizedBox(height: 20),

                          /// Password Field with validation
                          TextFormField(
                            controller: controller.DriverPassword,
                            obscureText: _obscureText,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter password';
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              prefixIcon: _buildPrefixIcon(Icons.lock),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureText ? Icons.visibility_off : Icons.visibility,
                                  color: Colors.white,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscureText = !_obscureText;
                                  });
                                },
                              ),
                              hintText: 'Password',
                              hintStyle: gilroyMedium(color: Colors.white),
                              filled: true,
                              fillColor: const Color.fromARGB(255, 91, 19, 128),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: BorderSide.none,
                              ),
                              errorStyle: const TextStyle(color: Colors.redAccent),
                            ),
                            style: const TextStyle(color: Colors.white, fontSize: 22),
                          ),

                          const SizedBox(height: 20),

                          /// 🔥 FIX: Both buttons inside a single Row
                          Row(
                            children: [
                              // 🟩 Light Green Login Button
                              Expanded(
                                child: Obx(() {
                                  final bool isLoggingIn =
                                      controller.PostAuthLoader.value;
                                  return ElevatedButton(
                                    onPressed: isLoggingIn
                                        ? null
                                        : () async {
                                            if (_formKey.currentState!
                                                .validate()) {
                                              bool hasPermission =
                                                  await _handleLocationPermission();
                                              if (hasPermission) {
                                                await controller.authApi();
                                              }
                                            }
                                          },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      disabledBackgroundColor: Colors.green,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 14),
                                    ),
                                    child: isLoggingIn
                                        ? const ButtonLoadingSpinner(size: 22)
                                        : Text(
                                            'Login',
                                            style: gilroyMedium(
                                              color: Colors.white,
                                              fontSize: 18,
                                            ),
                                          ),
                                  );
                                }),
                              ),

                              const SizedBox(width: 12),

                              // 🌲 Authenticate Button
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () async {
                                    controller.DriverPassword.clear();
                                    Get.offAllNamed(Routes.SelectCompany);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color.fromARGB(255, 91, 19, 128),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                  ),
                                  child: Text(
                                    'Authenticate',
                                    style: gilroyMedium(
                                      color: Colors.white,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              "Your live location is shared with the CabFlow dispatch system",
                              maxLines: 1,
                              style: gilroyMedium(
                                color: theme.textTheme.bodyMedium?.color,
                                fontSize: 11,
                              ),
                            ),
                          ),

                          // 🌟 FINGERPRINT BIOMETRIC BUTTON DESIGN (Visible only when enabled in Settings)
                          if (_isBiometricEnabled) ...[
                            const SizedBox(height: 18),
                            Column(
                              children: [
                                Row(
                                  children: [
                                    const Expanded(
                                      child: Divider(
                                        color: Colors.black,
                                        thickness: 1.5,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 14.0),
                                      child: Text(
                                        "OR",
                                        style: gilroySemiBold(
                                          color: Colors.black,
                                          fontSize: 16,
                                          latterSpacing: 1.5,
                                        ),
                                      ),
                                    ),
                                    const Expanded(
                                      child: Divider(
                                        color: Colors.black,
                                        thickness: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: _handleBiometricLogin,
                                    borderRadius: BorderRadius.circular(30),
                                    splashColor: Colors.deepPurpleAccent.withValues(alpha: 0.4),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
                                      decoration: BoxDecoration(
                                        color: const Color.fromARGB(255, 91, 19, 128),
                                        borderRadius: BorderRadius.circular(30),
                                        border: Border.all(
                                          color: _hasBiometricCredentials
                                              ? const Color(0xFF25D366).withValues(alpha: 0.85)
                                              : const Color.fromARGB(255, 91, 19, 128),
                                          width: 1.8,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: _hasBiometricCredentials
                                                ? const Color(0xFF25D366).withValues(alpha: 0.25)
                                                : Colors.deepPurple.withValues(alpha: 0.2),
                                            blurRadius: 10,
                                            spreadRadius: 1,
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        // mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment: MainAxisAlignment.start,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: _hasBiometricCredentials
                                                  ?  Colors.white
                                                  : Colors.white.withValues(alpha: 0.12),
                                            ),
                                            child: Icon(
                                              Icons.fingerprint,
                                              color: _hasBiometricCredentials
                                                  ? const Color.fromARGB(255, 91, 19, 128)
                                                  : Colors.white,
                                              size: 26,
                                            ),
                                          ),
                                          const SizedBox(width: 20),
                                          Text(
                                            "Sign In With Fingerprint",
                                            style: gilroySemiBold(
                                              color: Colors.white,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPrefixIcon(IconData icon) {
    return Container(
      margin: const EdgeInsets.only(left: 10, right: 5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [_buildCircleIcon(icon), const SizedBox(width: 10)],
      ),
    );
  }

  Widget _buildCircleIcon(IconData icon) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(
          color: Colors.lightBlueAccent.withOpacity(0.5),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(5),
      child: Icon(icon, color: Colors.deepPurple, size: 30),
    );
  }
}



//======================
// import 'package:driver_app_alpha/Component/Network/API.dart';
// import 'package:driver_app_alpha/Component/textStyle.dart';
// import 'package:driver_app_alpha/Routes/app_pages.dart';
// import 'package:driver_app_alpha/View/Auth/Controller/auth_controller.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:geolocator/geolocator.dart';
// import '../../Component/color.dart';
//
// class LoginScreen extends StatefulWidget {
//   @override
//   _LoginScreenState createState() => _LoginScreenState();
// }
//
// class _LoginScreenState extends State<LoginScreen> {
//
//   bool _obscureText = true;
//   bool _keepLoggedIn = true;
//
//   AuthController controller = Get.find<AuthController>();
//   final _formKey = GlobalKey<FormState>();
//
//   @override
//   void initState() {
//     super.initState();
//     controller.DriverUserName.text = Api().sp.read('selected_driver_name') ?? "";
//
//   }
//   Future<bool> _handleLocationPermission() async {
//     bool serviceEnabled;
//     LocationPermission permission;
//
//     // Check karein ke GPS on hai ya nahi
//     serviceEnabled = await Geolocator.isLocationServiceEnabled();
//     if (!serviceEnabled) {
//       Get.snackbar("Location Error", "Please enable location services to login.");
//       return false;
//     }
//
//     // Permission check karein
//     permission = await Geolocator.checkPermission();
//     if (permission == LocationPermission.denied) {
//       permission = await Geolocator.requestPermission();
//       if (permission == LocationPermission.denied) {
//         Get.snackbar("Permission Denied", "Location permission is required to login.");
//         return false;
//       }
//     }
//
//     if (permission == LocationPermission.deniedForever) {
//       Get.snackbar(
//           backgroundColor: Colors.white,
//           "Permission Denied", "");
//       return false;
//     }
//
//     return true;
//   }
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           child: SizedBox(
//             height: MediaQuery.of(context).size.height,
//             child: Column(
//               children: [
//
//                 // Top Image and Title Section remains the same
//
//                 Expanded(
//                   flex: 2,
//                   child: Stack(
//                     children: [
//                       const Opacity(opacity: 0.2),
//                       Container(
//                         width: double.infinity,
//                         decoration: const BoxDecoration(
//                           image: DecorationImage(
//                             image: AssetImage('assets/login.png'),
//                             fit: BoxFit.cover,
//                           ),
//                         ),
//                       ),
//
//                       Positioned(
//                         left: 20,
//                         bottom: 40,
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               "Log In",
//                               style: gilroySemiBold(
//                                 color: DynamicColors.whiteColor,
//                                 fontSize: 30,
//                               ),
//                             ),
//
//                             const SizedBox(height: 5),
//
//                             Text(
//                               'Please Sign in to Continue',
//                               style: gilroyMedium(
//                                 color: Colors.white,
//                                 fontSize: 22,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 // Form Section
//                 Expanded(
//                   flex: 3,
//                   child: Container(
//                     margin: const EdgeInsets.only(top: 0),
//                     decoration: BoxDecoration(
//                       color: theme.scaffoldBackgroundColor,
//                       borderRadius: const BorderRadius.only(
//                         topLeft: Radius.circular(30),
//                         topRight: Radius.circular(30),
//                       ),
//                     ),
//                     padding: const EdgeInsets.all(16),
//                     child: Form(
//                       key: _formKey,
//                       child: Column(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           Container(
//                             width: 120,
//                             height: 5,
//                             decoration: BoxDecoration(
//                               color: Colors.deepPurple,
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                           ),
//
//                           const SizedBox(height: 50),
//
//                           /// Username Field with validation
//                           TextFormField(
//                             controller: controller.DriverUserName,
//                             validator: (value) {
//                               if (value == null || value.trim().isEmpty) {
//                                 return 'Please enter username';
//                               }
//                               return null;
//                             },
//
//                             decoration: InputDecoration(
//                               prefixIcon: _buildPrefixIcon(Icons.person),
//                               hintText: 'Username',
//                               hintStyle: gilroyMedium(color: Colors.white),
//                               filled: true,
//                               fillColor: const Color.fromARGB(255, 91, 19, 128),
//                               border: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(30),
//                                 borderSide: BorderSide.none,
//                               ),
//                               errorStyle: const TextStyle(
//                                 color: Colors.redAccent,
//                               ),
//                             ),
//                             style: const TextStyle(
//                               color: Colors.white,
//                               fontSize: 22,
//                             ),
//                           ),
//
//                           const SizedBox(height: 20),
//
//                           /// Password Field with validation
//                           TextFormField(
//                             controller: controller.DriverPassword,
//                             obscureText: _obscureText,
//                             validator: (value) {
//                               if (value == null || value.trim().isEmpty) {
//                                 return 'Please enter password';
//                               }
//                               return null;
//                             },
//
//                             decoration: InputDecoration(
//                               prefixIcon: _buildPrefixIcon(Icons.lock),
//                               suffixIcon: IconButton(
//                                 icon: Icon(
//                                   _obscureText
//                                       ? Icons.visibility_off
//                                       : Icons.visibility,
//                                   color: Colors.white,
//                                 ),
//                                 onPressed: () {
//                                   setState(() {
//                                     _obscureText = !_obscureText;
//                                   });
//                                 },
//                                ),
//
//                               hintText: 'Password',
//                               hintStyle: gilroyMedium(color: Colors.white),
//                               filled: true,
//                               fillColor: const Color.fromARGB(255, 91, 19, 128),
//                               border: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(30),
//                                 borderSide: BorderSide.none,
//                               ),
//                               errorStyle: const TextStyle(
//                                 color: Colors.redAccent,
//                               ),
//                             ),
//                             style: const TextStyle(
//                               color: Colors.white,
//                               fontSize: 22,
//                             ),
//                           ),
//
//
//                           const SizedBox(height: 10),
//
//                           Padding(
//                             padding: const EdgeInsets.only(left: 20, right: 10),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text(
//                                   'Keep me Login',
//                                   style: gilroyMedium(
//                                     fontSize: 18,
//                                     color: const Color.fromARGB(
//                                       255,
//                                       91,
//                                       19,
//                                       128,
//                                     ),
//                                   ),
//                                 ),
//
//                                 Transform.scale(
//                                   scale: 0.70,
//                                   child: Switch(
//                                     value: _keepLoggedIn,
//                                     onChanged: (value) {
//                                       setState(() {
//                                         _keepLoggedIn = value;
//                                       });
//                                     },
//                                     activeColor: Colors.green,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//
//                           const SizedBox(height: 20),
//
//                           // ElevatedButton(
//                           //   onPressed: () {
//                           //
//                           //         controller.authApi();
//                           //     // if (_formKey.currentState!.validate()) {
//                           //     //   //  Get.toNamed(Routes.tokenScreen);
//                           //     // }
//                           //
//                           //
//                           //   },
//                           //   style: ElevatedButton.styleFrom(
//                           //     backgroundColor: const Color.fromARGB(
//                           //       255,
//                           //       63,
//                           //       172,
//                           //       67,
//                           //     ),
//                           //     shape: RoundedRectangleBorder(
//                           //       borderRadius: BorderRadius.circular(30),
//                           //     ),
//                           //     padding: const EdgeInsets.symmetric(
//                           //       horizontal: 100,
//                           //       vertical: 15,
//                           //     ),
//                           //   ),
//                           //   child: Text(
//                           //     'Login',
//                           //     style: gilroyMedium(
//                           //       color: Colors.white,
//                           //       fontSize: 25,
//                           //     ),
//                           //   ),
//                           // ),
//                           ElevatedButton(
//                             onPressed: () async {
//                               // 1. Pehle form validation check karein
//                               if (_formKey.currentState!.validate()) {
//
//                                 // 2. Location check karein (Naya logic)
//                                 bool hasPermission = await _handleLocationPermission();
//
//                                 if (hasPermission) {
//                                   // Agar location hai, tabhi API call hogi
//                                   controller.authApi();
//                                 }
//                               }
//                             },
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: const Color.fromARGB(255, 63, 172, 67),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(30),
//                               ),
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 100,
//                                 vertical: 15,
//                               ),
//                             ),
//                             child: Text(
//                               'Login',
//                               style: gilroyMedium(
//                                 color: Colors.white,
//                                 fontSize: 25,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildPrefixIcon(IconData icon) {
//     return Container(
//       margin: const EdgeInsets.only(left: 10, right: 5),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [_buildCircleIcon(icon), const SizedBox(width: 10)],
//       ),
//     );
//   }
//
//   Widget _buildCircleIcon(IconData icon) {
//     return Container(
//       decoration: BoxDecoration(
//         shape: BoxShape.circle,
//         color: Colors.white,
//         border: Border.all(
//           color: Colors.lightBlueAccent.withOpacity(0.5),
//           width: 1,
//         ),
//       ),
//       padding: const EdgeInsets.all(5),
//       child: Icon(icon, color: Colors.deepPurple, size: 30),
//     );
//   }
// }
///===================
// class _LoginScreenState extends State<LoginScreen> {
//
//   bool _obscureText = true;
//   bool _keepLoggedIn = true;
//
//   AuthController controller = Get.put(AuthController());
//   final _formKey = GlobalKey<FormState>();
//
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           child: SizedBox(
//             height: MediaQuery.of(context).size.height,
//             child: Column(
//               children: [
//                 Expanded(
//                   flex: 2,
//                   child: Stack(
//                     children: [
//                       Opacity(opacity: 0.2),
//                       Container(
//                         width: double.infinity,
//                         decoration: BoxDecoration(
//                           image: DecorationImage(
//                             image: AssetImage('assets/login.png'),
//                             fit: BoxFit.cover,
//                           ),
//                         ),
//                       ),
//                       Positioned(
//                         left: 20,
//                         bottom: 40,
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               "Log In",
//                               style: gilroySemiBold(
//                                   color:DynamicColors.whiteColor,
//                                   fontSize: 30,
//                                   // fontWeight: FontWeight.w700
//                               ),
//                             ),
//                              SizedBox(height: 5),
//                              Text(
//                               'Please Sign in to Continue',
//                               style: gilroyMedium(
//                                 color: Colors.white,
//                                 fontSize: 22,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Expanded(
//                   flex: 3,
//                   child: Container(
//                     margin: EdgeInsets.only(top: 0),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.only(
//                         topLeft: Radius.circular(30),
//                         topRight: Radius.circular(30),
//                       ),
//                     ),
//                     padding: const EdgeInsets.all(20),
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Container(
//                           width: 140,
//                           height: 5,
//                           decoration: BoxDecoration(
//                             color: Colors.deepPurple,
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                         ),
//                         SizedBox(height: 120),
//                         Column(
//                           children: [
//
//                             TextFormField(
//                               controller: controller.DriverUserName,
//                               decoration: InputDecoration(
//                                 prefixIcon: Container(
//                                   margin: EdgeInsets.only(left: 1),
//                                   child: Row(
//                                     mainAxisSize: MainAxisSize.min,
//                                     children: [
//                                       SizedBox(width: 10),
//                                       _buildCircleIcon(Icons.person),
//                                       SizedBox(width: 12),
//                                     ],
//                                   ),
//                                 ),
//                                 hintText: 'Username',
//                                 hintStyle: gilroyMedium(color: Colors.white),
//                                 filled: true,
//                                 fillColor: Color.fromARGB(255, 91, 19, 128),
//                                 border: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(30),
//                                   borderSide: BorderSide.none,
//                                 ),
//                               ),
//                               style: TextStyle(color: Colors.white, fontSize: 22),
//                             ),
//                             SizedBox(height: 20),
//                             TextField(
//                               controller: controller.DriverPassword,
//                               obscureText: _obscureText,
//                               decoration: InputDecoration(
//                                 prefixIcon: Container(
//                                   margin: EdgeInsets.only(left: 1),
//                                   child: Row(
//                                     mainAxisSize: MainAxisSize.min,
//                                     children: [
//                                       SizedBox(width: 10),
//                                       _buildCircleIcon(Icons.lock),
//                                       SizedBox(width: 12),
//                                     ],
//                                   ),
//                                 ),
//                                 suffixIcon: IconButton(
//                                   icon: Icon(
//                                     _obscureText
//                                         ? Icons.visibility_off
//                                         : Icons.visibility,
//                                     color: Colors.white,
//                                   ),
//                                   onPressed: () {
//                                     setState(() {
//                                       _obscureText = !_obscureText;
//                                     });
//                                   },
//                                 ),
//                                 hintText: 'Password',
//                                 filled: true,
//                                 fillColor: Color.fromARGB(255, 91, 19, 128),
//                                 hintStyle: gilroyMedium(color: Colors.white),
//                                 border: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(30),
//                                   borderSide: BorderSide.none,
//                                 ),
//                               ),
//                               style: TextStyle(color: Colors.white, fontSize: 22),
//                             ),
//                           ],
//                         ),
//                         SizedBox(height: 30),
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Text(
//                               'Keep me Login',
//                               style: gilroyMedium(fontSize: 18),
//                             ),
//                             Transform.scale(
//                               scale: 0.70,
//                               child: Switch(
//                                 value: _keepLoggedIn,
//                                 onChanged: (value) {
//                                   setState(() {
//                                     _keepLoggedIn = value;
//                                   });
//                                 },
//                                 activeColor: Colors.green,
//                               ),
//                             ),
//                           ],
//                         ),
//                         SizedBox(height: 20),
//                         ElevatedButton(
//                           onPressed: () {
//                             if(controller.DriverUserName.text==""||controller.DriverPassword.text==""){
//                               BotToast.showText(text: "Please Enter Your Details");
//                             }
//                             else{
//                               Get.toNamed(Routes.tokenScreen);
//                             }
//                           },
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: const Color.fromARGB(255, 63, 172, 67),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(30),
//                             ),
//                             padding:
//                                 EdgeInsets.symmetric(horizontal: 100, vertical: 15),
//                           ),
//                           child: Text(
//                             'Login',
//                             style: gilroyMedium(color: Colors.white, fontSize: 25),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//
//   Widget _buildCircleIcon(IconData icon) {
//     double heights = MediaQuery.of(context).size.height;
//     double widths = MediaQuery.of(context).size.width;
//     return Container(
//       decoration: BoxDecoration(
//         shape: BoxShape.circle,
//         color: Colors.white,
//         border: Border.all(
//             color: Colors.lightBlueAccent.withOpacity(0.5), width: 1),
//       ),
//       padding: EdgeInsets.all(5),
//       child: Icon(
//         icon,
//         color: Colors.deepPurple,
//         size: 30,
//       ),
//     );
//   }
//
//
// }

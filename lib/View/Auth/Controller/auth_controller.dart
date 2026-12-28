import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:driver_app_alpha/Component/Network/API.dart';
import 'package:driver_app_alpha/Component/preload_navigation.dart';
import 'package:driver_app_alpha/Component/location_disclosure_dialog.dart';
import 'package:driver_app_alpha/Component/notification_disclosure_dialog.dart';
import 'package:driver_app_alpha/Location/location_controller.dart';
import 'package:driver_app_alpha/Routes/app_pages.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/DriverDeshboard/controller/controller.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:location/location.dart' hide LocationAccuracy;
import 'package:dio/dio.dart';
import 'package:driver_app_alpha/Location/location_services.dart';
import 'package:driver_app_alpha/Services/biometric_auth_service.dart';
import '../Model/select_company_model.dart' ;

class AuthController extends GetxController {


  /// >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> login Function

  TextEditingController DriverUserName = TextEditingController();
  TextEditingController DriverPassword = TextEditingController();
  RxBool PostAuthLoader = false.obs;


  WebSocketChannel? _channel;
  Timer? _locationTimer;

  @override
  void onInit() {
    super.onInit();

    // ✅ Ye line add karein: Agar LocationController nahi mila toh initialize kar do
    if (!Get.isRegistered<LocationController>()) {
      Get.put(LocationController(), permanent: true);
    }

    var token = Api().sp.read('token');
    if (token != null && token != "") {
      initDriverTracking();
    }
  }

  void initDriverTracking () {
    final driverId = Api( ).sp.read('id');
    if (driverId == null) {
      print("⚠️ WebSocket: Driver ID nahi mila, tracking start nahi hui.");
      return;
    }

    try {
      print("🔄 WebSocket: Connecting to server...");

      // Connection Establish
      _channel = WebSocketChannel.connect(
        // Uri.parse('ws://192.168.110.5:5000/websocket/driver-tracking'),
        // Uri.parse('ws://158.220.92.206:5000/websocket/driver-tracking'),
        Uri.parse('wss://www.nexustechnologys.com/websocket/driver-tracking'),
      );

      _channel!.ready.catchError((error) {
        print("❌ WS Handshake Error: $error");
      });

      // Server ke responses listen karein (For Debugging)
      _channel!.stream.listen(
        (message) => print("📩 WS Server Response: $message"),
        onError: (error) => print("❌ WS Connection Error: $error"),
        onDone: () => print("🔌 WS Connection Closed"),
        cancelOnError: true,
      );

      // 5 second ka interval timer
      _locationTimer?.cancel(); // Purana timer clear karein
      _locationTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
        _sendLiveLocation(driverId);
      });

    } catch (e) {
      print("❌ WS Exception: $e");
    }
  }

  void _sendLiveLocation(dynamic driverId) {
    if (_channel == null) return;

    try {
      // ✅ Check karein ke kya LocationController registered hai?
      if (Get.isRegistered<LocationController>()) {
        final locationController = Get.find<LocationController>();
        double? lat = locationController.userLocation.value?.latitude;
        double? lng = locationController.userLocation.value?.longitude;

        if (lat != null && lng != null) {
          final data = {
            "driver_id": driverId,
            "latitude": lat,
            "longitude": lng,
            "zone": Api().sp.read('last_known_zone') ?? "",
            "timestamp": DateTime.now().toIso8601String(),
          };

          _channel!.sink.add(jsonEncode(data));
          print("🚀 WS Sent: $data");
        }
      } else {
        print("📍 WS: LocationController abhi registered nahi hai...");
        // Option: Agar yahan zarurat ho toh Get.put bhi kar sakte hain
      }
    } catch (e) {
      print("❌ WS Send Error: $e");
    }
  }

  // authApi() async {
  //   PostAuthLoader.value = true;
  //
  //   try {
  //     // 1. Firebase Token lena
  //     var fcmToken = await FirebaseMessaging.instance.getToken();
  //
  //     // 2. LocationController se current Lat/Lng nikalna
  //     // Kyunke SelectCompany screen par humne isse put kiya tha, yahan find ho jayega
  //     final locationController = Get.find<LocationController>();
  //
  //     double? lat = locationController.userLocation.value?.latitude;
  //     double? lng = locationController.userLocation.value?.longitude;
  //
  //     print("FCM Token: $fcmToken");
  //     print("Sending Location -> Lat: $lat, Lng: $lng");
  //
  //     // 3. Form Data taiyar karna
  //     var formData = {
  //       "username": DriverUserName.text,
  //       "password": DriverPassword.text,
  //       "fcm_token": fcmToken ?? "",
  //       "latitude": lat ?? 0.0, // Agar location na mile to 0.0 bhejega
  //       "longitude": lng ?? 0.0,
  //     };
  //
  //     var response = await Api().post(
  //       formData,
  //       "drivers/login",
  //       auth: false,
  //     );
  //
  //     if (response.statusCode == 200) {
  //       DriverUserName.clear();
  //       DriverPassword.clear();
  //
  //       // Data Save karna
  //       Api().sp.write('token', response.data['token']);
  //       Api().sp.write('id', response.data['driverInfo']['id']);
  //       Api().sp.write('session_status', response.data['driverInfo']['session_status']);
  //
  //       print("Session Status: ${response.data['driverInfo']['session_status']}");
  //       // Get.find<TimerController>().startSessionTimer();
  //       final controller = Get.find<TimerController>();
  //       controller.startSessionTimer();
  //       controller.startSocketSession();
  //       // NTG Check
  //       bool isNTGDone = Api().sp.read('NTG') ?? false;
  //       print("NTG Value: $isNTGDone");
  //
  //       if (isNTGDone) {
  //         Get.offAllNamed(Routes.driverDashboard);
  //       } else {
  //         Get.offAllNamed(Routes.tokenScreen);
  //       }
  //
  //       print("-----------------------User Login Successful");
  //     }
  //   } catch (e) {
  //     print("Error in authApi: $e");
  //     Get.snackbar("Error", "Something went wrong during login");
  //   } finally {
  //     PostAuthLoader.value = false;
  //   }
  /// Coordinates se Postal Code / Zone nikalna (Native + Multi-layer HTTP fallback)
  Future<String> fetchPostcodeFromCoordinates(double lat, double lng) async {
    String postcode = "";

    // 1. Native Geocoding (placemarkFromCoordinates)
    try {
      debugPrint("🔍 [Zone] Trying native placemarkFromCoordinates for lat=$lat, lng=$lng...");
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng)
          .timeout(const Duration(seconds: 4));
      for (var place in placemarks) {
        if (place.postalCode != null && place.postalCode!.trim().isNotEmpty) {
          postcode = place.postalCode!.trim();
          debugPrint("📮 [Zone] Found postcode from native Placemark: $postcode");
          return postcode;
        }
      }
    } catch (e) {
      debugPrint("⚠️ [Zone] Native placemark error: $e");
    }

    // 2. OpenStreetMap Nominatim Reverse Geocoding API (Fallback 1)
    try {
      debugPrint("🔍 [Zone] Trying Nominatim reverse geocode for lat=$lat, lng=$lng...");
      final dio = Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 5),
        headers: {
          'User-Agent': 'NexusDriverApp/1.0',
          'Accept': 'application/json',
        },
      ));
      final response = await dio.get(
        'https://nominatim.openstreetmap.org/reverse',
        queryParameters: {
          'format': 'jsonv2',
          'lat': lat,
          'lon': lng,
          'addressdetails': '1',
        },
      );
      if (response.statusCode == 200 && response.data != null) {
        final address = response.data['address'];
        if (address != null && address['postcode'] != null) {
          postcode = address['postcode'].toString().trim();
          if (postcode.isNotEmpty) {
            debugPrint("📮 [Zone] Found postcode from Nominatim: $postcode");
            return postcode;
          }
        }
      }
    } catch (e) {
      debugPrint("⚠️ [Zone] Nominatim fallback error: $e");
    }

    // 3. BigDataCloud Reverse Geocoding API (Fallback 2)
    try {
      debugPrint("🔍 [Zone] Trying BigDataCloud reverse geocode for lat=$lat, lng=$lng...");
      final dio = Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 5),
      ));
      final response = await dio.get(
        'https://api.bigdatacloud.net/data/reverse-geocode-client',
        queryParameters: {
          'latitude': lat,
          'longitude': lng,
          'localityLanguage': 'en',
        },
      );
      if (response.statusCode == 200 && response.data != null) {
        final pc = response.data['postcode'];
        if (pc != null && pc.toString().trim().isNotEmpty) {
          postcode = pc.toString().trim();
          debugPrint("📮 [Zone] Found postcode from BigDataCloud: $postcode");
          return postcode;
        }
      }
    } catch (e) {
      debugPrint("⚠️ [Zone] BigDataCloud fallback error: $e");
    }

    return postcode;
  }

  authApi() async {
    PostAuthLoader.value = true;

    try {
      // 1. Show Notification Disclosure Dialog if not already granted
      await showNotificationDisclosureDialog();

      // 2. Get FCM Token safely (Wait for APNs token on iOS with retry loop)
      String? fcmToken;
      try {
        if (Platform.isIOS) {
          for (int i = 0; i < 5; i++) {
            String? apnsToken = await FirebaseMessaging.instance.getAPNSToken();
            if (apnsToken != null) {
              debugPrint("🍏 APNs Token Ready: $apnsToken");
              break;
            }
            debugPrint("⏳ Waiting for APNs token... attempt ${i + 1}/5");
            await Future.delayed(const Duration(seconds: 1));
          }
        }
        fcmToken = await FirebaseMessaging.instance.getToken();
      } catch (e) {
        debugPrint("⚠️ FCM Token fetch error: $e");
      }

      // ════════════════════════════════════════════════
      // 🔑 FCM TOKEN DEBUG
      debugPrint('');
      debugPrint('════════════════════════════════════════════════');
      debugPrint('🔑  FCM TOKEN (LOGIN API)');
      debugPrint('════════════════════════════════════════════════');
      debugPrint('$fcmToken');
      debugPrint('════════════════════════════════════════════════');
      debugPrint('');
      // ════════════════════════════════════════════════

      // 2. Fresh Location nikalna with permission check & fallbacks
      final locationController = Get.find<LocationController>();
      double lat = 0.0;
      double lng = 0.0;

      try {
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          final bool agreed = await showLocationDisclosureDialog();
          if (agreed) {
            permission = await Geolocator.requestPermission();
          }
        }

        Position? position;
        if (permission == LocationPermission.always ||
            permission == LocationPermission.whileInUse) {
          try {
            position = await Geolocator.getCurrentPosition(
              locationSettings: const LocationSettings(
                accuracy: LocationAccuracy.high,
                timeLimit: Duration(seconds: 5),
              ),
            );
          } catch (posErr) {
            debugPrint("⚠️ getCurrentPosition failed / timed out: $posErr");
          }

          if (position == null) {
            try {
              position = await Geolocator.getLastKnownPosition();
              debugPrint("📍 Using last known position: ${position?.latitude}, ${position?.longitude}");
            } catch (lastPosErr) {
              debugPrint("⚠️ getLastKnownPosition error: $lastPosErr");
            }
          }
        }

        if (position != null) {
          lat = position.latitude;
          lng = position.longitude;
          locationController.updateUserLocation(LocationData.fromMap({
            'latitude': lat,
            'longitude': lng,
          }));
        } else if (locationController.userLocation.value != null) {
          lat = locationController.userLocation.value!.latitude ?? 0.0;
          lng = locationController.userLocation.value!.longitude ?? 0.0;
        } else {
          try {
            await LocationService.instance.getUserLocation(controller: locationController);
          } catch (_) {}
          lat = locationController.userLocation.value?.latitude ?? 0.0;
          lng = locationController.userLocation.value?.longitude ?? 0.0;
        }
      } catch (locationError) {
        debugPrint("⚠️ Location fetch error: $locationError");
      }

      debugPrint("📍 Driver Coordinates for Zone -> Lat: $lat, Lng: $lng");

      // 3. Postcode / Zone nikalna coordinates se (Native + HTTP Fallback)
      String zone = "";
      if (lat != 0.0 || lng != 0.0) {
        zone = await fetchPostcodeFromCoordinates(lat, lng);
      }

      // Agar device abhi coordinate resolve na kar paye toh pichla saved zone use karein
      if (zone.isEmpty) {
        zone = Api().sp.read('last_known_zone') ?? "";
        if (zone.isNotEmpty) {
          debugPrint("📮 Using last known zone from storage: $zone");
        }
      } else {
        Api().sp.write('last_known_zone', zone);
      }

      debugPrint("📮 Driver Current Postcode (Zone) to send: '$zone'");

      // 4. Form Data
      var formData = {
        "username": DriverUserName.text,
        "password": DriverPassword.text,
        "fcm_token": fcmToken,
        "zone": zone,
        "latitude": lat,
        "longitude": lng,
      };

      debugPrint("📤 Login API Payload: $formData");

      var response = await Api().post(
        formData,
        "drivers/login",
        auth: false,
        isProgressShow: true,
      );

      debugPrint("📥 Login API Response Status: ${response.statusCode}");

      if (response.statusCode == 200) {
        // Save credentials for biometric login
        BiometricAuthService.saveCredentials(
          username: DriverUserName.text,
          password: DriverPassword.text,
        );

        DriverUserName.clear();
        DriverPassword.clear();

        Api().sp.write('token', response.data['token']);
        Api().sp.write('id', response.data['driverInfo']['id']);
        Api().sp.write('session_status', response.data['driverInfo']['session_status']);
        if (response.data['driverInfo'] != null && response.data['driverInfo']['company_id'] != null) {
          Api().sp.write('company_id', response.data['driverInfo']['company_id'].toString());
        }

        debugPrint("✅ Session Status: ${response.data['driverInfo']['session_status']}");

        final controller = Get.find<TimerController>();
        controller.startSessionTimer();
        controller.startSocketSession();

        bool isNTGDone = Api().sp.read('NTG') ?? false;
        debugPrint("🔐 NTG Value: $isNTGDone");

        if (isNTGDone) {
          await preloadDashboardData();
          Get.offAllNamed(Routes.driverDashboard);
        } else {
          Get.offAllNamed(Routes.tokenScreen);
        }

        debugPrint("✅ User Login Successful");
      }
    } catch (e) {
      debugPrint("❌ Error in authApi: $e");
      Get.snackbar("Error", "Something went wrong during login");
    } finally {
      PostAuthLoader.value = false;
    }
  }
/// >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> NTG Function
  TextEditingController nTG = TextEditingController();
  RxBool NTGLoad = false.obs;
  verifyNTG() async {
    NTGLoad.value = true;
    try {
      var formData = {
        "driver_access_token": nTG.text,
        "id": Api().sp.read("id"),
      };
      print("Sending ID: ${Api().sp.read('id')}");
      var response = await Api().post(
        formData,
        "drivers/verifytoken",
        auth: true,
        isProgressShow: true,
      );
      if (response != null && response.statusCode == 200) {
        Api().sp.write('NTG', true);
        nTG.clear();
        await preloadDashboardData();
        Get.offAllNamed(Routes.driverDashboard);
        print("-----------------------NTG Okay");
      }
    } finally {
      NTGLoad.value = false;
    }
  }



TextEditingController companyID = TextEditingController();
  SelectCompanyModel? selectCompanyModel;
  RxBool selectCompanyLoader = false.obs;
  selectCompany() async
  {
    selectCompanyLoader(true);
    var response = await Api().get("drivers/company/${companyID.text}",);
    if (response.statusCode == 200) {
     selectCompanyModel = SelectCompanyModel.fromJson(response.data);
    }
    selectCompanyLoader(false);
    update();
  }

}


///>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> Check Location & then rout
class AuthMiddleware extends GetMiddleware {


  // checkUserLogin()  {
  // // optional splash delay
  //   var token = Api().sp.read('token');
  //   if (token != null && token != "") {
  //     Get.offAllNamed(Routes.driverDashboard); // User already logged in
  //   } else {
  //     Get.offAllNamed(Routes.SelectCompany); // Go to login page
  //   }
  // }

  @override
  RouteSettings? redirect(String? route) {
    var token = Api().sp.read('token');
    var ntg = Api().sp.read('NTG');
    var isCompanySelected = Api().sp.read('company_selected');

    print("MW -> company:$isCompanySelected token:$token ntg:$ntg");

    // ✅ Step 1: Company select nahi hui → SelectCompany (ONLY ONCE)
    if (isCompanySelected == null || isCompanySelected == false) {
      print("Company Selected Middleware: ${Api().sp.read('company_selected')}");

      return const RouteSettings(name: Routes.SelectCompany);
    }

    // ✅ Step 2: Token + NTG dono hain → Dashboard
    if (token != null && token.toString().isNotEmpty && ntg != null) {
      return const RouteSettings(name: Routes.driverDashboard);
    }

    // ✅ Step 3: Token hai lekin NTG missing → NTG screen
    if (token != null && token.toString().isNotEmpty && ntg == null) {
      return const RouteSettings(name: Routes.tokenScreen);
    }

    // ✅ Step 4: Default → Login
    print("Company Selected Middleware: ${Api().sp.read('company_selected')}");
    return const RouteSettings(name: Routes.loginScreen);

  }
}
//   @override
//   RouteSettings? redirect(String? route) {
//     Future.delayed(Duration(seconds: 2));
//     var token = Api().sp.read('token');
//     var ntg =Api().sp.read('NTG');
//     if (token != null && token != "" && ntg != null) {
//       return const RouteSettings(name: Routes.driverDashboard);
//      }
//     if (token != null && token != "" && ntg == null){
//       return const RouteSettings(name: Routes.tokenScreen);
//      }
//     else {
//       return const RouteSettings(name: Routes.SelectCompany);
//     }
//   }
// }

import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:location/location.dart' hide LocationAccuracy;

class LocationController extends GetxController {
  final RxBool isAccessingLocation = RxBool(false);
  final RxString errorDescription = RxString("");
///commit
  final Rx<LocationData?> userLocation = Rx<LocationData?>(null);

  void updateIsAccessingLocation(bool b) {
    isAccessingLocation.value = b;
  }

  void updateUserLocation(LocationData data) {
    userLocation.value = data;
  }
  // LocationController.dart ke andar yeh function dalein
  Future<void> getCurrentLocation() async {
    try {
      // Geolocation package ka use karte hue fresh position lena
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high
      );

      LocationData locationData = LocationData.fromMap({
        'latitude': position.latitude,
        'longitude': position.longitude,
        'accuracy': position.accuracy,
        'altitude': position.altitude,
        'speed': position.speed,
        'speed_accuracy': position.speedAccuracy,
        'heading': position.heading,
        'time': position.timestamp.millisecondsSinceEpoch.toDouble(),
      });
      userLocation.value = locationData;
    } catch (e) {
      print("Location fetch karne mein error: $e");
    }
  }
}

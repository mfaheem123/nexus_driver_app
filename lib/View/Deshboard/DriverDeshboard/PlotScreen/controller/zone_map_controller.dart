import 'package:driver_app_alpha/Component/Network/API.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import '../model/login_busy_driver_model.dart';
import '../model/zone_detail_model.dart';

class ZoneMapController extends GetxController {
  final int zoneId;
  final String initialZoneName;

  ZoneMapController({required this.zoneId, this.initialZoneName = ""});

  final RxBool isLoading = true.obs;
  final RxBool isLoadingDrivers = false.obs;
  final Rx<ZoneDetail?> zoneDetail = Rx<ZoneDetail?>(null);
  final RxList<LatLng> polygonPoints = <LatLng>[].obs;
  final RxList<LoginDriverItem> loginDrivers = <LoginDriverItem>[].obs;
  final Rx<LatLng> centerLatLng = const LatLng(24.8607, 67.0011).obs;
  final RxString zoneName = "".obs;

  final MapController mapController = MapController();

  @override
  void onInit() {
    super.onInit();
    if (initialZoneName.isNotEmpty) {
      zoneName.value = initialZoneName;
    }
    fetchZoneById(zoneId);
    fetchLoginDrivers();
  }

  Future<void> fetchZoneById(int id) async {
    try {
      isLoading.value = true;
      debugPrint("📡 Fetching Zone Detail from API for zone_id: $id");

      final response = await Api().get('zones/getbyid/$id');

      if (response != null &&
          response.statusCode == 200 &&
          response.data != null) {
        final parsed = ZoneDetailResponse.fromJson(response.data);
        if (parsed.zone != null) {
          zoneDetail.value = parsed.zone;
          zoneName.value = parsed.zone!.name;

          final pts = parsed.zone!.vertices
              .map((v) => LatLng(v.latitude, v.longitude))
              .toList();
          polygonPoints.assignAll(pts);

          if (pts.isNotEmpty) {
            // Calculate center point (centroid) of the polygon
            double sumLat = 0;
            double sumLng = 0;
            for (final p in pts) {
              sumLat += p.latitude;
              sumLng += p.longitude;
            }
            final center = LatLng(sumLat / pts.length, sumLng / pts.length);
            centerLatLng.value = center;

            WidgetsBinding.instance.addPostFrameCallback((_) {
              try {
                mapController.move(center, 14.5);
              } catch (e) {
                debugPrint("Map move exception: $e");
              }
            });
          }
          debugPrint("✅ Zone detail loaded: ${parsed.zone!.name} with ${pts.length} vertices");
        }
      } else {
        debugPrint("⚠️ Failed to load zone detail: ${response?.statusCode}");
      }
    } catch (e) {
      debugPrint("❌ Error in fetchZoneById: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchLoginDrivers() async {
    try {
      isLoadingDrivers.value = true;
      final dynamic storedCompanyId = Api().sp.read('company_id') ??
          Api().sp.read('selected_company_id') ??
          '3';
      final String companyId = (storedCompanyId != null &&
              storedCompanyId.toString().trim().isNotEmpty)
          ? storedCompanyId.toString().trim()
          : '3';

      debugPrint("📡 Fetching Login-Busy Drivers for company_id: $companyId");

      final response =
          await Api().get('drivers/login-busy?company_id=$companyId');

      if (response != null &&
          response.statusCode == 200 &&
          response.data != null) {
        final parsed = LoginBusyDriversResponse.fromJson(response.data);
        loginDrivers.assignAll(parsed.loginDrivers);
        debugPrint(
            "✅ Loaded ${loginDrivers.length} active login drivers for map");
      } else {
        debugPrint("⚠️ Failed to load login drivers: ${response?.statusCode}");
      }
    } catch (e) {
      debugPrint("❌ Error in fetchLoginDrivers: $e");
    } finally {
      isLoadingDrivers.value = false;
    }
  }

  void refreshAll() {
    fetchZoneById(zoneId);
    fetchLoginDrivers();
  }

  void zoomIn() {
    final currentZoom = mapController.camera.zoom;
    mapController.move(mapController.camera.center, currentZoom + 1);
  }

  void zoomOut() {
    final currentZoom = mapController.camera.zoom;
    mapController.move(mapController.camera.center, currentZoom - 1);
  }

  void recenter() {
    if (polygonPoints.isNotEmpty) {
      mapController.move(centerLatLng.value, 14.5);
    }
  }
}

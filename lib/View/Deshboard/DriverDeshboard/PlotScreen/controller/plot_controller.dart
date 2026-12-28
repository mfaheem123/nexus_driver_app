import 'package:driver_app_alpha/Component/Network/API.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../model/plot_zone_model.dart';

class PlotController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxList<ZoneAvailabilityItem> zones = <ZoneAvailabilityItem>[].obs;
  final RxInt selectedPlotIndex = 0.obs;
  final Rx<int?> selectedZoneId = Rx<int?>(null);
  final RxString selectedZoneName = "".obs;

  Future<void>? _initialFetchFuture;

  @override
  void onInit() {
    super.onInit();
    _initialFetchFuture = fetchZoneAvailability();
  }

  /// Ensures zone availability is loaded once before opening PlotScreen.
  Future<void> ensureLoaded() async {
    if (zones.isNotEmpty) {
      return;
    }
    _initialFetchFuture ??= fetchZoneAvailability();
    await _initialFetchFuture;
  }

  Future<void> fetchZoneAvailability() async {
    try {
      isLoading.value = true;

      final dynamic storedCompanyId = Api().sp.read('company_id') ??
          Api().sp.read('selected_company_id') ??
          '3';
      final String companyId = (storedCompanyId != null &&
              storedCompanyId.toString().trim().isNotEmpty)
          ? storedCompanyId.toString().trim()
          : '3';

      debugPrint("📡 Fetching Plot Zones for company_id: $companyId");

      final response = await Api().get(
        'driver-zones/availability?company_id=$companyId',
      );

      if (response != null &&
          response.statusCode == 200 &&
          response.data != null) {
        final parsed = ZoneAvailabilityResponse.fromJson(response.data);
        if (parsed.data != null) {
          zones.assignAll(parsed.data!);
          debugPrint("✅ Loaded ${zones.length} zones successfully");
          if (zones.isNotEmpty) {
            final String current = (Api().sp.read('last_known_zone') ?? '').toString().toUpperCase();
            int matchIdx = zones.indexWhere((z) => z.zoneName.toUpperCase() == current);
            int idx = (matchIdx != -1) ? matchIdx : 0;
            if (selectedPlotIndex.value < 0 || selectedPlotIndex.value >= zones.length) {
              selectedPlotIndex.value = idx;
            }
            final currentItem = zones[selectedPlotIndex.value];
            selectedZoneId.value = currentItem.zoneId;
            selectedZoneName.value = currentItem.zoneName;
          }
        }
      } else {
        debugPrint("⚠️ Failed to load zones: ${response?.statusCode}");
      }
    } catch (e) {
      debugPrint("❌ Error in fetchZoneAvailability: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void selectPlot(int index) {
    if (index >= 0 && index < zones.length) {
      selectedPlotIndex.value = index;
      selectedZoneId.value = zones[index].zoneId;
      selectedZoneName.value = zones[index].zoneName;
      debugPrint("🎯 Selected plot index: $index, zone: ${zones[index].zoneName}");
    }
  }
}

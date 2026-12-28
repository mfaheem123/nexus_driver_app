class ZoneAvailabilityResponse {
  final bool? success;
  final String? message;
  final int? totalZones;
  final List<ZoneAvailabilityItem>? data;

  ZoneAvailabilityResponse({
    this.success,
    this.message,
    this.totalZones,
    this.data,
  });

  factory ZoneAvailabilityResponse.fromJson(Map<String, dynamic> json) {
    return ZoneAvailabilityResponse(
      success: json['success'] as bool?,
      message: json['message']?.toString(),
      totalZones: json['total_zones'] is int
          ? json['total_zones'] as int
          : int.tryParse(json['total_zones']?.toString() ?? ''),
      data: json['data'] != null && json['data'] is List
          ? (json['data'] as List)
              .map((i) => ZoneAvailabilityItem.fromJson(i as Map<String, dynamic>))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'total_zones': totalZones,
      'data': data?.map((e) => e.toJson()).toList(),
    };
  }
}

class ZoneAvailabilityItem {
  final int? zoneId;
  final String zoneName;
  final String? secondaryName;
  final String availableDrivers;
  final String j0Count;
  final String j15Count;
  final String j30Count;

  ZoneAvailabilityItem({
    this.zoneId,
    required this.zoneName,
    this.secondaryName,
    required this.availableDrivers,
    required this.j0Count,
    required this.j15Count,
    required this.j30Count,
  });

  factory ZoneAvailabilityItem.fromJson(Map<String, dynamic> json) {
    return ZoneAvailabilityItem(
      zoneId: json['zone_id'] is int
          ? json['zone_id'] as int
          : int.tryParse(json['zone_id']?.toString() ?? ''),
      zoneName: json['zone_name']?.toString() ?? '',
      secondaryName: json['secondary_name']?.toString(),
      availableDrivers: json['available_drivers']?.toString() ?? '0',
      j0Count: json['j0_count']?.toString() ?? '0',
      j15Count: json['j15_count']?.toString() ?? '0',
      j30Count: json['j30_count']?.toString() ?? '0',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'zone_id': zoneId,
      'zone_name': zoneName,
      'secondary_name': secondaryName,
      'available_drivers': availableDrivers,
      'j0_count': j0Count,
      'j15_count': j15Count,
      'j30_count': j30Count,
    };
  }
}

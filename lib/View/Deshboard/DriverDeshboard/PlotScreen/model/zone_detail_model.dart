class ZoneDetailResponse {
  final bool? status;
  final ZoneDetail? zone;

  ZoneDetailResponse({this.status, this.zone});

  factory ZoneDetailResponse.fromJson(Map<String, dynamic> json) {
    return ZoneDetailResponse(
      status: json['status'] as bool?,
      zone: json['zone'] != null
          ? ZoneDetail.fromJson(Map<String, dynamic>.from(json['zone']))
          : null,
    );
  }
}

class ZoneVertex {
  final double latitude;
  final double longitude;

  ZoneVertex({required this.latitude, required this.longitude});

  factory ZoneVertex.fromJson(Map<String, dynamic> json) {
    return ZoneVertex(
      latitude: double.tryParse(json['latitude']?.toString() ?? '') ?? 0.0,
      longitude: double.tryParse(json['longitude']?.toString() ?? '') ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
    };
  }
}

class ZoneDetail {
  final int? id;
  final String name;
  final String? secondaryName;
  final String? type;
  final String? category;
  final List<ZoneVertex> vertices;
  final bool? base;
  final String? overlay;
  final int? companyId;
  final String? createdAt;
  final String? updatedAt;

  ZoneDetail({
    this.id,
    required this.name,
    this.secondaryName,
    this.type,
    this.category,
    required this.vertices,
    this.base,
    this.overlay,
    this.companyId,
    this.createdAt,
    this.updatedAt,
  });

  factory ZoneDetail.fromJson(Map<String, dynamic> json) {
    final rawVertices = json['vertices'];
    final List<ZoneVertex> parsedVertices = [];

    if (rawVertices is List) {
      for (final v in rawVertices) {
        if (v is Map) {
          final vertex = ZoneVertex.fromJson(Map<String, dynamic>.from(v));
          if (vertex.latitude != 0.0 && vertex.longitude != 0.0) {
            parsedVertices.add(vertex);
          }
        }
      }
    }

    return ZoneDetail(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      name: json['name']?.toString() ?? '',
      secondaryName: json['secondary_name']?.toString(),
      type: json['type']?.toString(),
      category: json['category']?.toString(),
      vertices: parsedVertices,
      base: json['base'] as bool?,
      overlay: json['overlay']?.toString(),
      companyId: json['company_id'] is int
          ? json['company_id'] as int
          : int.tryParse(json['company_id']?.toString() ?? ''),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }
}

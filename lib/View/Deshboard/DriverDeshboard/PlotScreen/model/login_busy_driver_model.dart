class LoginBusyDriversResponse {
  final bool? status;
  final List<LoginDriverItem> loginDrivers;
  final List<dynamic> busyDrivers;

  LoginBusyDriversResponse({
    this.status,
    required this.loginDrivers,
    required this.busyDrivers,
  });

  factory LoginBusyDriversResponse.fromJson(Map<String, dynamic> json) {
    List<LoginDriverItem> loginList = [];
    if (json['login_drivers'] is List) {
      loginList = (json['login_drivers'] as List)
          .map((item) =>
              LoginDriverItem.fromJson(Map<String, dynamic>.from(item)))
          .where((d) => d.latitude != null && d.longitude != null)
          .toList();
    }
    return LoginBusyDriversResponse(
      status: json['status'] as bool?,
      loginDrivers: loginList,
      busyDrivers: json['busy_drivers'] is List ? json['busy_drivers'] : [],
    );
  }
}

class LoginDriverItem {
  final int? id;
  final String name;
  final String username;
  final String? zone;
  final double? latitude;
  final double? longitude;
  final String? bookingStatus;
  final String? sessionStatus;
  final String? driverStatus;
  final String? lastLoginAt;
  final bool? hasPda;
  final String? vehicleType;
  final String? vehicleNo;
  final String? make;
  final String? model;
  final String? color;

  LoginDriverItem({
    this.id,
    required this.name,
    required this.username,
    this.zone,
    this.latitude,
    this.longitude,
    this.bookingStatus,
    this.sessionStatus,
    this.driverStatus,
    this.lastLoginAt,
    this.hasPda,
    this.vehicleType,
    this.vehicleNo,
    this.make,
    this.model,
    this.color,
  });

  factory LoginDriverItem.fromJson(Map<String, dynamic> json) {
    double? lat;
    double? lng;
    if (json['latitude'] != null) {
      lat = double.tryParse(json['latitude'].toString());
    }
    if (json['longitude'] != null) {
      lng = double.tryParse(json['longitude'].toString());
    }

    return LoginDriverItem(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? ''),
      name: json['name']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      zone: json['zone']?.toString(),
      latitude: lat,
      longitude: lng,
      bookingStatus: json['booking_status']?.toString(),
      sessionStatus: json['session_status']?.toString(),
      driverStatus: json['driver_status']?.toString(),
      lastLoginAt: json['last_login_at']?.toString(),
      hasPda: json['has_pda'] as bool?,
      vehicleType: json['vehicle_type']?.toString(),
      vehicleNo: json['vehicle_no']?.toString(),
      make: json['make']?.toString(),
      model: json['model']?.toString(),
      color: json['color']?.toString(),
    );
  }
}

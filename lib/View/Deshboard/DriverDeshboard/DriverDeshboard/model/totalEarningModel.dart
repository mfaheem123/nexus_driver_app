// To parse this JSON data, do
//
//     final totalEarningModel = totalEarningModelFromJson(jsonString);

import 'dart:convert';

TotalEarningModel totalEarningModelFromJson(String str) => TotalEarningModel.fromJson(json.decode(str));

String totalEarningModelToJson(TotalEarningModel data) => json.encode(data.toJson());

class TotalEarningModel {
  bool? status;
  String? message;
  DriverEarning? driverEarning;

  TotalEarningModel({
    this.status,
    this.message,
    this.driverEarning,
  });

  factory TotalEarningModel.fromJson(Map<String, dynamic> json) => TotalEarningModel(
    status: json["status"],
    message: json["message"],
    driverEarning: json["driverEarning"] == null ? null : DriverEarning.fromJson(json["driverEarning"]),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "driverEarning": driverEarning?.toJson(),
  };
}

class DriverEarning {
  String? driverId;
  String? totalEarning;
  String? totalBookings;

  DriverEarning({
    this.driverId,
    this.totalEarning,
    this.totalBookings,
  });

  factory DriverEarning.fromJson(Map<String, dynamic> json) => DriverEarning(
    driverId: json["driver_id"],
    totalEarning: json["total_earning"],
    totalBookings: json["total_bookings"],
  );

  Map<String, dynamic> toJson() => {
    "driver_id": driverId,
    "total_earning": totalEarning,
    "total_bookings": totalBookings,
  };
}

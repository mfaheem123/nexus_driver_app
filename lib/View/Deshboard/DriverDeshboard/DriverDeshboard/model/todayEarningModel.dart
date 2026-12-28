// To parse this JSON data, do
//
//     final todayEarningModel = todayEarningModelFromJson(jsonString);

import 'dart:convert';

TodayEarningModel todayEarningModelFromJson(String str) => TodayEarningModel.fromJson(json.decode(str));

String todayEarningModelToJson(TodayEarningModel data) => json.encode(data.toJson());

class TodayEarningModel {
  bool? status;
  String? message;
  DriverEarning? driverEarning;

  TodayEarningModel({
    this.status,
    this.message,
    this.driverEarning,
  });

  factory TodayEarningModel.fromJson(Map<String, dynamic> json) => TodayEarningModel(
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
  String? todayEarning;
  String? totalBookings;

  DriverEarning({
    this.driverId,
    this.todayEarning,
    this.totalBookings,
  });

  factory DriverEarning.fromJson(Map<String, dynamic> json) => DriverEarning(
    driverId: json["driver_id"],
    todayEarning: json["today_earning"],
    totalBookings: json["total_bookings"],
  );

  Map<String, dynamic> toJson() => {
    "driver_id": driverId,
    "today_earning": todayEarning,
    "total_bookings": totalBookings,
  };
}

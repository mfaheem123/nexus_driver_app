// To parse this JSON data, do
//
//     final jobStatusCheckModel = jobStatusCheckModelFromJson(jsonString);

import 'dart:convert';

JobStatusCheckModel jobStatusCheckModelFromJson(String str) => JobStatusCheckModel.fromJson(json.decode(str));

String jobStatusCheckModelToJson(JobStatusCheckModel data) => json.encode(data.toJson());

class JobStatusCheckModel {
  bool? status;
  String? driverId;
  String? bookingId;
  bool? hasActiveBooking;

  JobStatusCheckModel({
    this.status,
    this.driverId,
    this.bookingId,
    this.hasActiveBooking,
  });

  factory JobStatusCheckModel.fromJson(Map<String, dynamic> json) => JobStatusCheckModel(
    status: json["status"],
    driverId: json["driver_id"],
    bookingId: json["booking_id"],
    hasActiveBooking: json["has_active_booking"],
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "driver_id": driverId,
    "booking_id": bookingId,
    "has_active_booking": hasActiveBooking,
  };
}

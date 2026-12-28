// To parse this JSON data, do
//
//     final checkModel = checkModelFromJson(jsonString);

import 'dart:convert';

CheckModel checkModelFromJson(String str) => CheckModel.fromJson(json.decode(str));

String checkModelToJson(CheckModel data) => json.encode(data.toJson());

class CheckModel {
  bool? status;
  String? bookingId;
  int? bookingStatusId;
  bool? bookingStatus;

  CheckModel({
    this.status,
    this.bookingId,
    this.bookingStatusId,
    this.bookingStatus,
  });

  factory CheckModel.fromJson(Map<String, dynamic> json) => CheckModel(
    status: json["status"],
    bookingId: json["booking_id"],
    bookingStatusId: json["booking_status_id"],
    bookingStatus: json["booking_status"],
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "booking_id": bookingId,
    "booking_status_id": bookingStatusId,
    "booking_status": bookingStatus,
  };
}

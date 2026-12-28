//
//
// import 'dart:convert';
//
// FareMeterConfigModel fareMeterConfigModelFromJson(String str) => FareMeterConfigModel.fromJson(json.decode(str));
//
// String fareMeterConfigModelToJson(FareMeterConfigModel data) => json.encode(data.toJson());
//
// class FareMeterConfigModel {
//   bool? success;
//   String? vehicleTypeId;
//   String? currentDay;
//   String? currentTime;
//   Data? data;
//
//   FareMeterConfigModel({
//     this.success,
//     this.vehicleTypeId,
//     this.currentDay,
//     this.currentTime,
//     this.data,
//   });
//
//   factory FareMeterConfigModel.fromJson(Map<String, dynamic> json) => FareMeterConfigModel(
//     success: json["success"],
//     vehicleTypeId: json["vehicle_type_id"],
//     currentDay: json["currentDay"],
//     currentTime: json["currentTime"],
//     data: json["data"] == null ? null : Data.fromJson(json["data"]),
//   );
//
//   Map<String, dynamic> toJson() => {
//     "success": success,
//     "vehicle_type_id": vehicleTypeId,
//     "currentDay": currentDay,
//     "currentTime": currentTime,
//     "data": data?.toJson(),
//   };
// }
//
// class Data {
//   List<FareConfiguration>? fareConfigurations;
//   List<FareMeter>? fareMeter;
//
//   Data({
//     this.fareConfigurations,
//     this.fareMeter,
//   });
//
//   factory Data.fromJson(Map<String, dynamic> json) => Data(
//     fareConfigurations: json["fare_configurations"] == null ? [] : List<FareConfiguration>.from(json["fare_configurations"]!.map((x) => FareConfiguration.fromJson(x))),
//     fareMeter: json["fare_meter"] == null ? [] : List<FareMeter>.from(json["fare_meter"]!.map((x) => FareMeter.fromJson(x))),
//   );
//
//   Map<String, dynamic> toJson() => {
//     "fare_configurations": fareConfigurations == null ? [] : List<dynamic>.from(fareConfigurations!.map((x) => x.toJson())),
//     "fare_meter": fareMeter == null ? [] : List<dynamic>.from(fareMeter!.map((x) => x.toJson())),
//   };
// }
//
// class FareConfiguration {
//   int? id;
//   double? vehicleTypeId;
//   int? accountId;
//   String? fromDay;
//   String? toDay;
//   String? fromTime;
//   String? toTime;
//   double? minimumFares;
//   double? minimumMiles;
//   dynamic fromDate;
//   dynamic toDate;
//   dynamic title;
//   double? perMileFares;
//   VehicleType? vehicleType;
//   Account? account;
//
//   FareConfiguration({
//     this.id,
//     this.vehicleTypeId,
//     this.accountId,
//     this.fromDay,
//     this.toDay,
//     this.fromTime,
//     this.toTime,
//     this.minimumFares,
//     this.minimumMiles,
//     this.fromDate,
//     this.toDate,
//     this.title,
//     this.perMileFares,
//     this.vehicleType,
//     this.account,
//   });
//
//   factory FareConfiguration.fromJson(Map<String, dynamic> json) => FareConfiguration(
//     id: json["id"],
//     vehicleTypeId: json["vehicle_type_id"],
//     accountId: json["account_id"],
//     fromDay: json["from_day"],
//     toDay: json["to_day"],
//     fromTime: json["from_time"],
//     toTime: json["to_time"],
//     minimumFares: json["minimum_fares"]?.toDouble(),
//     minimumMiles: json["minimum_miles"]?.toDouble(),
//     fromDate: json["from_date"],
//     toDate: json["to_date"],
//     title: json["title"],
//     perMileFares: json["per_mile_fares"]?.toDouble(),
//     vehicleType: json["vehicle_type"] == null ? null : VehicleType.fromJson(json["vehicle_type"]),
//     account: json["account"] == null ? null : Account.fromJson(json["account"]),
//   );
//
//   Map<String, dynamic> toJson() => {
//     "id": id,
//     "vehicle_type_id": vehicleTypeId,
//     "account_id": accountId,
//     "from_day": fromDay,
//     "to_day": toDay,
//     "from_time": fromTime,
//     "to_time": toTime,
//     "minimum_fares": minimumFares,
//     "minimum_miles": minimumMiles,
//     "from_date": fromDate,
//     "to_date": toDate,
//     "title": title,
//     "per_mile_fares": perMileFares,
//     "vehicle_type": vehicleType?.toJson(),
//     "account": account?.toJson(),
//   };
// }
//
// class Account {
//   String? name;
//
//   Account({
//     this.name,
//   });
//
//   factory Account.fromJson(Map<String, dynamic> json) => Account(
//     name: json["name"],
//   );
//
//   Map<String, dynamic> toJson() => {
//     "name": name,
//   };
// }
//
// class VehicleType {
//   int? minimumFares;
//   String? name;
//
//   VehicleType({
//     this.minimumFares,
//     this.name,
//   });
//
//   factory VehicleType.fromJson(Map<String, dynamic> json) => VehicleType(
//     minimumFares: json["minimum_fares"],
//     name: json["name"],
//   );
//
//   Map<String, dynamic> toJson() => {
//     "minimum_fares": minimumFares,
//     "name": name,
//   };
// }
//
// class FareMeter {
//   int? id;
//   int? vehicleTypeId;
//   bool? hasMeter;
//   bool? autostartWait;
//   int? autostartWaitingSpeedLimit;
//   int? autostartWaitingTime;
//   int? autostopWaitingSpeedLimit;
//   List<dynamic>? waitingCharges;
//   int? waitingIntervals;
//   DateTime? createdAt;
//   DateTime? updatedAt;
//   String? vehicleType;
//
//   FareMeter({
//     this.id,
//     this.vehicleTypeId,
//     this.hasMeter,
//     this.autostartWait,
//     this.autostartWaitingSpeedLimit,
//     this.autostartWaitingTime,
//     this.autostopWaitingSpeedLimit,
//     this.waitingCharges,
//     this.waitingIntervals,
//     this.createdAt,
//     this.updatedAt,
//     this.vehicleType,
//   });
//
//   factory FareMeter.fromJson(Map<String, dynamic> json) => FareMeter(
//     id: json["id"],
//     vehicleTypeId: json["vehicle_type_id"],
//     hasMeter: json["has_meter"],
//     autostartWait: json["autostart_wait"],
//     autostartWaitingSpeedLimit: json["autostart_waiting_speed_limit"],
//     autostartWaitingTime: json["autostart_waiting_time"],
//     autostopWaitingSpeedLimit: json["autostop_waiting_speed_limit"],
//     waitingCharges: json["waiting_charges"] == null ? [] : List<dynamic>.from(json["waiting_charges"]!.map((x) => x)),
//     waitingIntervals: json["waiting_intervals"],
//     createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
//     updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
//     vehicleType: json["vehicle_type"],
//   );
//
//   Map<String, dynamic> toJson() => {
//     "id": id,
//     "vehicle_type_id": vehicleTypeId,
//     "has_meter": hasMeter,
//     "autostart_wait": autostartWait,
//     "autostart_waiting_speed_limit": autostartWaitingSpeedLimit,
//     "autostart_waiting_time": autostartWaitingTime,
//     "autostop_waiting_speed_limit": autostopWaitingSpeedLimit,
//     "waiting_charges": waitingCharges == null ? [] : List<dynamic>.from(waitingCharges!.map((x) => x)),
//     "waiting_intervals": waitingIntervals,
//     "created_at": createdAt?.toIso8601String(),
//     "updated_at": updatedAt?.toIso8601String(),
//     "vehicle_type": vehicleType,
//   };
// }
//
//
// class WaitingCharge {
//   String? day;
//   String? charge;
//   String? toTime;
//   String? fromTime;
//
//   WaitingCharge({
//     this.day,
//     this.charge,
//     this.toTime,
//     this.fromTime,
//   });
//
//   factory WaitingCharge.fromJson(Map<String, dynamic> json) => WaitingCharge(
//     day: json["day"],
//     charge: json["charge"],
//     toTime: json["to_time"],
//     fromTime: json["from_time"],
//   );
//
//   Map<String, dynamic> toJson() => {
//     "day": day,
//     "charge": charge,
//     "to_time": toTime,
//     "from_time": fromTime,
//   };
// }

// To parse this JSON data, do
//
//     final fareMeterConfigModel = fareMeterConfigModelFromJson(jsonString);

import 'dart:convert';

FareMeterConfigModel fareMeterConfigModelFromJson(String str) => FareMeterConfigModel.fromJson(json.decode(str));

String fareMeterConfigModelToJson(FareMeterConfigModel data) => json.encode(data.toJson());

class FareMeterConfigModel {
  bool? success;
  String? vehicleTypeId;
  String? currentDay;
  String? currentTime;
  Data? data;

  FareMeterConfigModel({
    this.success,
    this.vehicleTypeId,
    this.currentDay,
    this.currentTime,
    this.data,
  });

  factory FareMeterConfigModel.fromJson(Map<String, dynamic> json) => FareMeterConfigModel(
    success: json["success"],
    vehicleTypeId: json["vehicle_type_id"]?.toString(),
    currentDay: json["currentDay"],
    currentTime: json["currentTime"],
    data: json["data"] == null ? null : Data.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "vehicle_type_id": vehicleTypeId,
    "currentDay": currentDay,
    "currentTime": currentTime,
    "data": data?.toJson(),
  };
}

class Data {
  List<FareConfiguration>? fareConfigurations;
  List<FareMeter>? fareMeter;

  Data({
    this.fareConfigurations,
    this.fareMeter,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    fareConfigurations: json["fare_configurations"] == null ? [] : List<FareConfiguration>.from(json["fare_configurations"]!.map((x) => FareConfiguration.fromJson(x))),
    fareMeter: json["fare_meter"] == null ? [] : List<FareMeter>.from(json["fare_meter"]!.map((x) => FareMeter.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "fare_configurations": fareConfigurations == null ? [] : List<dynamic>.from(fareConfigurations!.map((x) => x.toJson())),
    "fare_meter": fareMeter == null ? [] : List<dynamic>.from(fareMeter!.map((x) => x.toJson())),
  };
}

class FareConfiguration {
  int? id;
  double? vehicleTypeId;
  int? accountId;
  String? fromDay;
  String? toDay;
  String? fromTime;
  String? toTime;
  double? minimumFares;
  double? minimumMiles;
  dynamic fromDate;
  dynamic toDate;
  dynamic title;
  double? perMileFares;
  VehicleType? vehicleType;
  Account? account;

  FareConfiguration({
    this.id,
    this.vehicleTypeId,
    this.accountId,
    this.fromDay,
    this.toDay,
    this.fromTime,
    this.toTime,
    this.minimumFares,
    this.minimumMiles,
    this.fromDate,
    this.toDate,
    this.title,
    this.perMileFares,
    this.vehicleType,
    this.account,
  });

  factory FareConfiguration.fromJson(Map<String, dynamic> json) => FareConfiguration(
    id: (json["id"] as num?)?.toInt(),
    vehicleTypeId: (json["vehicle_type_id"] as num?)?.toDouble(),
    accountId: (json["account_id"] as num?)?.toInt(),
    fromDay: json["from_day"],
    toDay: json["to_day"],
    fromTime: json["from_time"],
    toTime: json["to_time"],
    minimumFares: (json["minimum_fares"] as num?)?.toDouble(),
    minimumMiles: (json["minimum_miles"] as num?)?.toDouble(),
    fromDate: json["from_date"],
    toDate: json["to_date"],
    title: json["title"],
    perMileFares: (json["per_mile_fares"] as num?)?.toDouble(),
    vehicleType: json["vehicle_type"] == null ? null : VehicleType.fromJson(json["vehicle_type"]),
    account: json["account"] == null ? null : Account.fromJson(json["account"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "vehicle_type_id": vehicleTypeId,
    "account_id": accountId,
    "from_day": fromDay,
    "to_day": toDay,
    "from_time": fromTime,
    "to_time": toTime,
    "minimum_fares": minimumFares,
    "minimum_miles": minimumMiles,
    "from_date": fromDate,
    "to_date": toDate,
    "title": title,
    "per_mile_fares": perMileFares,
    "vehicle_type": vehicleType?.toJson(),
    "account": account?.toJson(),
  };
}

class Account {
  String? name;

  Account({
    this.name,
  });

  factory Account.fromJson(Map<String, dynamic> json) => Account(
    name: json["name"],
  );

  Map<String, dynamic> toJson() => {
    "name": name,
  };
}

class VehicleType {
  double? minimumFares; // Double kar diya taake decimal aur integer dono handle ho jayein
  String? name;

  VehicleType({
    this.minimumFares,
    this.name,
  });

  factory VehicleType.fromJson(Map<String, dynamic> json) => VehicleType(
    minimumFares: (json["minimum_fares"] as num?)?.toDouble(), // Safe Parsing
    name: json["name"],
  );

  Map<String, dynamic> toJson() => {
    "minimum_fares": minimumFares,
    "name": name,
  };
}

class FareMeter {
  int? id;
  int? vehicleTypeId;
  bool? hasMeter;
  bool? autostartWait;
  int? autostartWaitingSpeedLimit;
  int? autostartWaitingTime;
  int? autostopWaitingSpeedLimit;
  List<dynamic>? waitingCharges;
  int? waitingIntervals;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? vehicleType;

  FareMeter({
    this.id,
    this.vehicleTypeId,
    this.hasMeter,
    this.autostartWait,
    this.autostartWaitingSpeedLimit,
    this.autostartWaitingTime,
    this.autostopWaitingSpeedLimit,
    this.waitingCharges,
    this.waitingIntervals,
    this.createdAt,
    this.updatedAt,
    this.vehicleType,
  });

  factory FareMeter.fromJson(Map<String, dynamic> json) => FareMeter(
    id: (json["id"] as num?)?.toInt(),
    vehicleTypeId: (json["vehicle_type_id"] as num?)?.toInt(),
    hasMeter: json["has_meter"],
    autostartWait: json["autostart_wait"],
    autostartWaitingSpeedLimit: (json["autostart_waiting_speed_limit"] as num?)?.toInt(),
    autostartWaitingTime: (json["autostart_waiting_time"] as num?)?.toInt(),
    autostopWaitingSpeedLimit: (json["autostop_waiting_speed_limit"] as num?)?.toInt(),
    waitingCharges: json["waiting_charges"] == null ? [] : List<dynamic>.from(json["waiting_charges"]!.map((x) => x)),
    waitingIntervals: (json["waiting_intervals"] as num?)?.toInt(),
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    vehicleType: json["vehicle_type"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "vehicle_type_id": vehicleTypeId,
    "has_meter": hasMeter,
    "autostart_wait": autostartWait,
    "autostart_waiting_speed_limit": autostartWaitingSpeedLimit,
    "autostart_waiting_time": autostartWaitingTime,
    "autostop_waiting_speed_limit": autostopWaitingSpeedLimit,
    "waiting_charges": waitingCharges == null ? [] : List<dynamic>.from(waitingCharges!.map((x) => x)),
    "waiting_intervals": waitingIntervals,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
    "vehicle_type": vehicleType,
  };
}

class WaitingCharge {
  String? day;
  String? charge;
  String? toTime;
  String? fromTime;

  WaitingCharge({
    this.day,
    this.charge,
    this.toTime,
    this.fromTime,
  });

  factory WaitingCharge.fromJson(Map<String, dynamic> json) => WaitingCharge(
    day: json["day"],
    charge: json["charge"],
    toTime: json["to_time"],
    fromTime: json["from_time"],
  );

  Map<String, dynamic> toJson() => {
    "day": day,
    "charge": charge,
    "to_time": toTime,
    "from_time": fromTime,
  };
}
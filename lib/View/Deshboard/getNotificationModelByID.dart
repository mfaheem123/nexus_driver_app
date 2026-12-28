import 'dart:convert';

GetNotificationJobModelById getNotificationJobModelByIdFromJson(String str) =>
    GetNotificationJobModelById.fromJson(json.decode(str));

String getNotificationJobModelByIdToJson(GetNotificationJobModelById data) =>
    json.encode(data.toJson());

class GetNotificationJobModelById   {
  bool? success;
  Booking? booking;

  GetNotificationJobModelById({
    this.success,
    this.booking,
  });

  factory GetNotificationJobModelById.fromJson(Map<String, dynamic> json) =>
      GetNotificationJobModelById(
        success: json["success"] ?? json["status"],
        booking:
            json["booking"] == null ? null : Booking.fromJson(json["booking"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "booking": booking?.toJson(),
      };
}

class Booking {
  String? id;
  String? referenceNumber;
  int? subsidiaryId;
  int? bookingTypeId;
  int? bookingStatusId;
  int? journeyTypeId;
  int? accountId;
  int? customerId;
  int? employeeId;
  String? pickup;
  String? dropoff;
  DateTime? pickupDate;
  String? pickupTime;
  dynamic dropoffDate;
  dynamic dropoffTime;
  String? pickupDoorNumber;
  String? dropoffDoorNumber;
  int? pickupPlot;
  int? dropoffPlot;
  dynamic pickupLocationTypeId;
  dynamic dropoffLocationTypeId;
  String? pickupLatitude;
  String? pickupLongitude;
  String? dropoffLatitude;
  String? dropoffLongitude;
  List<Viapoint>? viapoints;
  List<RestrictedDriver>? restrictedDrivers;
  String? flightNumber;
  String? arrivingFrom;
  int? vehicleTypeId;
  dynamic vehicleId;
  int? driverId;
  int? passengers;
  int? luggages;
  int? handLuggages;
  List<ChildSeat>? childSeat;
  String? name;
  String? email;
  String? mobile;
  String? telephone;
  dynamic leadTime;
  List<BookingNote>? notes;
  dynamic specialInstructions;
  int? paymentTypeId;
  String? companyPrice;
  String? fares;
  String? totalCharges;
  String? parkingCharges;
  String? waitingCharges;
  String? extraDropCharges;
  String? creditCardCharges;
  String? congestionCharges;
  String? miles;
  String? meetAndGreet;
  String? department;
  dynamic escortId;
  dynamic orderNumber;
  dynamic bookedBy;
  bool? addReturnFare;
  bool? fareMeterStatus;
  bool? fareMeter;
  bool? quotation;
  bool? quoted;
  bool? dispatch;
  dynamic dispatchAs;
  bool? sms;
  bool? emailflag;
  bool? trash;
  bool? hidden;
  int? multiBookingId;
  dynamic associatedBooking;
  String? invoiceStatus;
  String? commissionStatus;
  bool? commission;
  List<dynamic>? skippedBookings;
  bool? permanent;
  dynamic toggleDriverText;
  dynamic togglePassengerText;
  dynamic cancelledReason;
  String? bookingSource;
  bool? onRoute;
  bool? arrived;
  bool? passengerOnBoard;
  bool? completed;
  bool? controllerCompleted;
  dynamic driverWaitingTime;
  dynamic dispatchedAt;
  String? bookedAt;
  dynamic stripeCustomerId;
  dynamic stripePaymentId;
  dynamic invoiceNumber;
  dynamic initialSubsidiaryId;
  String? createdAt;
  String? updatedAt;
  String? eta;
  bool? fob;
  bool? future;
  List<DriverAttribute>? driverAttributes;
  BookingStatus? bookingStatus;
  BookingType? bookingType;
  JourneyType? journeyType;
  Subsidiary? subsidiary;
  VehicleType? vehicleType;
  Type? paymentType;
  Account? account;
  Escort? escort;
  Driver? driver;
  Customer? customer;
  Employee? employee;
  Airport? airport;

  Booking({
    this.id,
    this.referenceNumber,
    this.subsidiaryId,
    this.bookingTypeId,
    this.bookingStatusId,
    this.journeyTypeId,
    this.accountId,
    this.customerId,
    this.employeeId,
    this.pickup,
    this.dropoff,
    this.pickupDate,
    this.pickupTime,
    this.dropoffDate,
    this.dropoffTime,
    this.pickupDoorNumber,
    this.dropoffDoorNumber,
    this.pickupPlot,
    this.dropoffPlot,
    this.pickupLocationTypeId,
    this.dropoffLocationTypeId,
    this.pickupLatitude,
    this.pickupLongitude,
    this.dropoffLatitude,
    this.dropoffLongitude,
    this.viapoints,
    this.restrictedDrivers,
    this.flightNumber,
    this.arrivingFrom,
    this.vehicleTypeId,
    this.vehicleId,
    this.driverId,
    this.passengers,
    this.luggages,
    this.handLuggages,
    this.childSeat,
    this.name,
    this.email,
    this.mobile,
    this.telephone,
    this.leadTime,
    this.notes,
    this.specialInstructions,
    this.paymentTypeId,
    this.companyPrice,
    this.fares,
    this.totalCharges,
    this.parkingCharges,
    this.waitingCharges,
    this.extraDropCharges,
    this.creditCardCharges,
    this.congestionCharges,
    this.miles,
    this.meetAndGreet,
    this.department,
    this.escortId,
    this.orderNumber,
    this.bookedBy,
    this.addReturnFare,
    this.fareMeterStatus,
    this.fareMeter,
    this.quotation,
    this.quoted,
    this.dispatch,
    this.dispatchAs,
    this.sms,
    this.emailflag,
    this.trash,
    this.hidden,
    this.multiBookingId,
    this.associatedBooking,
    this.invoiceStatus,
    this.commissionStatus,
    this.commission,
    this.skippedBookings,
    this.permanent,
    this.toggleDriverText,
    this.togglePassengerText,
    this.cancelledReason,
    this.bookingSource,
    this.onRoute,
    this.arrived,
    this.passengerOnBoard,
    this.completed,
    this.controllerCompleted,
    this.driverWaitingTime,
    this.dispatchedAt,
    this.bookedAt,
    this.stripeCustomerId,
    this.stripePaymentId,
    this.invoiceNumber,
    this.initialSubsidiaryId,
    this.createdAt,
    this.updatedAt,
    this.eta,
    this.fob,
    this.future,
    this.driverAttributes,
    this.bookingStatus,
    this.bookingType,
    this.journeyType,
    this.subsidiary,
    this.vehicleType,
    this.paymentType,
    this.account,
    this.escort,
    this.driver,
    this.customer,
    this.employee,
    this.airport,
  });

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
        id: json["id"]?.toString(),
        referenceNumber: json["reference_number"]?.toString(),
        subsidiaryId: json["subsidiary_id"] is int
            ? json["subsidiary_id"]
            : int.tryParse(json["subsidiary_id"]?.toString() ?? ''),
        bookingTypeId: json["booking_type_id"] is int
            ? json["booking_type_id"]
            : int.tryParse(json["booking_type_id"]?.toString() ?? ''),
        bookingStatusId: json["booking_status_id"] is int
            ? json["booking_status_id"]
            : int.tryParse(json["booking_status_id"]?.toString() ?? ''),
        journeyTypeId: json["journey_type_id"] is int
            ? json["journey_type_id"]
            : int.tryParse(json["journey_type_id"]?.toString() ?? ''),
        accountId: json["account_id"] is int
            ? json["account_id"]
            : int.tryParse(json["account_id"]?.toString() ?? ''),
        customerId: json["customer_id"] is int
            ? json["customer_id"]
            : int.tryParse(json["customer_id"]?.toString() ?? ''),
        employeeId: json["employee_id"] is int
            ? json["employee_id"]
            : int.tryParse(json["employee_id"]?.toString() ?? ''),
        pickup: json["pickup"]?.toString(),
        dropoff: json["dropoff"]?.toString(),
        pickupDate: json["pickup_date"] == null
            ? null
            : _parseDate(json["pickup_date"]?.toString()),
        pickupTime: json["pickup_time"]?.toString(),
        dropoffDate: json["dropoff_date"],
        dropoffTime: json["dropoff_time"],
        pickupDoorNumber: json["pickup_door_number"]?.toString() ?? "No Notes",
        dropoffDoorNumber:
            json["dropoff_door_number"]?.toString() ?? "No Notes",
        pickupPlot: json["pickup_plot"] is int
            ? json["pickup_plot"]
            : int.tryParse(json["pickup_plot"]?.toString() ?? ''),
        dropoffPlot: json["dropoff_plot"] is int
            ? json["dropoff_plot"]
            : int.tryParse(json["dropoff_plot"]?.toString() ?? ''),
        pickupLocationTypeId: json["pickup_location_type_id"],
        dropoffLocationTypeId: json["dropoff_location_type_id"],
        pickupLatitude: json["pickup_latitude"]?.toString(),
        pickupLongitude: json["pickup_longitude"]?.toString(),
        dropoffLatitude: json["dropoff_latitude"]?.toString(),
        dropoffLongitude: json["dropoff_longitude"]?.toString(),
        viapoints: json["viapoints"] == null
            ? []
            : List<Viapoint>.from(
                json["viapoints"]!.map((x) => Viapoint.fromJson(x))),
        restrictedDrivers: json["restricted_drivers"] == null
            ? []
            : List<RestrictedDriver>.from(json["restricted_drivers"]!
                .map((x) => RestrictedDriver.fromJson(x))),
        flightNumber: json["flight_number"]?.toString(),
        arrivingFrom: json["arriving_from"]?.toString(),
        vehicleTypeId: json["vehicle_type_id"] is int
            ? json["vehicle_type_id"]
            : int.tryParse(json["vehicle_type_id"]?.toString() ?? ''),
        vehicleId: json["vehicle_id"],
        driverId: json["driver_id"] is int
            ? json["driver_id"]
            : int.tryParse(json["driver_id"]?.toString() ?? ''),
        passengers: json["passengers"] is int
            ? json["passengers"]
            : int.tryParse(json["passengers"]?.toString() ?? ''),
        luggages: json["luggages"] is int
            ? json["luggages"]
            : int.tryParse(json["luggages"]?.toString() ?? ''),
        handLuggages: json["hand_luggages"] is int
            ? json["hand_luggages"]
            : int.tryParse(json["hand_luggages"]?.toString() ?? ''),
        childSeat: json["child_seat"] == null
            ? []
            : List<ChildSeat>.from(
                json["child_seat"]!.map((x) => ChildSeat.fromJson(x))),
        name: json["name"]?.toString(),
        email: json["email"]?.toString(),
        mobile: json["mobile"]?.toString(),
        telephone: json["telephone"]?.toString(),
        leadTime: json["lead_time"],
        notes: json["notes"] == null
            ? []
            : List<BookingNote>.from(json["notes"]!.map((x) {
                if (x is Map) {
                  return BookingNote.fromJson(Map<String, dynamic>.from(x));
                }
                return BookingNote(note: x?.toString());
              })),
        specialInstructions: json["special_instructions"],
        paymentTypeId: json["payment_type_id"] is int
            ? json["payment_type_id"]
            : int.tryParse(json["payment_type_id"]?.toString() ?? ''),
        companyPrice: json["company_price"]?.toString(),
        fares: json["fares"]?.toString(),
        totalCharges: json["total_charges"]?.toString(),
        parkingCharges: json["parking_charges"]?.toString(),
        waitingCharges: json["waiting_charges"]?.toString(),
        extraDropCharges: json["extra_drop_charges"]?.toString(),
        creditCardCharges: json["credit_card_charges"]?.toString(),
        congestionCharges: json["congestion_charges"]?.toString(),
        miles: json["miles"]?.toString(),
        meetAndGreet: json["meet_and_greet"]?.toString(),
        department: json["department"]?.toString(),
        escortId: json["escort_id"],
        orderNumber: json["order_number"]?.toString(),
        bookedBy: json["booked_by"]?.toString(),
        addReturnFare: json["add_return_fare"] as bool?,
        fareMeterStatus: json["fare_meter_status"] as bool?,
        fareMeter: json["fare_meter"] as bool?,
        quotation: json["quotation"] as bool?,
        quoted: json["quoted"] as bool?,
        dispatch: json["dispatch"] as bool?,
        dispatchAs: json["dispatch_as"],
        sms: json["sms"] as bool?,
        emailflag: json["emailflag"] as bool?,
        trash: json["trash"] as bool?,
        hidden: json["hidden"] as bool?,
        multiBookingId: json["multi_booking_id"] is int
            ? json["multi_booking_id"]
            : int.tryParse(json["multi_booking_id"]?.toString() ?? ''),
        associatedBooking: json["associated_booking"],
        invoiceStatus: json["invoice_status"]?.toString(),
        commissionStatus: json["commission_status"]?.toString(),
        commission: json["commission"] as bool?,
        skippedBookings: json["skipped_bookings"] == null
            ? []
            : List<dynamic>.from(json["skipped_bookings"]!.map((x) => x)),
        permanent: json["permanent"] as bool?,
        toggleDriverText: json["toggle_driver_text"],
        togglePassengerText: json["toggle_passenger_text"],
        cancelledReason: json["cancelled_reason"],
        bookingSource: json["booking_source"]?.toString(),
        onRoute: json["on_route"] as bool?,
        arrived: json["arrived"] as bool?,
        passengerOnBoard: json["passenger_on_board"] as bool?,
        completed: json["completed"] as bool?,
        controllerCompleted: json["controller_completed"] as bool?,
        driverWaitingTime: json["driver_waiting_time"],
        dispatchedAt: json["dispatched_at"],
        bookedAt: json["booked_at"]?.toString(),
        stripeCustomerId: json["stripe_customer_id"],
        stripePaymentId: json["stripe_payment_id"],
        invoiceNumber: json["invoice_number"],
        initialSubsidiaryId: json["initial_subsidiary_id"],
        createdAt: json["created_at"]?.toString(),
        updatedAt: json["updated_at"]?.toString(),
        eta: json["eta"]?.toString(),
        fob: json["fob"] as bool?,
        future: json["future"] as bool?,
        driverAttributes: json["driver_attributes"] == null
            ? []
            : List<DriverAttribute>.from(json["driver_attributes"]!
                .map((x) => DriverAttribute.fromJson(x))),
        bookingStatus: json["booking_status"] == null
            ? null
            : BookingStatus.fromJson(json["booking_status"]),
        bookingType: json["booking_type"] == null
            ? null
            : BookingType.fromJson(json["booking_type"]),
        journeyType: json["journey_type"] == null
            ? null
            : JourneyType.fromJson(json["journey_type"]),
        subsidiary: json["subsidiary"] == null
            ? null
            : Subsidiary.fromJson(json["subsidiary"]),
        vehicleType: json["vehicle_type"] == null
            ? null
            : VehicleType.fromJson(json["vehicle_type"]),
        paymentType: json["payment_type"] == null
            ? null
            : Type.fromJson(json["payment_type"]),
        account:
            json["account"] == null ? null : Account.fromJson(json["account"]),
        escort: json["escort"] == null ? null : Escort.fromJson(json["escort"]),
        driver: json["driver"] == null ? null : Driver.fromJson(json["driver"]),
        customer: json["customer"] == null
            ? null
            : Customer.fromJson(json["customer"]),
        employee: json["employee"] == null
            ? null
            : Employee.fromJson(json["employee"]),
        airport:
            json["airport"] == null ? null : Airport.fromJson(json["airport"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "reference_number": referenceNumber,
        "subsidiary_id": subsidiaryId,
        "booking_type_id": bookingTypeId,
        "booking_status_id": bookingStatusId,
        "journey_type_id": journeyTypeId,
        "account_id": accountId,
        "customer_id": customerId,
        "employee_id": employeeId,
        "pickup": pickup,
        "dropoff": dropoff,
        "pickup_date": pickupDate == null
            ? null
            : "${pickupDate!.year.toString().padLeft(4, '0')}-${pickupDate!.month.toString().padLeft(2, '0')}-${pickupDate!.day.toString().padLeft(2, '0')}",
        "pickup_time": pickupTime,
        "dropoff_date": dropoffDate,
        "dropoff_time": dropoffTime,
        "pickup_door_number": pickupDoorNumber,
        "dropoff_door_number": dropoffDoorNumber,
        "pickup_plot": pickupPlot,
        "dropoff_plot": dropoffPlot,
        "pickup_location_type_id": pickupLocationTypeId,
        "dropoff_location_type_id": dropoffLocationTypeId,
        "pickup_latitude": pickupLatitude,
        "pickup_longitude": pickupLongitude,
        "dropoff_latitude": dropoffLatitude,
        "dropoff_longitude": dropoffLongitude,
        "viapoints": viapoints == null
            ? []
            : List<dynamic>.from(viapoints!.map((x) => x.toJson())),
        "restricted_drivers": restrictedDrivers == null
            ? []
            : List<dynamic>.from(restrictedDrivers!.map((x) => x.toJson())),
        "flight_number": flightNumber,
        "arriving_from": arrivingFrom,
        "vehicle_type_id": vehicleTypeId,
        "vehicle_id": vehicleId,
        "driver_id": driverId,
        "passengers": passengers,
        "luggages": luggages,
        "hand_luggages": handLuggages,
        "child_seat": childSeat == null
            ? []
            : List<dynamic>.from(childSeat!.map((x) => x.toJson())),
        "name": name,
        "email": email,
        "mobile": mobile,
        "telephone": telephone,
        "lead_time": leadTime,
        "notes": notes == null
            ? []
            : List<dynamic>.from(notes!.map((x) => x.toJson())),
        "special_instructions": specialInstructions,
        "payment_type_id": paymentTypeId,
        "company_price": companyPrice,
        "fares": fares,
        "total_charges": totalCharges,
        "parking_charges": parkingCharges,
        "waiting_charges": waitingCharges,
        "extra_drop_charges": extraDropCharges,
        "credit_card_charges": creditCardCharges,
        "congestion_charges": congestionCharges,
        "miles": miles,
        "meet_and_greet": meetAndGreet,
        "department": department,
        "escort_id": escortId,
        "order_number": orderNumber,
        "booked_by": bookedBy,
        "add_return_fare": addReturnFare,
        "fare_meter_status": fareMeterStatus,
        "fare_meter": fareMeter,
        "quotation": quotation,
        "quoted": quoted,
        "dispatch": dispatch,
        "dispatch_as": dispatchAs,
        "sms": sms,
        "emailflag": emailflag,
        "trash": trash,
        "hidden": hidden,
        "multi_booking_id": multiBookingId,
        "associated_booking": associatedBooking,
        "invoice_status": invoiceStatus,
        "commission_status": commissionStatus,
        "commission": commission,
        "skipped_bookings": skippedBookings == null
            ? []
            : List<dynamic>.from(skippedBookings!.map((x) => x)),
        "permanent": permanent,
        "toggle_driver_text": toggleDriverText,
        "toggle_passenger_text": togglePassengerText,
        "cancelled_reason": cancelledReason,
        "booking_source": bookingSource,
        "on_route": onRoute,
        "arrived": arrived,
        "passenger_on_board": passengerOnBoard,
        "completed": completed,
        "controller_completed": controllerCompleted,
        "driver_waiting_time": driverWaitingTime,
        "dispatched_at": dispatchedAt,
        "booked_at": bookedAt,
        "stripe_customer_id": stripeCustomerId,
        "stripe_payment_id": stripePaymentId,
        "invoice_number": invoiceNumber,
        "initial_subsidiary_id": initialSubsidiaryId,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "eta": eta,
        "fob": fob,
        "future": future,
        "driver_attributes": driverAttributes == null
            ? []
            : List<dynamic>.from(driverAttributes!.map((x) => x.toJson())),
        "booking_status": bookingStatus?.toJson(),
        "booking_type": bookingType?.toJson(),
        "journey_type": journeyType?.toJson(),
        "subsidiary": subsidiary?.toJson(),
        "vehicle_type": vehicleType?.toJson(),
        "payment_type": paymentType?.toJson(),
        "account": account?.toJson(),
        "escort": escort?.toJson(),
        "driver": driver?.toJson(),
        "customer": customer?.toJson(),
        "employee": employee?.toJson(),
        "airport": airport?.toJson(),
      };
}

class BookingNote {
  String? note;
  String? createdAt;
  String? createdBy;

  BookingNote({
    this.note,
    this.createdAt,
    this.createdBy,
  });

  factory BookingNote.fromJson(Map<String, dynamic> json) => BookingNote(
        note: json["note"]?.toString(),
        createdAt: json["created_at"]?.toString(),
        createdBy: json["created_by"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "note": note,
        "created_at": createdAt,
        "created_by": createdBy,
      };
}

class DriverAttribute {
  int? id;
  String? attributeName;
  String? shortName;

  DriverAttribute({
    this.id,
    this.attributeName,
    this.shortName,
  });

  factory DriverAttribute.fromJson(Map<String, dynamic> json) => DriverAttribute(
        id: json["id"] is int
            ? json["id"]
            : int.tryParse(json["id"]?.toString() ?? ''),
        attributeName: json["attribute_name"]?.toString(),
        shortName: json["short_name"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "attribute_name": attributeName,
        "short_name": shortName,
      };
}

class Escort {
  int? id;
  String? name;
  String? email;
  String? mobile;
  String? address;
  bool? active;

  Escort({
    this.id,
    this.name,
    this.email,
    this.mobile,
    this.address,
    this.active,
  });

  factory Escort.fromJson(Map<String, dynamic> json) => Escort(
        id: json["id"] is int
            ? json["id"]
            : int.tryParse(json["id"]?.toString() ?? ''),
        name: json["name"]?.toString(),
        email: json["email"]?.toString(),
        mobile: json["mobile"]?.toString(),
        address: json["address"]?.toString(),
        active: json["active"] as bool?,
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "email": email,
        "mobile": mobile,
        "address": address,
        "active": active,
      };
}

class Account {
  int? id;
  String? name;
  String? backgroundColor;
  String? foregroundColor;
  bool? hasVat;
  bool? bankInformation;
  bool? fareController;
  String? accountFeesType;
  int? accountFees;
  bool? accountFeesVat;

  Account({
    this.id,
    this.name,
    this.backgroundColor,
    this.foregroundColor,
    this.hasVat,
    this.bankInformation,
    this.fareController,
    this.accountFeesType,
    this.accountFees,
    this.accountFeesVat,
  });

  factory Account.fromJson(Map<String, dynamic> json) => Account(
        id: json["id"] is int
            ? json["id"]
            : int.tryParse(json["id"]?.toString() ?? ''),
        name: json["name"]?.toString(),
        backgroundColor: json["background_color"]?.toString(),
        foregroundColor: json["foreground_color"]?.toString(),
        hasVat: json["has_vat"] as bool?,
        bankInformation: json["bank_information"] as bool?,
        fareController: json["fare_controller"] as bool?,
        accountFeesType: json["account_fees_type"]?.toString(),
        accountFees: json["account_fees"] is int
            ? json["account_fees"]
            : int.tryParse(json["account_fees"]?.toString() ?? ''),
        accountFeesVat: json["account_fees_vat"] as bool?,
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "background_color": backgroundColor,
        "foreground_color": foregroundColor,
        "has_vat": hasVat,
        "bank_information": bankInformation,
        "fare_controller": fareController,
        "account_fees_type": accountFeesType,
        "account_fees": accountFees,
        "account_fees_vat": accountFeesVat,
      };
}

class Airport {
  Pickup? pickup;
  Dropoff? dropoff;

  Airport({
    this.pickup,
    this.dropoff,
  });

  factory Airport.fromJson(Map<String, dynamic> json) => Airport(
        pickup: json["pickup"] == null ? null : Pickup.fromJson(json["pickup"]),
        dropoff:
            json["dropoff"] == null ? null : Dropoff.fromJson(json["dropoff"]),
      );

  Map<String, dynamic> toJson() => {
        "pickup": pickup?.toJson(),
        "dropoff": dropoff?.toJson(),
      };
}

class Dropoff {
  dynamic id;
  dynamic name;
  LocationType? locationType;

  Dropoff({
    this.id,
    this.name,
    this.locationType,
  });

  factory Dropoff.fromJson(Map<String, dynamic> json) => Dropoff(
        id: json["id"],
        name: json["name"],
        locationType: json["location_type"] == null
            ? null
            : LocationType.fromJson(json["location_type"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "location_type": locationType?.toJson(),
      };
}

class LocationType {
  dynamic id;
  dynamic name;
  dynamic backgroundColor;
  dynamic foregroundColor;

  LocationType({
    this.id,
    this.name,
    this.backgroundColor,
    this.foregroundColor,
  });

  factory LocationType.fromJson(Map<String, dynamic> json) => LocationType(
        id: json["id"],
        name: json["name"],
        backgroundColor: json["background_color"],
        foregroundColor: json["foreground_color"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "background_color": backgroundColor,
        "foreground_color": foregroundColor,
      };
}

class Pickup {
  int? id;
  String? name;
  Type? locationType;

  Pickup({
    this.id,
    this.name,
    this.locationType,
  });

  factory Pickup.fromJson(Map<String, dynamic> json) => Pickup(
        id: json["id"] is int
            ? json["id"]
            : int.tryParse(json["id"]?.toString() ?? ''),
        name: json["name"]?.toString(),
        locationType: json["location_type"] == null
            ? null
            : Type.fromJson(json["location_type"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "location_type": locationType?.toJson(),
      };
}

class Type {
  int? id;
  String? name;
  String? backgroundColor;
  String? foregroundColor;

  Type({
    this.id,
    this.name,
    this.backgroundColor,
    this.foregroundColor,
  });

  factory Type.fromJson(Map<String, dynamic> json) => Type(
        id: json["id"] is int
            ? json["id"]
            : int.tryParse(json["id"]?.toString() ?? ''),
        name: json["name"]?.toString(),
        backgroundColor: json["background_color"]?.toString(),
        foregroundColor: json["foreground_color"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "background_color": backgroundColor,
        "foreground_color": foregroundColor,
      };
}

class BookingStatus {
  String? bookingStatus;

  BookingStatus({
    this.bookingStatus,
  });

  factory BookingStatus.fromJson(Map<String, dynamic> json) => BookingStatus(
        bookingStatus: json["booking_status"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "booking_status": bookingStatus,
      };
}

class BookingType {
  String? bookingType;

  BookingType({
    this.bookingType,
  });

  factory BookingType.fromJson(Map<String, dynamic> json) => BookingType(
        bookingType: json["booking_type"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "booking_type": bookingType,
      };
}

class ChildSeat {
  String? child;
  String? age;

  ChildSeat({
    this.child,
    this.age,
  });

  factory ChildSeat.fromJson(Map<String, dynamic> json) => ChildSeat(
        child: json["child"]?.toString(),
        age: json["age"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "child": child,
        "age": age,
      };

  void operator [](String other) {}
}

class Customer {
  String? doorNumber;
  String? address1;
  String? address2;
  bool? blacklist;

  Customer({
    this.doorNumber,
    this.address1,
    this.address2,
    this.blacklist,
  });

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
        doorNumber: json["door_number"]?.toString(),
        address1: json["address1"]?.toString(),
        address2: json["address2"]?.toString(),
        blacklist: json["blacklist"] as bool?,
      );

  Map<String, dynamic> toJson() => {
        "door_number": doorNumber,
        "address1": address1,
        "address2": address2,
        "blacklist": blacklist,
      };
}

class Driver {
  int? id;
  String? username;
  String? name;
  dynamic mobileDeviceId;
  dynamic phcVehicleNumber;
  dynamic phcDriverNumber;
  int? vehicleId;
  int? driverCommission;
  String? sessionStatus;
  Vehicle? vehicle;

  Driver({
    this.id,
    this.username,
    this.name,
    this.mobileDeviceId,
    this.phcVehicleNumber,
    this.phcDriverNumber,
    this.vehicleId,
    this.driverCommission,
    this.sessionStatus,
    this.vehicle,
  });

  factory Driver.fromJson(Map<String, dynamic> json) => Driver(
        id: json["id"] is int
            ? json["id"]
            : int.tryParse(json["id"]?.toString() ?? ''),
        username: json["username"]?.toString(),
        name: json["name"]?.toString(),
        mobileDeviceId: json["mobile_device_id"],
        phcVehicleNumber: json["phc_vehicle_number"],
        phcDriverNumber: json["phc_driver_number"],
        vehicleId: json["vehicle_id"] is int
            ? json["vehicle_id"]
            : int.tryParse(json["vehicle_id"]?.toString() ?? ''),
        driverCommission: json["driver_commission"] is int
            ? json["driver_commission"]
            : int.tryParse(json["driver_commission"]?.toString() ?? ''),
        sessionStatus: json["session_status"]?.toString(),
        vehicle:
            json["vehicle"] == null ? null : Vehicle.fromJson(json["vehicle"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "username": username,
        "name": name,
        "mobile_device_id": mobileDeviceId,
        "phc_vehicle_number": phcVehicleNumber,
        "phc_driver_number": phcDriverNumber,
        "vehicle_id": vehicleId,
        "driver_commission": driverCommission,
        "session_status": sessionStatus,
        "vehicle": vehicle?.toJson(),
      };
}

class Vehicle {
  String? make;
  String? model;
  String? color;
  String? vehicleNumber;

  Vehicle({
    this.make,
    this.model,
    this.color,
    this.vehicleNumber,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) => Vehicle(
        make: json["make"]?.toString(),
        model: json["model"]?.toString(),
        color: json["color"]?.toString(),
        vehicleNumber: json["vehicle_number"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "make": make,
        "model": model,
        "color": color,
        "vehicle_number": vehicleNumber,
      };
}

class Employee {
  String? username;
  int? roleId;

  Employee({
    this.username,
    this.roleId,
  });

  factory Employee.fromJson(Map<String, dynamic> json) => Employee(
        username: json["username"]?.toString(),
        roleId: json["role_id"] is int
            ? json["role_id"]
            : int.tryParse(json["role_id"]?.toString() ?? ''),
      );

  Map<String, dynamic> toJson() => {
        "username": username,
        "role_id": roleId,
      };
}

class JourneyType {
  String? journeyType;

  JourneyType({
    this.journeyType,
  });

  factory JourneyType.fromJson(Map<String, dynamic> json) => JourneyType(
        journeyType: json["journey_type"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "journey_type": journeyType,
      };
}

class RestrictedDriver {
  int? id;
  String? username;
  String? name;

  RestrictedDriver({
    this.id,
    this.username,
    this.name,
  });

  factory RestrictedDriver.fromJson(Map<String, dynamic> json) =>
      RestrictedDriver(
        id: json["id"] is int
            ? json["id"]
            : int.tryParse(json["id"]?.toString() ?? ''),
        username: json["username"]?.toString(),
        name: json["name"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "username": username,
        "name": name,
      };
}

class Subsidiary {
  int? id;
  String? name;
  String? telephoneNumber;
  String? email;

  Subsidiary({
    this.id,
    this.name,
    this.telephoneNumber,
    this.email,
  });

  factory Subsidiary.fromJson(Map<String, dynamic> json) => Subsidiary(
        id: json["id"] is int
            ? json["id"]
            : int.tryParse(json["id"]?.toString() ?? ''),
        name: json["name"]?.toString(),
        telephoneNumber: json["telephone_number"]?.toString(),
        email: json["email"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "telephone_number": telephoneNumber,
        "email": email,
      };
}

class VehicleType {
  String? name;
  String? backgroundColor;
  String? foregroundColor;

  VehicleType({
    this.name,
    this.backgroundColor,
    this.foregroundColor,
  });

  factory VehicleType.fromJson(Map<String, dynamic> json) => VehicleType(
        name: json["name"]?.toString(),
        backgroundColor: json["background_color"]?.toString(),
        foregroundColor: json["foreground_color"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "background_color": backgroundColor,
        "foreground_color": foregroundColor,
      };
}

class Viapoint {
  String? viapoint;
  String? name;
  String? mobile;
  dynamic arrived;
  dynamic passengerOnBoard;
  bool? active;
  double? latitude;
  double? longitude;

  Viapoint({
    this.viapoint,
    this.name,
    this.mobile,
    this.arrived,
    this.passengerOnBoard,
    this.active,
    this.latitude,
    this.longitude,
  });

  factory Viapoint.fromJson(Map<String, dynamic> json) => Viapoint(
        viapoint: json["viapoint"]?.toString(),
        name: json["name"]?.toString(),
        mobile: json["mobile"]?.toString(),
        arrived: json["arrived"],
        passengerOnBoard: json["passenger_on_board"],
        active: json["active"] as bool?,
        latitude: double.tryParse(json["latitude"]?.toString() ?? ''),
        longitude: double.tryParse(json["longitude"]?.toString() ?? ''),
      );

  Map<String, dynamic> toJson() => {
        "viapoint": viapoint,
        "name": name,
        "mobile": mobile,
        "arrived": arrived,
        "passenger_on_board": passengerOnBoard,
        "active": active,
        "latitude": latitude,
        "longitude": longitude,
      };
}

DateTime? _parseDate(String? date) {
  if (date == null || date.isEmpty) return null;

  try {
    var parts = date.split('-');

    if (parts.length == 3) {
      String fixedDate =
          "${parts[0]}-${parts[1].padLeft(2, '0')}-${parts[2].padLeft(2, '0')}";
      return DateTime.parse(fixedDate);
    }

    return DateTime.parse(date);
  } catch (e) {
    return null;
  }
}

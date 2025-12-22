import 'dart:convert';

QrInfoResponse qrInfoResponseFromJson(String str) =>
    QrInfoResponse.fromJson(json.decode(str));

String qrInfoResponseToJson(QrInfoResponse data) => json.encode(data.toJson());

class QrInfoResponse {
  String? message;
  Table? table;
  PaymentSettings? paymentSettings;

  QrInfoResponse({
    this.message,
    this.table,
    this.paymentSettings,
  });

  factory QrInfoResponse.fromJson(Map<String, dynamic> json) => QrInfoResponse(
        message: json["message"],
        table: json["table"] == null ? null : Table.fromJson(json["table"]),
        paymentSettings: json["paymentSettings"] == null
            ? null
            : PaymentSettings.fromJson(json["paymentSettings"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "table": table?.toJson(),
        "paymentSettings": paymentSettings?.toJson(),
      };
}

class PaymentSettings {
  String? id;
  String? restaurantId;
  int? v;
  int? cgstPercentage;
  DateTime? createdAt;
  String? gstNumber;
  int? sgstPercentage;
  DateTime? updatedAt;
  String? upiId;
  String? upiQrCodeUrl;

  PaymentSettings({
    this.id,
    this.restaurantId,
    this.v,
    this.cgstPercentage,
    this.createdAt,
    this.gstNumber,
    this.sgstPercentage,
    this.updatedAt,
    this.upiId,
    this.upiQrCodeUrl,
  });

  factory PaymentSettings.fromJson(Map<String, dynamic> json) =>
      PaymentSettings(
        id: json["_id"],
        restaurantId: json["restaurantId"],
        v: json["__v"],
        cgstPercentage: json["cgstPercentage"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        gstNumber: json["gstNumber"],
        sgstPercentage: json["sgstPercentage"],
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        upiId: json["upiId"],
        upiQrCodeUrl: json["upiQrCodeUrl"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "restaurantId": restaurantId,
        "__v": v,
        "cgstPercentage": cgstPercentage,
        "createdAt": createdAt?.toIso8601String(),
        "gstNumber": gstNumber,
        "sgstPercentage": sgstPercentage,
        "updatedAt": updatedAt?.toIso8601String(),
        "upiId": upiId,
        "upiQrCodeUrl": upiQrCodeUrl,
      };
}

class Table {
  String? id;
  String? tableNumber;
  String? qrCode;
  String? location;
  String? status;
  int? capacity;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  List<String>? amenities;
  int? pricePerHour;
  Restaurant? restaurant;
  String? qrCodeUrl;

  Table({
    this.id,
    this.tableNumber,
    this.qrCode,
    this.location,
    this.status,
    this.capacity,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.amenities,
    this.pricePerHour,
    this.restaurant,
    this.qrCodeUrl,
  });

  factory Table.fromJson(Map<String, dynamic> json) => Table(
        id: json["_id"],
        tableNumber: json["tableNumber"],
        qrCode: json["qrCode"],
        location: json["location"],
        status: json["status"],
        capacity: json["capacity"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
        amenities: json["amenities"] == null
            ? []
            : List<String>.from(json["amenities"]!.map((x) => x)),
        pricePerHour: json["pricePerHour"],
        restaurant: json["restaurant"] == null
            ? null
            : Restaurant.fromJson(json["restaurant"]),
        qrCodeUrl: json["qrCodeUrl"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "tableNumber": tableNumber,
        "qrCode": qrCode,
        "location": location,
        "status": status,
        "capacity": capacity,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
        "amenities": amenities == null
            ? []
            : List<dynamic>.from(amenities!.map((x) => x)),
        "pricePerHour": pricePerHour,
        "restaurant": restaurant?.toJson(),
        "qrCodeUrl": qrCodeUrl,
      };
}

class Restaurant {
  OperatingHours? operatingHours;
  String? id;
  String? name;
  String? address;
  String? phone;
  String? ownerId;
  double? latitude;
  double? longitude;
  bool? status;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  String? logoUrl;

  Restaurant({
    this.operatingHours,
    this.id,
    this.name,
    this.address,
    this.phone,
    this.ownerId,
    this.latitude,
    this.longitude,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.logoUrl,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) => Restaurant(
        operatingHours: json["operatingHours"] == null
            ? null
            : OperatingHours.fromJson(json["operatingHours"]),
        id: json["_id"],
        name: json["name"],
        address: json["address"],
        phone: json["phone"],
        ownerId: json["ownerId"],
        latitude: json["latitude"]?.toDouble(),
        longitude: json["longitude"]?.toDouble(),
        status: json["status"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
        logoUrl: json["logoUrl"],
      );

  Map<String, dynamic> toJson() => {
        "operatingHours": operatingHours?.toJson(),
        "_id": id,
        "name": name,
        "address": address,
        "phone": phone,
        "ownerId": ownerId,
        "latitude": latitude,
        "longitude": longitude,
        "status": status,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
        "logoUrl": logoUrl,
      };
}

class OperatingHours {
  bool? is24X7;
  List<Schedule>? schedule;

  OperatingHours({
    this.is24X7,
    this.schedule,
  });

  factory OperatingHours.fromJson(Map<String, dynamic> json) => OperatingHours(
        is24X7: json["is24x7"],
        schedule: json["schedule"] == null
            ? []
            : List<Schedule>.from(
                json["schedule"]!.map((x) => Schedule.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "is24x7": is24X7,
        "schedule": schedule == null
            ? []
            : List<dynamic>.from(schedule!.map((x) => x.toJson())),
      };
}

class Schedule {
  String? day;
  bool? isOpen;
  String? id;
  String? openTime;
  String? closeTime;

  Schedule({
    this.day,
    this.isOpen,
    this.id,
    this.openTime,
    this.closeTime,
  });

  factory Schedule.fromJson(Map<String, dynamic> json) => Schedule(
        day: json["day"],
        isOpen: json["isOpen"],
        id: json["_id"],
        openTime: json["openTime"],
        closeTime: json["closeTime"],
      );

  Map<String, dynamic> toJson() => {
        "day": day,
        "isOpen": isOpen,
        "_id": id,
        "openTime": openTime,
        "closeTime": closeTime,
      };
}

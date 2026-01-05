import 'dart:convert';

import 'package:vfoods/core/models/response_model/restaurant/common_restaurent.dart';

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
  DateTime? createdAt;
  String? gstNumber;
  DateTime? updatedAt;
  String? upiId;
  String? upiQrCodeUrl;
  List<Charge>? charges;

  PaymentSettings({
    this.id,
    this.restaurantId,
    this.v,
    this.createdAt,
    this.gstNumber,
    this.updatedAt,
    this.upiId,
    this.upiQrCodeUrl,
    this.charges,
  });

  factory PaymentSettings.fromJson(Map<String, dynamic> json) =>
      PaymentSettings(
        id: json["_id"],
        restaurantId: json["restaurantId"],
        v: json["__v"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        gstNumber: json["gstNumber"],
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        upiId: json["upiId"],
        upiQrCodeUrl: json["upiQrCodeUrl"],
        charges: json["charges"] == null
            ? []
            : List<Charge>.from(
                json["charges"]!.map((x) => Charge.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "restaurantId": restaurantId,
        "__v": v,
        "createdAt": createdAt?.toIso8601String(),
        "gstNumber": gstNumber,
        "updatedAt": updatedAt?.toIso8601String(),
        "upiId": upiId,
        "upiQrCodeUrl": upiQrCodeUrl,
        "charges": charges == null
            ? []
            : List<dynamic>.from(charges!.map((x) => x.toJson())),
      };
}

class Charge {
  String? name;
  String? type;
  num? value;
  bool? isActive;

  Charge({
    this.name,
    this.type,
    this.value,
    this.isActive,
  });

  factory Charge.fromJson(Map<String, dynamic> json) => Charge(
        name: json["name"],
        type: json["type"],
        value: json["value"],
        isActive: json["isActive"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "type": type,
        "value": value,
        "isActive": isActive,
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
  double? pricePerHour;
  CommonRestaurant? restaurant;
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
        pricePerHour: json["pricePerHour"]?.toDouble(),
        restaurant: json["restaurant"] == null
            ? null
            : CommonRestaurant.fromJson(json["restaurant"]),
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

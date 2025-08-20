// To parse this JSON data, do
//
//     final userOrderResponse = userOrderResponseFromJson(jsonString);

import 'dart:convert';

QrInfoResponse qrInfoResponseFromJson(String str) =>
    QrInfoResponse.fromJson(json.decode(str));

String qrInfoResponseToJson(QrInfoResponse data) => json.encode(data.toJson());

class QrInfoResponse {
  String? message;
  TableInfo? table;

  QrInfoResponse({
    this.message,
    this.table,
  });

  factory QrInfoResponse.fromJson(Map<String, dynamic> json) => QrInfoResponse(
        message: json["message"],
        table: json["table"] == null ? null : TableInfo.fromJson(json["table"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "table": table?.toJson(),
      };
}

class TableInfo {
  String? id;
  String? tableNumber;
  String? qrCode;
  String? location;
  String? status;
  int? capacity;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  RestaurantInfo? restaurant;

  TableInfo({
    this.id,
    this.tableNumber,
    this.qrCode,
    this.location,
    this.status,
    this.capacity,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.restaurant,
  });

  factory TableInfo.fromJson(Map<String, dynamic> json) => TableInfo(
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
        restaurant: json["restaurant"] == null
            ? null
            : RestaurantInfo.fromJson(json["restaurant"]),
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
        "restaurant": restaurant?.toJson(),
      };
}

class RestaurantInfo {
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

  RestaurantInfo({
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
  });

  factory RestaurantInfo.fromJson(Map<String, dynamic> json) => RestaurantInfo(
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
      );

  Map<String, dynamic> toJson() => {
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
      };
}

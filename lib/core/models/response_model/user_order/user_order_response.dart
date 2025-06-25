// To parse this JSON data, do
//
//     final userOrderResponse = userOrderResponseFromJson(jsonString);

import 'dart:convert';

UserOrderResponse userOrderResponseFromJson(String str) =>
    UserOrderResponse.fromJson(json.decode(str));

String userOrderResponseToJson(UserOrderResponse data) =>
    json.encode(data.toJson());

class UserOrderResponse {
  String? message;
  Table? table;

  UserOrderResponse({
    this.message,
    this.table,
  });

  factory UserOrderResponse.fromJson(Map<String, dynamic> json) =>
      UserOrderResponse(
        message: json["message"],
        table: json["table"] == null ? null : Table.fromJson(json["table"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "table": table?.toJson(),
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
  Restaurant? restaurant;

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
    this.restaurant,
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
        restaurant: json["restaurant"] == null
            ? null
            : Restaurant.fromJson(json["restaurant"]),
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

class Restaurant {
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

  Restaurant({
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

  factory Restaurant.fromJson(Map<String, dynamic> json) => Restaurant(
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

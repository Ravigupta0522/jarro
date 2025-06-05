// To parse this JSON data, do
//
//     final createMenuResponse = createMenuResponseFromJson(jsonString);

import 'dart:convert';

CreateMenuResponse createMenuResponseFromJson(String str) => CreateMenuResponse.fromJson(json.decode(str));

String createMenuResponseToJson(CreateMenuResponse data) => json.encode(data.toJson());

class CreateMenuResponse {
    String? message;
    Restaurant? restaurant;

    CreateMenuResponse({
        this.message,
        this.restaurant,
    });

    factory CreateMenuResponse.fromJson(Map<String, dynamic> json) => CreateMenuResponse(
        message: json["message"],
        restaurant: json["restaurant"] == null ? null : Restaurant.fromJson(json["restaurant"]),
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "restaurant": restaurant?.toJson(),
    };
}

class Restaurant {
    String? name;
    String? address;
    String? phone;
    double? latitude;
    double? longitude;
    bool? status;
    String? id;
    DateTime? createdAt;
    DateTime? updatedAt;
    int? v;

    Restaurant({
        this.name,
        this.address,
        this.phone,
        this.latitude,
        this.longitude,
        this.status,
        this.id,
        this.createdAt,
        this.updatedAt,
        this.v,
    });

    factory Restaurant.fromJson(Map<String, dynamic> json) => Restaurant(
        name: json["name"],
        address: json["address"],
        phone: json["phone"],
        latitude: json["latitude"]?.toDouble(),
        longitude: json["longitude"]?.toDouble(),
        status: json["status"],
        id: json["_id"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "address": address,
        "phone": phone,
        "latitude": latitude,
        "longitude": longitude,
        "status": status,
        "_id": id,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
    };
}

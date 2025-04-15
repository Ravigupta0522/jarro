// To parse this JSON data, do
//
//     final menuResponse = menuResponseFromJson(jsonString);

import 'dart:convert';

MenuResponse menuResponseFromJson(String str) => MenuResponse.fromJson(json.decode(str));

String menuResponseToJson(MenuResponse data) => json.encode(data.toJson());

class MenuResponse {
    List<Restaurant>? restaurants;
    int? page;
    int? limit;
    int? totalRestaurants;
    int? totalPages;

    MenuResponse({
        this.restaurants,
        this.page,
        this.limit,
        this.totalRestaurants,
        this.totalPages,
    });

    factory MenuResponse.fromJson(Map<String, dynamic> json) => MenuResponse(
        restaurants: json["restaurants"] == null ? [] : List<Restaurant>.from(json["restaurants"]!.map((x) => Restaurant.fromJson(x))),
        page: json["page"],
        limit: json["limit"],
        totalRestaurants: json["totalRestaurants"],
        totalPages: json["totalPages"],
    );

    Map<String, dynamic> toJson() => {
        "restaurants": restaurants == null ? [] : List<dynamic>.from(restaurants!.map((x) => x.toJson())),
        "page": page,
        "limit": limit,
        "totalRestaurants": totalRestaurants,
        "totalPages": totalPages,
    };
}

class Restaurant {
    String? id;
    String? name;
    String? address;
    String? phone;
    OwnerId? ownerId;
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
        ownerId: json["ownerId"] == null ? null : OwnerId.fromJson(json["ownerId"]),
        latitude: json["latitude"]?.toDouble(),
        longitude: json["longitude"]?.toDouble(),
        status: json["status"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
    );

    Map<String, dynamic> toJson() => {
        "_id": id,
        "name": name,
        "address": address,
        "phone": phone,
        "ownerId": ownerId?.toJson(),
        "latitude": latitude,
        "longitude": longitude,
        "status": status,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
    };
}

class OwnerId {
    String? id;
    String? username;
    String? email;
    String? role;

    OwnerId({
        this.id,
        this.username,
        this.email,
        this.role,
    });

    factory OwnerId.fromJson(Map<String, dynamic> json) => OwnerId(
        id: json["_id"],
        username: json["username"],
        email: json["email"],
        role: json["role"],
    );

    Map<String, dynamic> toJson() => {
        "_id": id,
        "username": username,
        "email": email,
        "role": role,
    };
}

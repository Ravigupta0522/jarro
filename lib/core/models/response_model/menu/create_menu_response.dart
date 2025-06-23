// To parse this JSON data, do
//
//     final createMenuResponse = createMenuResponseFromJson(jsonString);

import 'dart:convert';

CreateMenuResponse createMenuResponseFromJson(String str) =>
    CreateMenuResponse.fromJson(json.decode(str));

String createMenuResponseToJson(CreateMenuResponse data) =>
    json.encode(data.toJson());

class CreateMenuResponse {
  MenuItem? menuItem;

  CreateMenuResponse({
    this.menuItem,
  });

  factory CreateMenuResponse.fromJson(Map<String, dynamic> json) =>
      CreateMenuResponse(
        menuItem: json["menuItem"] == null
            ? null
            : MenuItem.fromJson(json["menuItem"]),
      );

  Map<String, dynamic> toJson() => {
        "menuItem": menuItem?.toJson(),
      };
}

class MenuItem {
  String? restaurantId;
  String? categoryId;
  String? name;
  String? description;
  double? price;
  List<String>? imageUrls;
  String? id;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  MenuItem({
    this.restaurantId,
    this.categoryId,
    this.name,
    this.description,
    this.price,
    this.imageUrls,
    this.id,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        restaurantId: json["restaurantId"],
        categoryId: json["categoryId"],
        name: json["name"],
        description: json["description"],
        price: json["price"]?.toDouble(),
        imageUrls: json["imageUrls"] == null
            ? [] as List<String>
            : List<String>.from(json["imageUrls"]!.map((x) => x)),
        id: json["_id"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
      );

  Map<String, dynamic> toJson() => {
        "restaurantId": restaurantId,
        "categoryId": categoryId,
        "name": name,
        "description": description,
        "price": price,
        "imageUrls": imageUrls == null
            ? []
            : List<dynamic>.from(imageUrls!.map((x) => x)),
        "_id": id,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
      };
}

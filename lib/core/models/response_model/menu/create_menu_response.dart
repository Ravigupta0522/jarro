// To parse this JSON data, do
//
//     final createMenuResponse = createMenuResponseFromJson(jsonString);

import 'dart:convert';

CreateMenuResponse createMenuResponseFromJson(String str) =>
    CreateMenuResponse.fromJson(json.decode(str));

String createMenuResponseToJson(CreateMenuResponse data) =>
    json.encode(data.toJson());

class CreateMenuResponse {
  String message;
  MenuItem menuItem;

  CreateMenuResponse({
    required this.message,
    required this.menuItem,
  });

  factory CreateMenuResponse.fromJson(Map<String, dynamic> json) =>
      CreateMenuResponse(
        message: json["message"],
        menuItem: MenuItem.fromJson(json["menuItem"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "menuItem": menuItem.toJson(),
      };
}

class MenuItem {
  String id;
  String restaurantId;
  String categoryId;
  String name;
  String description;
  double price;
  List<dynamic> imageUrls;
  bool isAvailable;
  DateTime createdAt;
  DateTime updatedAt;
  int v;
  List<dynamic> reviews;

  MenuItem({
    required this.id,
    required this.restaurantId,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrls,
    required this.isAvailable,
    required this.createdAt,
    required this.updatedAt,
    required this.v,
    required this.reviews,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        id: json["_id"],
        restaurantId: json["restaurantId"],
        categoryId: json["categoryId"],
        name: json["name"],
        description: json["description"],
        price: json["price"]?.toDouble(),
        imageUrls: List<dynamic>.from(json["imageUrls"].map((x) => x)),
        isAvailable: json["isAvailable"],
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
        v: json["__v"],
        reviews: List<dynamic>.from(json["reviews"].map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "restaurantId": restaurantId,
        "categoryId": categoryId,
        "name": name,
        "description": description,
        "price": price,
        "imageUrls": List<dynamic>.from(imageUrls.map((x) => x)),
        "isAvailable": isAvailable,
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "__v": v,
        "reviews": List<dynamic>.from(reviews.map((x) => x)),
      };
}

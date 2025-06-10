// To parse this JSON data, do
//
//     final menuResponse = menuResponseFromJson(jsonString);

import 'dart:convert';

MenuResponse menuResponseFromJson(String str) =>
    MenuResponse.fromJson(json.decode(str));

String menuResponseToJson(MenuResponse data) => json.encode(data.toJson());

class MenuResponse {
  List<MenuItem>? menuItems;
  int? page;
  int? limit;
  int? totalItems;
  int? totalPages;

  MenuResponse({
    this.menuItems,
    this.page,
    this.limit,
    this.totalItems,
    this.totalPages,
  });

  factory MenuResponse.fromJson(Map<String, dynamic> json) => MenuResponse(
        menuItems: json["menuItems"] == null
            ? []
            : List<MenuItem>.from(
                json["menuItems"]!.map((x) => MenuItem.fromJson(x))),
        page: json["page"],
        limit: json["limit"],
        totalItems: json["totalItems"],
        totalPages: json["totalPages"],
      );

  Map<String, dynamic> toJson() => {
        "menuItems": menuItems == null
            ? []
            : List<dynamic>.from(menuItems!.map((x) => x.toJson())),
        "page": page,
        "limit": limit,
        "totalItems": totalItems,
        "totalPages": totalPages,
      };
}

class MenuItem {
  String? id;
  String? restaurantId;
  String? categoryId;
  String? name;
  String? description;
  double? price;
  List<String>? imageUrls;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  MenuItem({
    this.id,
    this.restaurantId,
    this.categoryId,
    this.name,
    this.description,
    this.price,
    this.imageUrls,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        id: json["_id"],
        restaurantId: json["restaurantId"],
        categoryId: json["categoryId"],
        name: json["name"],
        description: json["description"],
        price: json["price"]?.toDouble(),
        imageUrls: json["imageUrls"] == null
            ? []
            : List<String>.from(json["imageUrls"]!.map((x) => x)),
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
        "restaurantId": restaurantId,
        "categoryId": categoryId,
        "name": name,
        "description": description,
        "price": price,
        "imageUrls": imageUrls == null
            ? []
            : List<dynamic>.from(imageUrls!.map((x) => x)),
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
      };
}

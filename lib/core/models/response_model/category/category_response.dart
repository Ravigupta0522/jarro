// To parse this JSON data, do
//
//     final categoriesResponse = categoriesResponseFromJson(jsonString);

import 'dart:convert';

CategoriesResponse categoriesResponseFromJson(String str) =>
    CategoriesResponse.fromJson(json.decode(str));

String categoriesResponseToJson(CategoriesResponse data) =>
    json.encode(data.toJson());

class CategoriesResponse {
  List<Category>? categories;
  int? page;
  int? limit;
  int? totalCategories;
  int? totalPages;

  CategoriesResponse({
    this.categories,
    this.page,
    this.limit,
    this.totalCategories,
    this.totalPages,
  });

  factory CategoriesResponse.fromJson(Map<String, dynamic> json) =>
      CategoriesResponse(
        categories: json["categories"] == null
            ? []
            : List<Category>.from(
                json["categories"]!.map((x) => Category.fromJson(x))),
        page: json["page"],
        limit: json["limit"],
        totalCategories: json["totalCategories"],
        totalPages: json["totalPages"],
      );

  Map<String, dynamic> toJson() => {
        "categories": categories == null
            ? []
            : List<dynamic>.from(categories!.map((x) => x.toJson())),
        "page": page,
        "limit": limit,
        "totalCategories": totalCategories,
        "totalPages": totalPages,
      };
}

class Category {
  String? id;
  String? name;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  String? imageUrl;
  bool? isActive;
  int? menuItemCount;
  String? restaurantId;

  Category({
    this.id,
    this.name,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.imageUrl,
    this.isActive,
    this.menuItemCount,
    this.restaurantId,
  });

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        id: json["_id"],
        name: json["name"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
        imageUrl: json["imageUrl"],
        isActive: json["isActive"],
        menuItemCount: json["menuItemCount"],
        restaurantId: json["restaurantId"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "name": name,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
        "imageUrl": imageUrl,
        "isActive": isActive,
        "menuItemCount": menuItemCount,
        "restaurantId": restaurantId,
      };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Category && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

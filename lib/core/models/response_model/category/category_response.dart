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
  String? restaurantId;
  String? name;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  int? menuItemCount;

  Category({
    this.id,
    this.restaurantId,
    this.name,
    this.createdAt,
    this.updatedAt,
    this.menuItemCount,
    this.v,
  });

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        id: json["_id"],
        restaurantId: json["restaurantId"],
        name: json["name"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
        menuItemCount: json["menuItemCount"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "restaurantId": restaurantId,
        "name": name,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
        "menuItemCount": menuItemCount,
      };
}

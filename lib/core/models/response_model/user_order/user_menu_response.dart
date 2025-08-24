// ===================== UserMenuResponse =====================
import 'dart:convert';

import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';

UserMenuResponse createUserGetMenuResponseFromJson(String str) =>
    UserMenuResponse.fromJson(json.decode(str));

String createUserGetMenuResponseToJson(UserMenuResponse data) =>
    json.encode(data.toJson());

class UserMenuResponse {
  List<MenuItem>? menuItems;
  List<FoodCategory>? categories;
  Pagination? pagination;

  UserMenuResponse({
    this.menuItems,
    this.categories,
    this.pagination,
  });

  factory UserMenuResponse.fromJson(Map<String, dynamic> json) =>
      UserMenuResponse(
        menuItems: json["data"] == null
            ? []
            : List<MenuItem>.from(
                json["data"].map((x) => MenuItem.fromJson(x))),
        categories: json["categoryList"] == null
            ? []
            : List<FoodCategory>.from(
                json["categoryList"].map((x) => FoodCategory.fromJson(x))),
        pagination: json["pagination"] == null
            ? null
            : Pagination.fromJson(json["pagination"]),
      );

  Map<String, dynamic> toJson() => {
        "data": menuItems?.map((x) => x.toJson()).toList(),
        "categoryList": categories?.map((x) => x.toJson()).toList(),
        "pagination": pagination?.toJson(),
      };
}

// ===================== Category & Pagination =====================
class FoodCategory {
  String? id;
  String? name;
  String? imageUrl;

  FoodCategory({this.id, this.name, this.imageUrl});

  factory FoodCategory.fromJson(Map<String, dynamic> json) => FoodCategory(
        id: json["_id"],
        name: json["name"],
        imageUrl: json["imageUrl"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "name": name,
        "imageUrl": imageUrl,
      };
}

class Pagination {
  int? total;
  int? page;
  int? limit;
  int? totalPages;

  Pagination({this.total, this.page, this.limit, this.totalPages});

  factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        total: json["total"],
        page: json["page"],
        limit: json["limit"],
        totalPages: json["totalPages"],
      );

  Map<String, dynamic> toJson() => {
        "total": total,
        "page": page,
        "limit": limit,
        "totalPages": totalPages,
      };
}

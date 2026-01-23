// To parse this JSON data, do
//
//     final getFullMenuResponse = getFullMenuResponseFromJson(jsonString);

import 'dart:convert';

import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';

import '../admin_order/admin_order_response.dart';

GetFullMenuResponse getFullMenuResponseFromJson(String str) =>
    GetFullMenuResponse.fromJson(json.decode(str));

String getFullMenuResponseToJson(GetFullMenuResponse data) =>
    json.encode(data.toJson());

class GetFullMenuResponse {
  bool? success;
  List<MenuCategory>? data;
  Pagination? pagination;

  GetFullMenuResponse({
    this.success,
    this.data,
    this.pagination,
  });

  factory GetFullMenuResponse.fromJson(Map<String, dynamic> json) =>
      GetFullMenuResponse(
        success: json["success"],
        data: json["data"] == null
            ? []
            : List<MenuCategory>.from(
                json["data"]!.map((x) => MenuCategory.fromJson(x))),
        pagination: json["pagination"] == null
            ? null
            : Pagination.fromJson(json["pagination"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
      };
}

class MenuCategory {
  String? categoryId;
  String? categoryName;
  List<MenuItem>? items;

  MenuCategory({
    this.categoryId,
    this.categoryName,
    this.items,
  });

  factory MenuCategory.fromJson(Map<String, dynamic> json) => MenuCategory(
        categoryId: json["categoryId"],
        categoryName: json["categoryName"],
        items: json["items"] == null
            ? []
            : List<MenuItem>.from(
                json["items"]!.map((x) => MenuItem.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "categoryId": categoryId,
        "categoryName": categoryName,
        "items": items == null
            ? []
            : List<dynamic>.from(items!.map((x) => x.toJson())),
      };
}

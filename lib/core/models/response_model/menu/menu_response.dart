// To parse this JSON data, do
//
//     final menuResponse = menuResponseFromJson(jsonString);

import 'dart:convert';

import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';

MenuResponse menuResponseFromJson(String str) =>
    MenuResponse.fromJson(json.decode(str));

String menuResponseToJson(MenuResponse data) => json.encode(data.toJson());

class MenuResponse {
  List<MenuItem>? menuItems;
  int? page;
  int? limit;
  int? totalItems;
  int? totalPages;
  Filters? filters;

  MenuResponse({
    this.menuItems,
    this.page,
    this.limit,
    this.totalItems,
    this.totalPages,
    this.filters,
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
        filters:
            json["filters"] == null ? null : Filters.fromJson(json["filters"]),
      );

  Map<String, dynamic> toJson() => {
        "menuItems": menuItems == null
            ? []
            : List<dynamic>.from(menuItems!.map((x) => x.toJson())),
        "page": page,
        "limit": limit,
        "totalItems": totalItems,
        "totalPages": totalPages,
        "filters": filters?.toJson(),
      };
}

class Filters {
  String? sortBy;
  String? sortOrder;

  Filters({
    this.sortBy,
    this.sortOrder,
  });

  factory Filters.fromJson(Map<String, dynamic> json) => Filters(
        sortBy: json["sortBy"],
        sortOrder: json["sortOrder"],
      );

  Map<String, dynamic> toJson() => {
        "sortBy": sortBy,
        "sortOrder": sortOrder,
      };
}

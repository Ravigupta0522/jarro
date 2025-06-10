// To parse this JSON data, do
//
//     final menuResponse = menuResponseFromJson(jsonString);

import 'dart:convert';

import 'package:vfoods/core/models/response_model/menu/create_menu_response.dart';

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

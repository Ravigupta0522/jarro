// To parse this JSON data, do
//
//     final getInventoryResponse = getInventoryResponseFromJson(jsonString);

import 'dart:convert';

GetInventoryResponse getInventoryResponseFromJson(String str) =>
    GetInventoryResponse.fromJson(json.decode(str));

String getInventoryResponseToJson(GetInventoryResponse data) =>
    json.encode(data.toJson());

class GetInventoryResponse {
  int? totalCategories;
  int? totalTables;
  int? totalMenuItems;

  GetInventoryResponse({
    this.totalCategories,
    this.totalTables,
    this.totalMenuItems,
  });

  factory GetInventoryResponse.fromJson(Map<String, dynamic> json) =>
      GetInventoryResponse(
        totalCategories: json["totalCategories"],
        totalTables: json["totalTables"],
        totalMenuItems: json["totalMenuItems"],
      );

  Map<String, dynamic> toJson() => {
        "totalCategories": totalCategories,
        "totalTables": totalTables,
        "totalMenuItems": totalMenuItems,
      };
}

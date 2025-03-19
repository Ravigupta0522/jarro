// To parse this JSON data, do
//
//     final updateCategoryResponse = updateCategoryResponseFromJson(jsonString);

import 'dart:convert';

import 'package:vfoods/core/models/response_model/category/category_response.dart';

UpdateCategoryResponse updateCategoryResponseFromJson(String str) =>
    UpdateCategoryResponse.fromJson(json.decode(str));

String updateCategoryResponseToJson(UpdateCategoryResponse data) =>
    json.encode(data.toJson());

class UpdateCategoryResponse {
  String? message;
  Category? category;

  UpdateCategoryResponse({
    this.message,
    this.category,
  });

  factory UpdateCategoryResponse.fromJson(Map<String, dynamic> json) =>
      UpdateCategoryResponse(
        message: json["message"],
        category: json["category"] == null
            ? null
            : Category.fromJson(json["category"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "category": category?.toJson(),
      };
}

// To parse this JSON data, do
//
//     final createCategoryResponse = createCategoryResponseFromJson(jsonString);

import 'dart:convert';

import 'package:vfoods/core/models/response_model/category/category_response.dart';

CreateCategoryResponse createCategoryResponseFromJson(String str) =>
    CreateCategoryResponse.fromJson(json.decode(str));

String createCategoryResponseToJson(CreateCategoryResponse data) =>
    json.encode(data.toJson());

class CreateCategoryResponse {
  Category? category;

  CreateCategoryResponse({
    this.category,
  });

  factory CreateCategoryResponse.fromJson(Map<String, dynamic> json) =>
      CreateCategoryResponse(
        category: json["category"] == null
            ? null
            : Category.fromJson(json["category"]),
      );

  Map<String, dynamic> toJson() => {
        "category": category?.toJson(),
      };
}

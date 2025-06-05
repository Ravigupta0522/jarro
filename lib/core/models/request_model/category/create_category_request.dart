// To parse this JSON data, do
//
//     final createCategoryRequest = createCategoryRequestFromJson(jsonString);

import 'dart:convert';

CreateCategoryRequest createCategoryRequestFromJson(String str) =>
    CreateCategoryRequest.fromJson(json.decode(str));

String createCategoryRequestToJson(CreateCategoryRequest data) =>
    json.encode(data.toJson());

class CreateCategoryRequest {
  String name;

  CreateCategoryRequest({
    required this.name,
  });

  factory CreateCategoryRequest.fromJson(Map<String, dynamic> json) =>
      CreateCategoryRequest(
        name: json["name"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
      };
}

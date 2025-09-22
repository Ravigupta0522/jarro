// To parse this JSON data, do
//
//     final createCategoryRequest = createCategoryRequestFromJson(jsonString);

import 'dart:convert';
import 'dart:io';

CreateCategoryRequest createCategoryRequestFromJson(String str) =>
    CreateCategoryRequest.fromJson(json.decode(str));

String createCategoryRequestToJson(CreateCategoryRequest data) =>
    json.encode(data.toJson());

class CreateCategoryRequest {
  String name;
  File? image;

  CreateCategoryRequest({
    required this.name,
    this.image,
  });

  factory CreateCategoryRequest.fromJson(Map<String, dynamic> json) =>
      CreateCategoryRequest(
        name: json["name"],
        image: json["image"] == null ? null : File(json["image"]),
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "image": image?.path,
      };
}

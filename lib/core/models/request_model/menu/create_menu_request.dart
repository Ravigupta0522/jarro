// To parse this JSON data, do
//
//     final createMenuRequest = createMenuRequestFromJson(jsonString);

import 'dart:convert';

CreateMenuRequest createMenuRequestFromJson(String str) => CreateMenuRequest.fromJson(json.decode(str));

String createMenuRequestToJson(CreateMenuRequest data) => json.encode(data.toJson());

class CreateMenuRequest {
    String restaurantId;
    String categoryId;
    String name;
    String description;
    double price;
    String imageUrl;

    CreateMenuRequest({
        required this.restaurantId,
        required this.categoryId,
        required this.name,
        required this.description,
        required this.price,
        required this.imageUrl,
    });

    factory CreateMenuRequest.fromJson(Map<String, dynamic> json) => CreateMenuRequest(
        restaurantId: json["restaurantId"],
        categoryId: json["categoryId"],
        name: json["name"],
        description: json["description"],
        price: json["price"]?.toDouble(),
        imageUrl: json["imageUrl"],
    );

    Map<String, dynamic> toJson() => {
        "restaurantId": restaurantId,
        "categoryId": categoryId,
        "name": name,
        "description": description,
        "price": price,
        "imageUrl": imageUrl,
    };
}

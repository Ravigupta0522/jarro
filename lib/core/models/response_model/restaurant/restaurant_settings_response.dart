// To parse this JSON data, do
//
//     final restaurantSettingsResponse = restaurantSettingsResponseFromJson(jsonString);

import 'dart:convert';

import 'package:vfoods/core/models/response_model/restaurant/common_restaurent.dart';

RestaurantSettingsResponse restaurantSettingsResponseFromJson(String str) =>
    RestaurantSettingsResponse.fromJson(json.decode(str));

String restaurantSettingsResponseToJson(RestaurantSettingsResponse data) =>
    json.encode(data.toJson());

class RestaurantSettingsResponse {
  String? message;
  CommonRestaurent? restaurant;
  List<CommonRestaurent>? restaurants;
  int? page;
  int? limit;
  int? totalRestaurants;
  int? totalPages;

  RestaurantSettingsResponse({
    this.message,
    this.restaurant,
    this.restaurants,
    this.page,
    this.limit,
    this.totalRestaurants,
    this.totalPages,
  });

  factory RestaurantSettingsResponse.fromJson(Map<String, dynamic> json) =>
      RestaurantSettingsResponse(
        message: json["message"],
        // Handle single restaurant response (for update/create)
        restaurant: json["restaurant"] == null
            ? null
            : CommonRestaurent.fromJson(json["restaurant"]),
        // Handle array of restaurants response (for get all)
        restaurants: json["restaurants"] == null
            ? null
            : List<CommonRestaurent>.from(
                json["restaurants"].map((x) => CommonRestaurent.fromJson(x))),
        page: json["page"],
        limit: json["limit"],
        totalRestaurants: json["totalRestaurants"],
        totalPages: json["totalPages"],
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "restaurant": restaurant?.toJson(),
        "restaurants": restaurants == null
            ? null
            : List<dynamic>.from(restaurants!.map((x) => x.toJson())),
        "page": page,
        "limit": limit,
        "totalRestaurants": totalRestaurants,
        "totalPages": totalPages,
      };
}

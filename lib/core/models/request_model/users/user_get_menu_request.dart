// To parse this JSON data, do
//
//     final createUserGetMenuRequest = createUserGetMenuRequestFromJson(jsonString);

import 'dart:convert';

UserMenuRequest createUserGetMenuRequestFromJson(String str) =>
    UserMenuRequest.fromJson(json.decode(str));

String createUserGetMenuRequestToJson(UserMenuRequest data) =>
    json.encode(data.toJson());

class UserMenuRequest {
  String restaurantId;
  String categoryId;
  bool isAvailable;
  int minPrice;
  int maxPrice;
  String sortBy;
  String sortOrder;
  int page;
  int limit;
  String query;
  bool isCategoryListRequired;

  UserMenuRequest({
    required this.restaurantId,
    required this.categoryId,
    required this.isAvailable,
    required this.minPrice,
    required this.maxPrice,
    required this.sortBy,
    required this.sortOrder,
    required this.page,
    required this.limit,
    required this.query,
    required this.isCategoryListRequired,
  });

  factory UserMenuRequest.fromJson(Map<String, dynamic> json) =>
      UserMenuRequest(
        restaurantId: json["restaurantId"],
        categoryId: json["categoryId"],
        isAvailable: json["isAvailable"],
        minPrice: json["minPrice"],
        maxPrice: json["maxPrice"],
        sortBy: json["sortBy"],
        sortOrder: json["sortOrder"],
        page: json["page"],
        limit: json["limit"],
        query: json["query"],
        isCategoryListRequired: json["isCategoryListRequired"],
      );

  Map<String, dynamic> toJson() => {
        "restaurantId": restaurantId,
        "categoryId": categoryId,
        "isAvailable": isAvailable,
        "minPrice": minPrice,
        "maxPrice": maxPrice,
        "sortBy": sortBy,
        "sortOrder": sortOrder,
        "page": page,
        "limit": limit,
        "query": query,
        "isCategoryListRequired": isCategoryListRequired,
      };
}

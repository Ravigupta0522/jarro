import 'dart:convert';

UserMenuRequest createUserGetMenuRequestFromJson(String str) =>
    UserMenuRequest.fromJson(json.decode(str));

String createUserGetMenuRequestToJson(UserMenuRequest data) =>
    json.encode(data.toJson());

class UserMenuRequest {
  String restaurantId;
  String? categoryId;
  bool? isAvailable;
  int? minPrice;
  int? maxPrice;
  String? sortBy;
  String? sortOrder;
  int? page;
  int? limit;
  String? query;
  bool? isCategoryListRequired;

  UserMenuRequest({
    required this.restaurantId,
    this.categoryId,
    this.isAvailable,
    this.minPrice,
    this.maxPrice,
    this.sortBy,
    this.sortOrder,
    this.page,
    this.limit,
    this.query,
    this.isCategoryListRequired,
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
        if (categoryId != null) "categoryId": categoryId,
        if (isAvailable != null) "isAvailable": isAvailable,
        if (minPrice != null) "minPrice": minPrice,
        if (maxPrice != null) "maxPrice": maxPrice,
        if (sortBy != null) "sortBy": sortBy,
        if (sortOrder != null) "sortOrder": sortOrder,
        if (page != null) "page": page,
        if (limit != null) "limit": limit,
        if (query != null) "query": query,
        if (isCategoryListRequired != null)
          "isCategoryListRequired": isCategoryListRequired,
      };
}

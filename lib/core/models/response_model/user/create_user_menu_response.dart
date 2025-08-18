// To parse this JSON data, do
//
//     final createUserGetMenuRespose = createUserGetMenuResposeFromJson(jsonString);

import 'dart:convert';

UserMenuRespose createUserGetMenuResposeFromJson(String str) =>
    UserMenuRespose.fromJson(json.decode(str));

String createUserGetMenuResposeToJson(UserMenuRespose data) =>
    json.encode(data.toJson());

class UserMenuRespose {
  Pagination? pagination;

  UserMenuRespose({
    this.pagination,
  });

  factory UserMenuRespose.fromJson(Map<String, dynamic> json) =>
      UserMenuRespose(
        pagination: json["pagination"] == null
            ? null
            : Pagination.fromJson(json["pagination"]),
      );

  Map<String, dynamic> toJson() => {
        "pagination": pagination?.toJson(),
      };
}

class CategoryList {
  String? id;
  String? name;
  String? imageUrl;

  CategoryList({
    this.id,
    this.name,
    this.imageUrl,
  });

  factory CategoryList.fromJson(Map<String, dynamic> json) => CategoryList(
        id: json["_id"],
        name: json["name"],
        imageUrl: json["imageUrl"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "name": name,
        "imageUrl": imageUrl,
      };
}

class MenuItem {
  String? id;
  String? name;
  String? description;
  double? price;
  List<String>? imageUrls;
  bool? isAvailable;
  int? preparationTime;

  MenuItem({
    this.id,
    this.name,
    this.description,
    this.price,
    this.imageUrls,
    this.isAvailable,
    this.preparationTime,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        id: json["_id"],
        name: json["name"],
        description: json["description"],
        price: json["price"]?.toDouble(),
        imageUrls: json["imageUrls"] == null
            ? []
            : List<String>.from(json["imageUrls"]!.map((x) => x)),
        isAvailable: json["isAvailable"],
        preparationTime: json["preparationTime"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "name": name,
        "description": description,
        "price": price,
        "imageUrls": imageUrls == null
            ? []
            : List<dynamic>.from(imageUrls!.map((x) => x)),
        "isAvailable": isAvailable,
        "preparationTime": preparationTime,
      };
}

class Pagination {
  int? total;
  int? page;
  int? limit;
  int? totalPages;

  Pagination({
    this.total,
    this.page,
    this.limit,
    this.totalPages,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        total: json["total"],
        page: json["page"],
        limit: json["limit"],
        totalPages: json["totalPages"],
      );

  Map<String, dynamic> toJson() => {
        "total": total,
        "page": page,
        "limit": limit,
        "totalPages": totalPages,
      };
}

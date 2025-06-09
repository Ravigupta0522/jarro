// To parse this JSON data, do
//
//     final menuResponse = menuResponseFromJson(jsonString);

import 'dart:convert';

MenuResponse menuResponseFromJson(String str) =>
    MenuResponse.fromJson(json.decode(str));

String menuResponseToJson(MenuResponse data) => json.encode(data.toJson());

class MenuResponse {
  List<MenuItem>? menuItems;
  int? page;
  int? limit;
  int? totalItems;
  int? totalPages;

  MenuResponse({
    this.menuItems,
    this.page,
    this.limit,
    this.totalItems,
    this.totalPages,
  });

  factory MenuResponse.fromJson(Map<String, dynamic> json) => MenuResponse(
        menuItems: json["menuItems"] == null
            ? []
            : List<MenuItem>.from(
                json["menuItems"]!.map((x) => MenuItem.fromJson(x))),
        page: json["page"],
        limit: json["limit"],
        totalItems: json["totalItems"],
        totalPages: json["totalPages"],
      );

  Map<String, dynamic> toJson() => {
        "menuItems": menuItems == null
            ? []
            : List<dynamic>.from(menuItems!.map((x) => x.toJson())),
        "page": page,
        "limit": limit,
        "totalItems": totalItems,
        "totalPages": totalPages,
      };
}

class MenuItem {
  String? id;
  RestaurantId? restaurantId;
  CategoryId? categoryId;
  Name? name;
  Description? description;
  double? price;
  List<String>? imageUrls;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  MenuItem({
    this.id,
    this.restaurantId,
    this.categoryId,
    this.name,
    this.description,
    this.price,
    this.imageUrls,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        id: json["_id"],
        restaurantId: restaurantIdValues.map[json["restaurantId"]]!,
        categoryId: categoryIdValues.map[json["categoryId"]]!,
        name: nameValues.map[json["name"]]!,
        description: descriptionValues.map[json["description"]]!,
        price: json["price"]?.toDouble(),
        imageUrls: json["imageUrls"] == null
            ? []
            : List<String>.from(json["imageUrls"]!.map((x) => x)),
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "restaurantId": restaurantIdValues.reverse[restaurantId],
        "categoryId": categoryIdValues.reverse[categoryId],
        "name": nameValues.reverse[name],
        "description": descriptionValues.reverse[description],
        "price": price,
        "imageUrls": imageUrls == null
            ? []
            : List<dynamic>.from(imageUrls!.map((x) => x)),
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
      };
}

enum CategoryId {
  THE_65_F2_A0_D6_EABC654321098722,
  THE_65_F2_A0_D6_EABC654321098765
}

final categoryIdValues = EnumValues({
  "65f2a0d6eabc654321098722": CategoryId.THE_65_F2_A0_D6_EABC654321098722,
  "65f2a0d6eabc654321098765": CategoryId.THE_65_F2_A0_D6_EABC654321098765
});

enum Description { CLASSIC_CHEESE_PIZZA_WITH_FRESH_BASIL }

final descriptionValues = EnumValues({
  "Classic cheese pizza with fresh basil.":
      Description.CLASSIC_CHEESE_PIZZA_WITH_FRESH_BASIL
});

enum Name { FA, MARGHERITA_PIZZA, YTYU }

final nameValues = EnumValues({
  "fa": Name.FA,
  "Margherita Pizza": Name.MARGHERITA_PIZZA,
  "ytyu": Name.YTYU
});

enum RestaurantId { THE_67_CCD3_CE0_ECD779_AF0229_BE9 }

final restaurantIdValues = EnumValues({
  "67ccd3ce0ecd779af0229be9": RestaurantId.THE_67_CCD3_CE0_ECD779_AF0229_BE9
});

class EnumValues<T> {
  Map<String, T> map;
  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));
    return reverseMap;
  }
}

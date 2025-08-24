import 'dart:convert';

// ===================== Common MenuItem =====================
class MenuItem {
  String? id;
  String? restaurantId;
  String? categoryId;
  String? name;
  String? description;
  List<MenuVariants>? variants;
  List<String>? imageUrls;
  bool? isAvailable;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  double? price;
  List<dynamic>? reviews;
  int? preparationTime;
  int? reviewCount;
  int? averageRating;
  int quantity;

  MenuItem(
      {this.id,
      this.restaurantId,
      this.categoryId,
      this.name,
      this.description,
      this.variants,
      this.imageUrls,
      this.isAvailable,
      this.createdAt,
      this.updatedAt,
      this.v,
      this.reviews,
      this.preparationTime,
      this.reviewCount,
      this.averageRating,
      this.quantity = 0});

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        id: json["_id"],
        restaurantId: json["restaurantId"],
        categoryId: json["categoryId"],
        name: json["name"],
        description: json["description"],
        variants: json["variants"] == null
            ? []
            : List<MenuVariants>.from(
                json["variants"].map((x) => MenuVariants.fromJson(x))),
        imageUrls: json["imageUrls"] == null
            ? []
            : List<String>.from(json["imageUrls"].map((x) => x.toString())),
        isAvailable: json["isAvailable"],
        createdAt: json["createdAt"] != null
            ? DateTime.parse(json["createdAt"])
            : null,
        updatedAt: json["updatedAt"] != null
            ? DateTime.parse(json["updatedAt"])
            : null,
        v: json["__v"],
        reviews: json["reviews"] ?? [],
        preparationTime: json["preparationTime"],
        reviewCount: json["reviewCount"],
        averageRating: json["averageRating"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "restaurantId": restaurantId,
        "categoryId": categoryId,
        "name": name,
        "description": description,
        "variants": variants == null
            ? []
            : List<dynamic>.from(variants!.map((x) => x.toJson())),
        "imageUrls": imageUrls,
        "isAvailable": isAvailable,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
        "reviews": reviews,
        "preparationTime": preparationTime,
        "reviewCount": reviewCount,
        "averageRating": averageRating,
      };
}

// ===================== CreateMenuResponse =====================
CreateMenuResponse createMenuResponseFromJson(String str) =>
    CreateMenuResponse.fromJson(json.decode(str));

String createMenuResponseToJson(CreateMenuResponse data) =>
    json.encode(data.toJson());

class CreateMenuResponse {
  String message;
  MenuItem menuItem;

  CreateMenuResponse({
    required this.message,
    required this.menuItem,
  });

  factory CreateMenuResponse.fromJson(Map<String, dynamic> json) =>
      CreateMenuResponse(
        message: json["message"],
        menuItem: MenuItem.fromJson(json["menuItem"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "menuItem": menuItem.toJson(),
      };
}

class MenuVariants {
  String? label;
  String? quantityDesc;
  double? price;

  MenuVariants({
    this.label,
    this.quantityDesc,
    this.price,
  });

  factory MenuVariants.fromJson(Map<String, dynamic> json) => MenuVariants(
        label: json["label"],
        quantityDesc: json["quantityDesc"],
        price: json["price"]?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "label": label,
        "quantityDesc": quantityDesc,
        "price": price,
      };
}

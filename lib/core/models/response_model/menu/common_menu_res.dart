import 'dart:convert';

// ===================== Common MenuItem =====================
class MenuItem {
  String? id;
  String? restaurantId;
  String? categoryId;
  String? name;
  String? description;
  double? price;
  List<String>? imageUrls;
  bool? isAvailable;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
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
      this.price,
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
        price: json["price"]?.toDouble(),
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
        "price": price,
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

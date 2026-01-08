import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';

class CartMenuItem {
  String? id;
  String? name;
  String? description;
  MenuVariants? variant;
  List<String>? imageUrls;
  int quantity = 0;
  double price = 0.0;
  int preparationTime = 0;
  String? categoryId; // Added categoryId

  CartMenuItem({
    this.id,
    this.name,
    this.description,
    this.variant,
    this.imageUrls,
    this.quantity = 0,
    this.price = 0.0,
    this.preparationTime = 0,
    this.categoryId,
  });

  factory CartMenuItem.fromJson(Map<String, dynamic> json) => CartMenuItem(
        id: json["_id"],
        name: json["name"],
        price: json["price"] != null
            ? double.tryParse(json["price"].toString()) ?? 0.0
            : 0.0,
        description: json["description"],
        variant: MenuVariants.fromJson(json["variant"]),
        imageUrls: json["imageUrls"] == null
            ? []
            : List<String>.from(json["imageUrls"].map((x) => x.toString())),
        quantity: json["quantity"] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "name": name,
        "description": description,
        "variant": variant?.toJson(),
        "imageUrls": imageUrls,
        "quantity": quantity,
        "price": price,
        "preparationTime": preparationTime,
      };
}

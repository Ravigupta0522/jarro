import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';

class CartMenuItem {
  String? id;
  String? name;
  String? description;
  MenuVariants variant;
  List<String>? imageUrls;
  int quantity = 0;

  CartMenuItem({
    this.id,
    this.name,
    this.description,
    required this.variant,
    this.imageUrls,
    this.quantity = 0,
  });

  factory CartMenuItem.fromJson(Map<String, dynamic> json) => CartMenuItem(
        id: json["_id"],
        name: json["name"],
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
        "variant": variant.toJson(),
        "imageUrls": imageUrls,
        "quantity": quantity,
      };
}

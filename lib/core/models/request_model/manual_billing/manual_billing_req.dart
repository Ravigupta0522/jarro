// To parse this JSON data, do
//
//     final manualBillingRequest = manualBillingRequestFromJson(jsonString);

import 'dart:convert';

import 'package:vfoods/core/models/request_model/users/place_order_request.dart';

ManualBillingRequest manualBillingRequestFromJson(String str) =>
    ManualBillingRequest.fromJson(json.decode(str));

String manualBillingRequestToJson(ManualBillingRequest data) =>
    json.encode(data.toJson());

class ManualBillingRequest {
  UserInfo? user;
  String? restaurantId;
  String? tableId;
  List<Item>? items;

  ManualBillingRequest({
    this.user,
    this.restaurantId,
    this.tableId,
    this.items,
  });

  factory ManualBillingRequest.fromJson(Map<String, dynamic> json) =>
      ManualBillingRequest(
        user: json["user"] == null ? null : UserInfo.fromJson(json["user"]),
        restaurantId: json["restaurantId"],
        tableId: json["tableId"],
        items: json["items"] == null
            ? []
            : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "user": user?.toJson(),
        "restaurantId": restaurantId,
        "tableId": tableId,
        "items": items == null
            ? []
            : List<dynamic>.from(items!.map((x) => x.toJson())),
      };
}

class Item {
  String? menuItemId;
  int? quantity;
  String? variantLabel;

  Item({
    this.menuItemId,
    this.quantity,
    this.variantLabel,
  });

  factory Item.fromJson(Map<String, dynamic> json) => Item(
        menuItemId: json["menuItemId"],
        quantity: json["quantity"],
        variantLabel: json["variantLabel"],
      );

  Map<String, dynamic> toJson() => {
        "menuItemId": menuItemId,
        "quantity": quantity,
        "variantLabel": variantLabel,
      };
}

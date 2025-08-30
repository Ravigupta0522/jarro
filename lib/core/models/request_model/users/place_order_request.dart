// To parse this JSON data, do
//
//     final placeOrderRequest = placeOrderRequestFromJson(jsonString);

import 'dart:convert';

PlaceOrderRequest placeOrderRequestFromJson(String str) =>
    PlaceOrderRequest.fromJson(json.decode(str));

String placeOrderRequestToJson(PlaceOrderRequest data) =>
    json.encode(data.toJson());

class PlaceOrderRequest {
  UserInfo? user;
  String? restaurantId;
  String? tableId;
  String? parentOrderId;
  List<OrderItem>? items;
  String? specialInstructions;

  PlaceOrderRequest({
    this.user,
    this.restaurantId,
    this.tableId,
    this.items,
    this.parentOrderId,
    this.specialInstructions,
  });

  factory PlaceOrderRequest.fromJson(Map<String, dynamic> json) =>
      PlaceOrderRequest(
        user: json["user"] == null ? null : UserInfo.fromJson(json["user"]),
        restaurantId: json["restaurantId"],
        tableId: json["tableId"],
        parentOrderId: json["parentOrderId"],
        items: json["items"] == null
            ? []
            : List<OrderItem>.from(
                json["items"]!.map((x) => OrderItem.fromJson(x))),
        specialInstructions: json["specialInstructions"],
      );

  Map<String, dynamic> toJson() => {
        "user": user?.toJson(),
        "restaurantId": restaurantId,
        "tableId": tableId,
        "parentOrderId": parentOrderId,
        "items": items == null
            ? []
            : List<dynamic>.from(items!.map((x) => x.toJson())),
        "specialInstructions": specialInstructions,
      };
}

class OrderItem {
  String? menuItemId;
  String? variantLabel;
  int? quantity;

  OrderItem({
    this.menuItemId,
    this.variantLabel,
    this.quantity,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        menuItemId: json["menuItemId"],
        variantLabel: json["variantLabel"],
        quantity: json["quantity"],
      );

  Map<String, dynamic> toJson() => {
        "menuItemId": menuItemId,
        "quantity": quantity,
        "variantLabel": variantLabel,
      };
}

class UserInfo {
  String? userId;
  String? name;
  String? mobile;

  UserInfo({
    this.userId,
    this.name,
    this.mobile,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) => UserInfo(
        name: json["name"],
        mobile: json["mobile"],
        userId: json["userId"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "mobile": mobile,
        "userId": userId,
      };
}

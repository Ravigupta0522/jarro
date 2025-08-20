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
  List<OrderItem>? items;

  PlaceOrderRequest({
    this.user,
    this.restaurantId,
    this.tableId,
    this.items,
  });

  factory PlaceOrderRequest.fromJson(Map<String, dynamic> json) =>
      PlaceOrderRequest(
        user: json["user"] == null ? null : UserInfo.fromJson(json["user"]),
        restaurantId: json["restaurantId"],
        tableId: json["tableId"],
        items: json["items"] == null
            ? []
            : List<OrderItem>.from(
                json["items"]!.map((x) => OrderItem.fromJson(x))),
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

class OrderItem {
  String? menuItemId;
  int? quantity;
  String? specialInstructions;

  OrderItem({
    this.menuItemId,
    this.quantity,
    this.specialInstructions,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        menuItemId: json["menuItemId"],
        quantity: json["quantity"],
        specialInstructions: json["specialInstructions"],
      );

  Map<String, dynamic> toJson() => {
        "menuItemId": menuItemId,
        "quantity": quantity,
        "specialInstructions": specialInstructions,
      };
}

class UserInfo {
  dynamic userId;
  String? name;
  String? mobile;

  UserInfo({
    this.userId,
    this.name,
    this.mobile,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) => UserInfo(
        userId: json["userId"],
        name: json["name"],
        mobile: json["mobile"],
      );

  Map<String, dynamic> toJson() => {
        "userId": userId,
        "name": name,
        "mobile": mobile,
      };
}

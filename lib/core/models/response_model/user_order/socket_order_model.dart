// To parse this JSON data, do
//
//     final socketOrderModel = socketOrderModelFromJson(jsonString);

import 'dart:convert';

SocketOrderModel socketOrderModelFromJson(String str) =>
    SocketOrderModel.fromJson(json.decode(str));

String socketOrderModelToJson(SocketOrderModel data) =>
    json.encode(data.toJson());

class SocketOrderModel {
  final String? message;
  final String? orderId;
  final String? orderNumber;
  final String? tableId;
  final List<Item>? items;
  final double? totalAmount;
  final String? status;

  SocketOrderModel({
    this.message,
    this.orderId,
    this.orderNumber,
    this.tableId,
    this.items,
    this.totalAmount,
    this.status,
  });

  factory SocketOrderModel.fromJson(Map<String, dynamic> json) =>
      SocketOrderModel(
        message: json["message"],
        orderId: json["orderId"],
        orderNumber: json["orderNumber"],
        tableId: json["tableId"],
        items: json["items"] == null
            ? []
            : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
        totalAmount: json["totalAmount"]?.toDouble(),
        status: json["status"],
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "orderId": orderId,
        "orderNumber": orderNumber,
        "tableId": tableId,
        "items": items == null
            ? []
            : List<dynamic>.from(items!.map((x) => x.toJson())),
        "totalAmount": totalAmount,
        "status": status,
      };
}

class Item {
  final String? menuItemId;
  final int? quantity;
  final String? name;
  final double? priceAtOrderTime;

  Item({
    this.menuItemId,
    this.quantity,
    this.name,
    this.priceAtOrderTime,
  });

  factory Item.fromJson(Map<String, dynamic> json) => Item(
        menuItemId: json["menuItemId"],
        quantity: json["quantity"],
        name: json["name"],
        priceAtOrderTime: json["priceAtOrderTime"]?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "menuItemId": menuItemId,
        "quantity": quantity,
        "name": name,
        "priceAtOrderTime": priceAtOrderTime,
      };
}

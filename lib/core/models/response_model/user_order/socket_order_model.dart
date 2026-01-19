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
  final String? tableNumber; // ✅ Table number from socket event
  final List<NewOrderItem>? items;
  final double? totalAmount;
  final String? status;

  SocketOrderModel({
    this.message,
    this.orderId,
    this.orderNumber,
    this.tableId,
    this.tableNumber,
    this.items,
    this.totalAmount,
    this.status,
  });

  factory SocketOrderModel.fromJson(Map<String, dynamic> json) {
    // 🔍 Try multiple possible field names for table number
    String? tableNumber = json["tableNumber"] ??
        json["tableName"] ??
        json["table_number"] ??
        json["table"];

    // 🔍 If tableId is an object, try to extract tableNumber from it
    if (tableNumber == null && json["tableId"] is Map) {
      final tableIdObj = json["tableId"] as Map<String, dynamic>;
      tableNumber = tableIdObj["tableNumber"] ??
          tableIdObj["tableName"] ??
          tableIdObj["table_number"];
    }

    // 🔍 Extract tableId (could be string or object ID)
    String? tableId;
    if (json["tableId"] is String) {
      tableId = json["tableId"];
    } else if (json["tableId"] is Map) {
      tableId = (json["tableId"] as Map<String, dynamic>)["_id"] ??
          (json["tableId"] as Map<String, dynamic>)["id"];
    }

    return SocketOrderModel(
      message: json["message"],
      orderId: json["orderId"],
      orderNumber: json["orderNumber"],
      tableId: tableId,
      tableNumber:
          tableNumber, // ✅ Parse tableNumber from multiple possible fields
      items: json["items"] == null
          ? []
          : List<NewOrderItem>.from(
              json["items"]!.map((x) => NewOrderItem.fromJson(x))),
      totalAmount: json["totalAmount"]?.toDouble(),
      status: json["status"],
    );
  }

  Map<String, dynamic> toJson() => {
        "message": message,
        "orderId": orderId,
        "orderNumber": orderNumber,
        "tableId": tableId,
        "tableNumber": tableNumber, // ✅ Include tableNumber in JSON
        "items": items == null
            ? []
            : List<dynamic>.from(items!.map((x) => x.toJson())),
        "totalAmount": totalAmount,
        "status": status,
      };
}

class NewOrderItem {
  final String? menuItemId;
  final int? quantity;
  final String? menuName;
  final double? priceAtOrderTime;
  final String? variantLabel;

  NewOrderItem({
    this.menuItemId,
    this.quantity,
    this.menuName,
    this.priceAtOrderTime,
    this.variantLabel,
  });

  factory NewOrderItem.fromJson(Map<String, dynamic> json) => NewOrderItem(
        menuItemId: json["menuItemId"],
        quantity: json["quantity"],
        menuName: json["menuName"],
        priceAtOrderTime: json["priceAtOrderTime"]?.toDouble(),
        variantLabel: json["variantLabel"],
      );

  Map<String, dynamic> toJson() => {
        "menuItemId": menuItemId,
        "quantity": quantity,
        "menuName": menuName,
        "priceAtOrderTime": priceAtOrderTime,
        "variantLabel": variantLabel,
      };
}

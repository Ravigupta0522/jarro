// To parse this JSON data, do
//
//     final socketUserOrderStatus = socketUserOrderStatusFromJson(jsonString);

import 'dart:convert';

import 'package:vfoods/core/helpers/enums.dart';
import 'package:vfoods/core/helpers/extentions.dart';

SocketUserOrderStatus socketUserOrderStatusFromJson(String str) =>
    SocketUserOrderStatus.fromJson(json.decode(str));

String socketUserOrderStatusToJson(SocketUserOrderStatus data) =>
    json.encode(data.toJson());

class SocketUserOrderStatus {
  final String? orderId;
  final String? orderNumber;
  final OrderStatus? status;
  final String? message;
  final double? amount;
  final String? tableNumber;
  final DateTime? timestamp;

  SocketUserOrderStatus({
    this.orderId,
    this.orderNumber,
    this.status,
    this.message,
    this.amount,
    this.tableNumber,
    this.timestamp,
  });

  factory SocketUserOrderStatus.fromJson(Map<String, dynamic> json) =>
      SocketUserOrderStatus(
        orderId: json["orderId"],
        orderNumber: json["orderNumber"],
        status: OrderStatusX.fromString(json["status"] ?? ""),
        message: json["message"],
        amount: (json["amount"] as num?)?.toDouble(),
        tableNumber: json["tableNumber"],
        timestamp: json["timestamp"] == null
            ? null
            : DateTime.parse(json["timestamp"]),
      );

  Map<String, dynamic> toJson() => {
        "orderId": orderId,
        "orderNumber": orderNumber,
        "status": status,
        "message": message,
        "amount": amount,
        "tableNumber": tableNumber,
        "timestamp": timestamp?.toIso8601String(),
      };
}

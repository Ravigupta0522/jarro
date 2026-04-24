// To parse this JSON data, do
//
//     final orderHistoryResponse = orderHistoryResponseFromJson(jsonString);

import 'dart:convert';

import 'package:vfoods/core/helpers/enums.dart';
import 'package:vfoods/core/helpers/extentions.dart';
import 'package:vfoods/core/models/request_model/users/place_order_request.dart';

OrderHistoryResponse orderHistoryResponseFromJson(String str) =>
    OrderHistoryResponse.fromJson(json.decode(str));

String orderHistoryResponseToJson(OrderHistoryResponse data) =>
    json.encode(data.toJson());

class OrderHistoryResponse {
  List<OrderHistory>? orders;
  int? page;
  int? limit;
  double? total;
  int? totalPages;

  OrderHistoryResponse({
    this.orders,
    this.page,
    this.limit,
    this.total,
    this.totalPages,
  });

  factory OrderHistoryResponse.fromJson(Map<String, dynamic> json) =>
      OrderHistoryResponse(
        orders: json["orders"] == null
            ? []
            : List<OrderHistory>.from(
                json["orders"]!.map((x) => OrderHistory.fromJson(x))),
        page: json["page"],
        limit: json["limit"],
        total: json["total"]?.toDouble(),
        totalPages: json["totalPages"],
      );

  Map<String, dynamic> toJson() => {
        "orders": orders == null
            ? []
            : List<dynamic>.from(orders!.map((x) => x.toJson())),
        "page": page,
        "limit": limit,
        "total": total,
        "totalPages": totalPages,
      };
}

class OrderHistory {
  String? id;
  String? orderNumber;
  UserInfo? user;
  String? parentOrderId;
  RestaurantId? restaurantId;
  String? tableId;
  List<Item>? items;
  String? specialInstructions;
  Charges? charges;
  Payment? payment;
  OrderStatus? status;
  TimeStamp? timeStamp;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  OrderHistory({
    this.id,
    this.orderNumber,
    this.user,
    this.parentOrderId,
    this.restaurantId,
    this.tableId,
    this.items,
    this.specialInstructions,
    this.charges,
    this.payment,
    this.status,
    this.timeStamp,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory OrderHistory.fromJson(Map<String, dynamic> json) => OrderHistory(
        id: json["_id"],
        orderNumber: json["orderNumber"],
        user: json["user"] == null ? null : UserInfo.fromJson(json["user"]),
        parentOrderId: json["parentOrderId"],
        restaurantId: json["restaurantId"] == null
            ? null
            : RestaurantId.fromJson(json["restaurantId"]),
        tableId: json["tableId"],
        items: json["items"] == null
            ? []
            : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
        specialInstructions: json["specialInstructions"],
        charges:
            json["charges"] == null ? null : Charges.fromJson(json["charges"]),
        payment:
            json["payment"] == null ? null : Payment.fromJson(json["payment"]),
        status: OrderStatusX.fromString(json["status"]),
        timeStamp: json["timeStamp"] == null
            ? null
            : TimeStamp.fromJson(json["timeStamp"]),
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "orderNumber": orderNumber,
        "user": user?.toJson(),
        "parentOrderId": parentOrderId,
        "restaurantId": restaurantId?.toJson(),
        "tableId": tableId,
        "items": items == null
            ? []
            : List<dynamic>.from(items!.map((x) => x.toJson())),
        "specialInstructions": specialInstructions,
        "charges": charges?.toJson(),
        "payment": payment?.toJson(),
        "status": status?.stringValue,
        "timeStamp": timeStamp?.toJson(),
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
      };
}

class Charges {
  double? subTotal;
  List<AppliedCharge>? appliedCharges;
  double? discount;
  double? grandTotal;

  Charges({
    this.subTotal,
    this.appliedCharges,
    this.discount,
    this.grandTotal,
  });

  factory Charges.fromJson(Map<String, dynamic> json) => Charges(
        subTotal: (json["subTotal"] as num?)?.toDouble(),
        appliedCharges: json["appliedCharges"] == null
            ? []
            : List<AppliedCharge>.from(
                json["appliedCharges"]!.map((x) => AppliedCharge.fromJson(x))),
        discount: (json["discount"] as num?)?.toDouble(),
        grandTotal: (json["grandTotal"] as num?)?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "subTotal": subTotal,
        "appliedCharges": appliedCharges == null
            ? []
            : List<dynamic>.from(appliedCharges!.map((x) => x.toJson())),
        "discount": discount,
        "grandTotal": grandTotal,
      };
}

class AppliedCharge {
  String? name;
  String? type;
  num? value;
  double? amount;
  String? id;

  AppliedCharge({
    this.name,
    this.type,
    this.value,
    this.amount,
    this.id,
  });

  factory AppliedCharge.fromJson(Map<String, dynamic> json) => AppliedCharge(
        name: json["name"],
        type: json["type"],
        value: json["value"],
        amount: (json["amount"] as num?)?.toDouble(),
        id: json["_id"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "type": type,
        "value": value,
        "amount": amount,
        "_id": id,
      };
}

// Keep Tax class for backward compatibility
class Tax {
  String? name;
  num? percentage;
  num? amount;
  String? id;

  Tax({
    this.name,
    this.percentage,
    this.amount,
    this.id,
  });

  factory Tax.fromJson(Map<String, dynamic> json) => Tax(
        name: json["name"],
        percentage: json["percentage"],
        amount: json["amount"],
        id: json["_id"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "percentage": percentage,
        "amount": amount,
        "_id": id,
      };
}

class Item {
  String? name;
  int? quantity;
  String? variantLabel;
  double? priceAtOrderTime;

  Item({
    this.name,
    this.quantity,
    this.variantLabel,
    this.priceAtOrderTime,
  });

  factory Item.fromJson(Map<String, dynamic> json) => Item(
        name: json["name"],
        quantity: (json["quantity"] as num?)?.toInt(),
        variantLabel: json["variantLabel"],
        priceAtOrderTime: (json["priceAtOrderTime"] as num?)?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "quantity": quantity,
        "variantLabel": variantLabel,
        "priceAtOrderTime": priceAtOrderTime,
      };
}

class Payment {
  String? status;
  double? paidAmount;
  dynamic paidAt;

  Payment({
    this.status,
    this.paidAmount,
    this.paidAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) => Payment(
        status: json["status"],
        paidAmount: (json["paidAmount"] as num?)?.toDouble(),
        paidAt: json["paidAt"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "paidAmount": paidAmount,
        "paidAt": paidAt,
      };
}

class RestaurantId {
  String? id;
  String? name;
  String? address;
  String? phone;
  String? ownerId;
  double? latitude;
  double? longitude;
  bool? status;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  RestaurantId({
    this.id,
    this.name,
    this.address,
    this.phone,
    this.ownerId,
    this.latitude,
    this.longitude,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory RestaurantId.fromJson(Map<String, dynamic> json) => RestaurantId(
        id: json["_id"],
        name: json["name"],
        address: json["address"],
        phone: json["phone"],
        ownerId: json["ownerId"],
        latitude: json["latitude"]?.toDouble(),
        longitude: json["longitude"]?.toDouble(),
        status: json["status"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "name": name,
        "address": address,
        "phone": phone,
        "ownerId": ownerId,
        "latitude": latitude,
        "longitude": longitude,
        "status": status,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
      };
}

class TimeStamp {
  dynamic confirmedAt;
  dynamic readyAt;
  dynamic deliveredAt;
  dynamic cancelledAt;
  String? id;
  DateTime? orderedAt;

  TimeStamp({
    this.confirmedAt,
    this.readyAt,
    this.deliveredAt,
    this.cancelledAt,
    this.id,
    this.orderedAt,
  });

  factory TimeStamp.fromJson(Map<String, dynamic> json) => TimeStamp(
        confirmedAt: json["confirmedAt"],
        readyAt: json["readyAt"],
        deliveredAt: json["deliveredAt"],
        cancelledAt: json["cancelledAt"],
        id: json["_id"],
        orderedAt: json["orderedAt"] == null
            ? null
            : DateTime.parse(json["orderedAt"]),
      );

  Map<String, dynamic> toJson() => {
        "confirmedAt": confirmedAt,
        "readyAt": readyAt,
        "deliveredAt": deliveredAt,
        "cancelledAt": cancelledAt,
        "_id": id,
        "orderedAt": orderedAt?.toIso8601String(),
      };
}

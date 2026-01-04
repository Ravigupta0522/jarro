// To parse this JSON data, do
//
//     final placeOrderResponse = placeOrderResponseFromJson(jsonString);

import 'dart:convert';

import 'package:vfoods/core/models/request_model/users/place_order_request.dart';

PlaceOrderResponse placeOrderResponseFromJson(String str) =>
    PlaceOrderResponse.fromJson(json.decode(str));

String placeOrderResponseToJson(PlaceOrderResponse data) =>
    json.encode(data.toJson());

class PlaceOrderResponse {
  bool? success;
  OrderResponse? order;

  PlaceOrderResponse({
    this.success,
    this.order,
  });

  factory PlaceOrderResponse.fromJson(Map<String, dynamic> json) =>
      PlaceOrderResponse(
        success: json["success"],
        order: json["order"] == null
            ? null
            : OrderResponse.fromJson(json["order"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "order": order?.toJson(),
      };
}

class OrderResponse {
  String? orderNumber;
  UserInfo? user;
  String? restaurantId;
  String? tableId;
  List<Item>? items;
  Charges? charges;
  Payment? payment;
  String? status;
  TimeStamp? timeStamp;
  String? id;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  OrderResponse({
    this.orderNumber,
    this.user,
    this.restaurantId,
    this.tableId,
    this.items,
    this.charges,
    this.payment,
    this.status,
    this.timeStamp,
    this.id,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory OrderResponse.fromJson(Map<String, dynamic> json) => OrderResponse(
        orderNumber: json["orderNumber"],
        user: json["user"] == null ? null : UserInfo.fromJson(json["user"]),
        restaurantId: json["restaurantId"],
        tableId: json["tableId"],
        items: json["items"] == null
            ? []
            : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
        charges:
            json["charges"] == null ? null : Charges.fromJson(json["charges"]),
        payment:
            json["payment"] == null ? null : Payment.fromJson(json["payment"]),
        status: json["status"],
        timeStamp: json["timeStamp"] == null
            ? null
            : TimeStamp.fromJson(json["timeStamp"]),
        id: json["_id"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
      );

  Map<String, dynamic> toJson() => {
        "orderNumber": orderNumber,
        "user": user?.toJson(),
        "restaurantId": restaurantId,
        "tableId": tableId,
        "items": items == null
            ? []
            : List<dynamic>.from(items!.map((x) => x.toJson())),
        "charges": charges?.toJson(),
        "payment": payment?.toJson(),
        "status": status,
        "timeStamp": timeStamp?.toJson(),
        "_id": id,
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
        amount: json["amount"]?.toDouble(),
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
  String? menuItemId;
  int? quantity;
  double? priceAtOrderTime;
  String? id;

  Item({
    this.menuItemId,
    this.quantity,
    this.priceAtOrderTime,
    this.id,
  });

  factory Item.fromJson(Map<String, dynamic> json) => Item(
        menuItemId: json["menuItemId"],
        quantity: json["quantity"],
        priceAtOrderTime: json["priceAtOrderTime"]?.toDouble(),
        id: json["_id"],
      );

  Map<String, dynamic> toJson() => {
        "menuItemId": menuItemId,
        "quantity": quantity,
        "priceAtOrderTime": priceAtOrderTime,
        "_id": id,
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
        paidAmount: json["paidAmount"]?.toDouble(),
        paidAt: json["paidAt"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "paidAmount": paidAmount,
        "paidAt": paidAt,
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

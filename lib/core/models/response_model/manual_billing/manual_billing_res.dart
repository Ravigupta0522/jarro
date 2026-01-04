// To parse this JSON data, do
//
//     final manualBillingResponce = manualBillingResponceFromJson(jsonString);

import 'dart:convert';

import 'package:vfoods/core/models/request_model/users/place_order_request.dart';
import 'package:vfoods/core/models/response_model/admin_order/create_invoice_response.dart';

ManualBillingResponce manualBillingResponceFromJson(String str) =>
    ManualBillingResponce.fromJson(json.decode(str));

String manualBillingResponceToJson(ManualBillingResponce data) =>
    json.encode(data.toJson());

class ManualBillingResponce {
  bool? success;
  String? message;
  Order? order;
  Invoice? invoice;

  ManualBillingResponce({
    this.success,
    this.message,
    this.order,
    this.invoice,
  });

  factory ManualBillingResponce.fromJson(Map<String, dynamic> json) =>
      ManualBillingResponce(
        success: json["success"],
        message: json["message"],
        order: json["order"] == null ? null : Order.fromJson(json["order"]),
        invoice:
            json["invoice"] == null ? null : Invoice.fromJson(json["invoice"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "order": order?.toJson(),
        "invoice": invoice?.toJson(),
      };
}

class Invoice {
  String? parentOrderId;
  String? restaurantId;
  String? tableId;
  UserInfo? user;
  List<InvoiceItem>? items;
  Charges? charges;
  Payment? payment;
  String? id;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  Invoice({
    this.parentOrderId,
    this.restaurantId,
    this.tableId,
    this.user,
    this.items,
    this.charges,
    this.payment,
    this.id,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory Invoice.fromJson(Map<String, dynamic> json) => Invoice(
        parentOrderId: json["parentOrderId"],
        restaurantId: json["restaurantId"],
        tableId: json["tableId"],
        user: json["user"] == null ? null : UserInfo.fromJson(json["user"]),
        items: json["items"] == null
            ? []
            : List<InvoiceItem>.from(
                json["items"]!.map((x) => InvoiceItem.fromJson(x))),
        charges:
            json["charges"] == null ? null : Charges.fromJson(json["charges"]),
        payment:
            json["payment"] == null ? null : Payment.fromJson(json["payment"]),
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
        "parentOrderId": parentOrderId,
        "restaurantId": restaurantId,
        "tableId": tableId,
        "user": user?.toJson(),
        "items": items == null
            ? []
            : List<dynamic>.from(items!.map((x) => x.toJson())),
        "charges": charges?.toJson(),
        "payment": payment?.toJson(),
        "_id": id,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
      };
}

class InvoiceItem {
  String? orderId;
  String? menuItemId;
  String? name;
  String? variantLabel;
  int? quantity;
  double? priceAtOrderTime;
  double? total;

  InvoiceItem({
    this.orderId,
    this.menuItemId,
    this.name,
    this.variantLabel,
    this.quantity,
    this.priceAtOrderTime,
    this.total,
  });

  factory InvoiceItem.fromJson(Map<String, dynamic> json) => InvoiceItem(
        orderId: json["orderId"],
        menuItemId: json["menuItemId"],
        name: json["name"],
        variantLabel: json["variantLabel"],
        quantity: json["quantity"],
        priceAtOrderTime: json["priceAtOrderTime"]?.toDouble(),
        total: json["total"]?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "orderId": orderId,
        "menuItemId": menuItemId,
        "name": name,
        "variantLabel": variantLabel,
        "quantity": quantity,
        "priceAtOrderTime": priceAtOrderTime,
        "total": total,
      };
}

class Charges {
  double? subTotal;
  List<Tax>? taxes;
  double? serviceCharge;
  double? tableCharge;
  double? discount;
  double? grandTotal;

  Charges({
    this.subTotal,
    this.taxes,
    this.serviceCharge,
    this.tableCharge,
    this.discount,
    this.grandTotal,
  });

  factory Charges.fromJson(Map<String, dynamic> json) => Charges(
        subTotal: (json["subTotal"] as num?)?.toDouble(),
        taxes: json["taxes"] == null
            ? []
            : List<Tax>.from(json["taxes"]!.map((x) => Tax.fromJson(x))),
        serviceCharge: (json["serviceCharge"] as num?)?.toDouble(),
        tableCharge: (json["tableCharge"] as num?)?.toDouble(),
        discount: (json["discount"] as num?)?.toDouble(),
        grandTotal: (json["grandTotal"] as num?)?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "subTotal": subTotal,
        "taxes": taxes == null
            ? []
            : List<dynamic>.from(taxes!.map((x) => x.toJson())),
        "serviceCharge": serviceCharge,
        "tableCharge": tableCharge,
        "discount": discount,
        "grandTotal": grandTotal,
      };
}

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

class Order {
  dynamic parentOrderId;
  String? orderNumber;
  UserInfo? user;
  String? restaurantId;
  String? tableId;
  List<OrderItem>? items;
  String? specialInstructions;
  Charges? charges;
  Payment? payment;
  String? status;
  TimeStamp? timeStamp;
  String? id;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  Order({
    this.parentOrderId,
    this.orderNumber,
    this.user,
    this.restaurantId,
    this.tableId,
    this.items,
    this.specialInstructions,
    this.charges,
    this.payment,
    this.status,
    this.timeStamp,
    this.id,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        parentOrderId: json["parentOrderId"],
        orderNumber: json["orderNumber"],
        user: json["user"] == null ? null : UserInfo.fromJson(json["user"]),
        restaurantId: json["restaurantId"],
        tableId: json["tableId"],
        items: json["items"] == null
            ? []
            : List<OrderItem>.from(
                json["items"]!.map((x) => OrderItem.fromJson(x))),
        specialInstructions: json["specialInstructions"],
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
        "parentOrderId": parentOrderId,
        "orderNumber": orderNumber,
        "user": user?.toJson(),
        "restaurantId": restaurantId,
        "tableId": tableId,
        "items": items == null
            ? []
            : List<dynamic>.from(items!.map((x) => x.toJson())),
        "specialInstructions": specialInstructions,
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

class OrderItem {
  String? menuItemId;
  int? quantity;
  String? variantLabel;
  double? priceAtOrderTime;

  OrderItem({
    this.menuItemId,
    this.quantity,
    this.variantLabel,
    this.priceAtOrderTime,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        menuItemId: json["menuItemId"],
        quantity: json["quantity"],
        variantLabel: json["variantLabel"],
        priceAtOrderTime: json["priceAtOrderTime"]?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "menuItemId": menuItemId,
        "quantity": quantity,
        "variantLabel": variantLabel,
        "priceAtOrderTime": priceAtOrderTime,
      };
}

class TimeStamp {
  DateTime? orderedAt;
  dynamic confirmedAt;
  dynamic readyAt;
  DateTime? deliveredAt;
  dynamic cancelledAt;

  TimeStamp({
    this.orderedAt,
    this.confirmedAt,
    this.readyAt,
    this.deliveredAt,
    this.cancelledAt,
  });

  factory TimeStamp.fromJson(Map<String, dynamic> json) => TimeStamp(
        orderedAt: json["orderedAt"] == null
            ? null
            : DateTime.parse(json["orderedAt"]),
        confirmedAt: json["confirmedAt"],
        readyAt: json["readyAt"],
        deliveredAt: json["deliveredAt"] == null
            ? null
            : DateTime.parse(json["deliveredAt"]),
        cancelledAt: json["cancelledAt"],
      );

  Map<String, dynamic> toJson() => {
        "orderedAt": orderedAt?.toIso8601String(),
        "confirmedAt": confirmedAt,
        "readyAt": readyAt,
        "deliveredAt": deliveredAt?.toIso8601String(),
        "cancelledAt": cancelledAt,
      };
}

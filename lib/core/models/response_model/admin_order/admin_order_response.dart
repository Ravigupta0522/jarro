// To parse this JSON data, do
//
//     final adminOrderResponse = adminOrderResponseFromJson(jsonString);

import 'dart:convert';

import 'package:vfoods/core/models/request_model/users/place_order_request.dart';

import '../../../helpers/exports.dart';

AdminOrderResponse adminOrderResponseFromJson(String str) =>
    AdminOrderResponse.fromJson(json.decode(str));

String adminOrderResponseToJson(AdminOrderResponse data) =>
    json.encode(data.toJson());

class AdminOrderResponse {
  bool? success;
  String? message;
  List<AdminOrder>? data;
  Pagination? pagination;

  AdminOrderResponse({
    this.success,
    this.message,
    this.data,
    this.pagination,
  });

  factory AdminOrderResponse.fromJson(Map<String, dynamic> json) =>
      AdminOrderResponse(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<AdminOrder>.from(
                json["data"]!.map((x) => AdminOrder.fromJson(x))),
        pagination: json["pagination"] == null
            ? null
            : Pagination.fromJson(json["pagination"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
      };
}

// Response model for single order API
class SingleOrderResponse {
  bool? success;
  String? message;
  AdminOrder? data;

  SingleOrderResponse({
    this.success,
    this.message,
    this.data,
  });

  factory SingleOrderResponse.fromJson(Map<String, dynamic> json) =>
      SingleOrderResponse(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : AdminOrder.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class AdminOrder {
  String? id;
  String? orderNumber;
  UserInfo? user;
  String? parentOrderId;
  String? restaurantId;
  TableId? tableId;
  List<Item>? items;
  String? specialInstructions;
  Charges? charges;
  Payment? payment;
  OrderStatus? status;
  TimeStamp? timeStamp;
  String? invoiceId;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  AdminOrder({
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
    this.invoiceId,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory AdminOrder.fromJson(Map<String, dynamic> json) => AdminOrder(
        id: json["_id"],
        orderNumber: json["orderNumber"],
        user: json["user"] == null ? null : UserInfo.fromJson(json["user"]),
        parentOrderId: json["parentOrderId"],
        restaurantId: json["restaurantId"],
        tableId:
            json["tableId"] == null ? null : TableId.fromJson(json["tableId"]),
        items: json["items"] == null
            ? []
            : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
        specialInstructions: json["specialInstructions"],
        charges:
            json["charges"] == null ? null : Charges.fromJson(json["charges"]),
        payment:
            json["payment"] == null ? null : Payment.fromJson(json["payment"]),
        status: json["status"] == null
            ? null
            : OrderStatusX.fromString(json["status"] ?? ""),
        timeStamp: json["timeStamp"] == null
            ? null
            : TimeStamp.fromJson(json["timeStamp"]),
        invoiceId: json["invoiceId"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
      );

  get quantity => null;

  Map<String, dynamic> toJson() => {
        "_id": id,
        "orderNumber": orderNumber,
        "user": user?.toJson(),
        "parentOrderId": parentOrderId,
        "restaurantId": restaurantId,
        "tableId": tableId?.toJson(),
        "items": items == null
            ? []
            : List<dynamic>.from(items!.map((x) => x.toJson())),
        "specialInstructions": specialInstructions,
        "charges": charges?.toJson(),
        "payment": payment?.toJson(),
        "status": status,
        "timeStamp": timeStamp?.toJson(),
        "invoiceId": invoiceId,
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
        subTotal: json["subTotal"]?.toDouble(),
        appliedCharges: json["appliedCharges"] == null
            ? []
            : List<AppliedCharge>.from(
                json["appliedCharges"]!.map((x) => AppliedCharge.fromJson(x))),
        discount: json["discount"]?.toDouble(),
        grandTotal: json["grandTotal"]?.toDouble(),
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
  String? type; // 'percentage' or 'amount'
  num? value; // The value (9 for 9%, or 10 for ₹10)
  double? amount; // The calculated amount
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
  MenuItemId? menuItemId;
  int? quantity;
  double? priceAtOrderTime;
  String? id;
  String? variantLabel;
  String? name; // Direct name field for some API responses

  Item({
    this.menuItemId,
    this.quantity,
    this.priceAtOrderTime,
    this.id,
    this.variantLabel,
    this.name,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    // Handle both cases: when menuItemId is an object or when name is directly in item
    MenuItemId? menuItem;
    String? itemName;

    if (json["menuItemId"] != null) {
      if (json["menuItemId"] is Map<String, dynamic>) {
        menuItem = MenuItemId.fromJson(json["menuItemId"]);
      }
    }

    // If name is directly in the item, use it
    if (json["name"] != null) {
      itemName = json["name"];
    }

    return Item(
      menuItemId: menuItem,
      quantity: json["quantity"],
      priceAtOrderTime: json["priceAtOrderTime"]?.toDouble(),
      id: json["_id"],
      variantLabel: json["variantLabel"],
      name: itemName,
    );
  }

  Map<String, dynamic> toJson() => {
        "menuItemId": menuItemId?.toJson(),
        "quantity": quantity,
        "priceAtOrderTime": priceAtOrderTime,
        "_id": id,
        "variantLabel": variantLabel,
        "name": name,
      };
}

class MenuItemId {
  String? id;
  String? name;
  List<String>? imageUrls;

  MenuItemId({
    this.id,
    this.name,
    this.imageUrls,
  });

  factory MenuItemId.fromJson(Map<String, dynamic> json) => MenuItemId(
        id: json["_id"],
        name: json["name"],
        imageUrls: json["imageUrls"] == null
            ? []
            : List<String>.from(json["imageUrls"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "name": name,
        "imageUrls": imageUrls == null
            ? []
            : List<dynamic>.from(imageUrls!.map((x) => x)),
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

class TableId {
  String? id;
  String? tableNumber;
  String? location;

  TableId({
    this.id,
    this.tableNumber,
    this.location,
  });

  factory TableId.fromJson(Map<String, dynamic> json) => TableId(
        id: json["_id"],
        tableNumber: json["tableNumber"],
        location: json["location"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "tableNumber": tableNumber,
        "location": location,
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

class Pagination {
  int? page;
  int? limit;
  int? totalOrders;
  int? totalPages;

  Pagination({
    this.page,
    this.limit,
    this.totalOrders,
    this.totalPages,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        page: json["page"],
        limit: json["limit"],
        totalOrders: json["totalOrders"],
        totalPages: json["totalPages"],
      );

  Map<String, dynamic> toJson() => {
        "page": page,
        "limit": limit,
        "totalOrders": totalOrders,
        "totalPages": totalPages,
      };
}

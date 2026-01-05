// To parse this JSON data, do
//
// final getInvoicesResponce = getInvoicesResponceFromJson(jsonString);

import 'dart:convert';

GetInvoicesResponce getInvoicesResponceFromJson(String str) =>
    GetInvoicesResponce.fromJson(json.decode(str));

String getInvoicesResponceToJson(GetInvoicesResponce data) =>
    json.encode(data.toJson());

class GetInvoicesResponce {
  String? message;
  List<Datum>? data;
  Pagination? pagination;

  GetInvoicesResponce({
    this.message,
    this.data,
    this.pagination,
  });

  factory GetInvoicesResponce.fromJson(Map<String, dynamic> json) =>
      GetInvoicesResponce(
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        pagination: json["pagination"] == null
            ? null
            : Pagination.fromJson(json["pagination"]),
      );

  get id => null;

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
      };
}

class Datum {
  User? user;
  Charges? charges;
  Payment? payment;
  String? id;
  String? parentOrderId;
  String? restaurantId;
  String? tableId;
  List<Item>? items;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  Datum({
    this.user,
    this.charges,
    this.payment,
    this.id,
    this.parentOrderId,
    this.restaurantId,
    this.tableId,
    this.items,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        charges:
            json["charges"] == null ? null : Charges.fromJson(json["charges"]),
        payment:
            json["payment"] == null ? null : Payment.fromJson(json["payment"]),
        id: json["_id"],
        parentOrderId: json["parentOrderId"],
        restaurantId: json["restaurantId"],
        tableId: json["tableId"],
        items: json["items"] == null
            ? []
            : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
      );

  Map<String, dynamic> toJson() => {
        "user": user?.toJson(),
        "charges": charges?.toJson(),
        "payment": payment?.toJson(),
        "_id": id,
        "parentOrderId": parentOrderId,
        "restaurantId": restaurantId,
        "tableId": tableId,
        "items": items == null
            ? []
            : List<dynamic>.from(items!.map((x) => x.toJson())),
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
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

class Charges {
  double? subTotal;
  List<AppliedCharge>? appliedCharges;
  List<Tax>? taxes;
  double? serviceCharge;
  double? tableCharge;
  double? discount;
  double? grandTotal;

  Charges({
    this.subTotal,
    this.appliedCharges,
    this.taxes,
    this.serviceCharge,
    this.tableCharge,
    this.discount,
    this.grandTotal,
  });

  factory Charges.fromJson(Map<String, dynamic> json) => Charges(
        subTotal: (json["subTotal"] as num?)?.toDouble(),
        appliedCharges: json["appliedCharges"] == null
            ? []
            : List<AppliedCharge>.from(
                json["appliedCharges"]!.map((x) => AppliedCharge.fromJson(x))),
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
        "appliedCharges": appliedCharges == null
            ? []
            : List<dynamic>.from(appliedCharges!.map((x) => x.toJson())),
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
  int? percentage;
  double? amount;
  String? id;

  Tax({
    this.name,
    this.percentage,
    this.amount,
    this.id,
  });

  factory Tax.fromJson(Map<String, dynamic> json) => Tax(
        name: json["name"],
        percentage: (json["percentage"] as num?)?.toInt(),
        amount: (json["amount"] as num?)?.toDouble(),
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
  String? orderId;
  String? menuItemId;
  String? name;
  String? variantLabel;
  int? quantity;
  double? priceAtOrderTime;
  double? total;

  Item({
    this.orderId,
    this.menuItemId,
    this.name,
    this.variantLabel,
    this.quantity,
    this.priceAtOrderTime,
    this.total,
  });

  factory Item.fromJson(Map<String, dynamic> json) => Item(
        orderId: json["orderId"],
        menuItemId: json["menuItemId"],
        name: json["name"],
        variantLabel: json["variantLabel"],
        quantity: (json["quantity"] as num?)?.toInt(),
        priceAtOrderTime: (json["priceAtOrderTime"] as num?)?.toDouble(),
        total: (json["total"] as num?)?.toDouble(),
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

class Payment {
  String? method;
  String? status;
  String? transactionId;
  double? paidAmount;
  DateTime? paidAt;

  Payment({
    this.method,
    this.status,
    this.transactionId,
    this.paidAmount,
    this.paidAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) => Payment(
        method: json["method"],
        status: json["status"],
        transactionId: json["transactionId"],
        paidAmount: json["paidAmount"]?.toDouble(),
        paidAt: json["paidAt"] == null ? null : DateTime.parse(json["paidAt"]),
      );

  Map<String, dynamic> toJson() => {
        "method": method,
        "status": status,
        "transactionId": transactionId,
        "paidAmount": paidAmount,
        "paidAt": paidAt?.toIso8601String(),
      };
}

class User {
  String? userId;
  String? name;
  String? mobile;

  User({
    this.userId,
    this.name,
    this.mobile,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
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

class Pagination {
  int? page;
  int? limit;
  int? totalPages;
  int? totalCount;

  Pagination({
    this.page,
    this.limit,
    this.totalPages,
    this.totalCount,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        page: json["page"] is int
            ? json["page"]
            : (json["page"] as num?)?.toInt(),
        limit: json["limit"] is int
            ? json["limit"]
            : (json["limit"] as num?)?.toInt(),
        totalPages: json["totalPages"] is int
            ? json["totalPages"]
            : (json["totalPages"] as num?)?.toInt(),
        totalCount: json["totalCount"] is int
            ? json["totalCount"]
            : (json["totalCount"] as num?)?.toInt(),
      );

  Map<String, dynamic> toJson() => {
        "page": page,
        "limit": limit,
        "totalPages": totalPages,
        "totalCount": totalCount,
      };
}

// To parse this JSON data, do
//
//     final createInvoicesResponse = createInvoicesResponseFromJson(jsonString);

import 'dart:convert';

CreateInvoicesResponse createInvoicesResponseFromJson(String str) =>
    CreateInvoicesResponse.fromJson(json.decode(str));

String createInvoicesResponseToJson(CreateInvoicesResponse data) =>
    json.encode(data.toJson());

class CreateInvoicesResponse {
  String? message;
  Invoice? invoice;

  CreateInvoicesResponse({
    this.message,
    this.invoice,
  });

  factory CreateInvoicesResponse.fromJson(Map<String, dynamic> json) =>
      CreateInvoicesResponse(
        message: json["message"],
        invoice:
            json["invoice"] == null ? null : Invoice.fromJson(json["invoice"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "invoice": invoice?.toJson(),
      };
}

class Invoice {
  String? parentOrderId;
  String? restaurantId;
  String? tableId;
  User? user;
  List<Item>? items;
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
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        items: json["items"] == null
            ? []
            : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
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
  dynamic paidAt;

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
        paidAmount: (json["paidAmount"] as num?)?.toDouble(),
        paidAt: json["paidAt"],
      );

  Map<String, dynamic> toJson() => {
        "method": method,
        "status": status,
        "transactionId": transactionId,
        "paidAmount": paidAmount,
        "paidAt": paidAt,
      };
}

class User {
  String? name;
  String? mobile;

  User({
    this.name,
    this.mobile,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        name: json["name"],
        mobile: json["mobile"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "mobile": mobile,
      };
}

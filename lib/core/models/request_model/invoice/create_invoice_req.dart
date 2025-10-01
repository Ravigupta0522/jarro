// To parse this JSON data, do
//
//     final createInvoicesRequest = createInvoicesRequestFromJson(jsonString);

import 'dart:convert';

CreateInvoicesRequest createInvoicesRequestFromJson(String str) =>
    CreateInvoicesRequest.fromJson(json.decode(str));

String createInvoicesRequestToJson(CreateInvoicesRequest data) =>
    json.encode(data.toJson());

class CreateInvoicesRequest {
  String? parentOrderId;
  String? tableId;
  User? user;
  List<InvoiceOrderItem>? items;
  Charges? charges;
  Payment? payment;

  CreateInvoicesRequest({
    this.parentOrderId,
    this.tableId,
    this.user,
    this.items,
    this.charges,
    this.payment,
  });

  factory CreateInvoicesRequest.fromJson(Map<String, dynamic> json) =>
      CreateInvoicesRequest(
        parentOrderId: json["parentOrderId"],
        tableId: json["tableId"],
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        items: json["items"] == null
            ? []
            : List<InvoiceOrderItem>.from(
                json["items"]!.map((x) => InvoiceOrderItem.fromJson(x))),
        charges:
            json["charges"] == null ? null : Charges.fromJson(json["charges"]),
        payment:
            json["payment"] == null ? null : Payment.fromJson(json["payment"]),
      );

  Map<String, dynamic> toJson() => {
        "parentOrderId": parentOrderId,
        "tableId": tableId,
        "user": user?.toJson(),
        "items": items == null
            ? []
            : List<dynamic>.from(items!.map((x) => x.toJson())),
        "charges": charges?.toJson(),
        "payment": payment?.toJson(),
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
        subTotal: json["subTotal"],
        taxes: json["taxes"] == null
            ? []
            : List<Tax>.from(json["taxes"]!.map((x) => Tax.fromJson(x))),
        serviceCharge: json["serviceCharge"],
        tableCharge: json["tableCharge"],
        discount: json["discount"],
        grandTotal: json["grandTotal"]?.toDouble(),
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
  int? percentage;
  double? amount;

  Tax({
    this.name,
    this.percentage,
    this.amount,
  });

  factory Tax.fromJson(Map<String, dynamic> json) => Tax(
        name: json["name"],
        percentage: json["percentage"],
        amount: json["amount"]?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "percentage": percentage,
        "amount": amount,
      };
}

class InvoiceOrderItem {
  String? orderId;
  String? menuItemId;
  String? name;
  String? variantLabel;
  int? quantity;
  int? priceAtOrderTime;
  int? total;

  InvoiceOrderItem({
    this.orderId,
    this.menuItemId,
    this.name,
    this.variantLabel,
    this.quantity,
    this.priceAtOrderTime,
    this.total,
  });

  factory InvoiceOrderItem.fromJson(Map<String, dynamic> json) =>
      InvoiceOrderItem(
        orderId: json["orderId"],
        menuItemId: json["menuItemId"],
        name: json["name"],
        variantLabel: json["variantLabel"],
        quantity: json["quantity"],
        priceAtOrderTime: json["priceAtOrderTime"],
        total: json["total"],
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
  int? paidAmount;

  Payment({
    this.method,
    this.status,
    this.transactionId,
    this.paidAmount,
  });

  factory Payment.fromJson(Map<String, dynamic> json) => Payment(
        method: json["method"],
        status: json["status"],
        transactionId: json["transactionId"],
        paidAmount: json["paidAmount"],
      );

  Map<String, dynamic> toJson() => {
        "method": method,
        "status": status,
        "transactionId": transactionId,
        "paidAmount": paidAmount,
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
        // "userId": userId,
        "name": name,
        "mobile": mobile,
      };
}

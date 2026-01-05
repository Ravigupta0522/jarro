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
  Payment? payment;
  double? discount;

  CreateInvoicesRequest({
    this.parentOrderId,
    this.tableId,
    this.user,
    this.items,
    this.payment,
    this.discount,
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
        payment:
            json["payment"] == null ? null : Payment.fromJson(json["payment"]),
        discount: json["discount"]?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "parentOrderId": parentOrderId,
        "tableId": tableId,
        "user": user?.toJson(),
        "items": items == null
            ? []
            : List<dynamic>.from(items!.map((x) => x.toJson())),
        "payment": payment?.toJson(),
        "discount": discount,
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
  double? priceAtOrderTime;
  double? total;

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

class Payment {
  String? method;
  String? transactionId;

  Payment({
    this.method,
    this.transactionId,
  });

  factory Payment.fromJson(Map<String, dynamic> json) => Payment(
        method: json["method"],
        transactionId: json["transactionId"],
      );

  Map<String, dynamic> toJson() => {
        "method": method,
        "transactionId": transactionId,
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

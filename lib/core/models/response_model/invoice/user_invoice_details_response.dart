// To parse this JSON data, do
//
//     final userInvoiceDetailsResponse = userInvoiceDetailsResponseFromJson(jsonString);

import 'dart:convert';

import 'package:vfoods/core/models/response_model/restaurant/common_restaurent.dart';

UserInvoiceDetailsResponse userInvoiceDetailsResponseFromJson(String str) =>
    UserInvoiceDetailsResponse.fromJson(json.decode(str));

String userInvoiceDetailsResponseToJson(UserInvoiceDetailsResponse data) =>
    json.encode(data.toJson());

class UserInvoiceDetailsResponse {
  String? message;
  Data? data;

  UserInvoiceDetailsResponse({
    this.message,
    this.data,
  });

  factory UserInvoiceDetailsResponse.fromJson(Map<String, dynamic> json) =>
      UserInvoiceDetailsResponse(
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  String? invoiceId;
  String? orderId;
  DateTime? invoiceDate;
  Customer? customer;
  CommonRestaurant? restaurant;
  Table? table;
  List<Item>? items;
  Charges? charges;
  Payment? payment;

  Data({
    this.invoiceId,
    this.orderId,
    this.invoiceDate,
    this.customer,
    this.restaurant,
    this.table,
    this.items,
    this.charges,
    this.payment,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        invoiceId: json["invoiceId"],
        orderId: json["orderId"],
        invoiceDate: json["invoiceDate"] == null
            ? null
            : DateTime.parse(json["invoiceDate"]),
        customer: json["customer"] == null
            ? null
            : Customer.fromJson(json["customer"]),
        restaurant: json["restaurant"] == null
            ? null
            : CommonRestaurant.fromJson(json["restaurant"]),
        table: json["table"] == null ? null : Table.fromJson(json["table"]),
        items: json["items"] == null
            ? []
            : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
        charges:
            json["charges"] == null ? null : Charges.fromJson(json["charges"]),
        payment:
            json["payment"] == null ? null : Payment.fromJson(json["payment"]),
      );

  Map<String, dynamic> toJson() => {
        "invoiceId": invoiceId,
        "orderId": orderId,
        "invoiceDate": invoiceDate?.toIso8601String(),
        "customer": customer?.toJson(),
        "restaurant": restaurant?.toJson(),
        "table": table?.toJson(),
        "items": items == null
            ? []
            : List<dynamic>.from(items!.map((x) => x.toJson())),
        "charges": charges?.toJson(),
        "payment": payment?.toJson(),
      };
}

class Charges {
  num? subTotal;
  List<Tax>? taxes;
  num? serviceCharge;
  num? tableCharge;
  num? discount;
  num? grandTotal;

  Charges({
    this.subTotal,
    this.taxes,
    this.serviceCharge,
    this.tableCharge,
    this.discount,
    this.grandTotal,
  });

  factory Charges.fromJson(Map<String, dynamic> json) {
    // Parse appliedCharges and convert to taxes
    List<Tax>? parsedTaxes;
    num? parsedServiceCharge;

    if (json["appliedCharges"] != null) {
      parsedTaxes = [];
      for (var charge in json["appliedCharges"]) {
        // Convert percentage type charges to Tax objects
        if (charge["type"] == "percentage") {
          parsedTaxes.add(Tax(
            name: charge["name"],
            percentage: charge["value"],
            amount: charge["amount"],
            id: charge["_id"],
          ));
        }
        // Extract service charge
        else if (charge["type"] == "amount" &&
            charge["name"]?.toString().toLowerCase().contains("service") ==
                true) {
          parsedServiceCharge = charge["amount"];
        }
      }
    } else if (json["taxes"] != null) {
      parsedTaxes = List<Tax>.from(json["taxes"]!.map((x) => Tax.fromJson(x)));
    }

    return Charges(
      subTotal: json["subTotal"],
      taxes: parsedTaxes,
      serviceCharge: parsedServiceCharge ?? json["serviceCharge"],
      tableCharge: json["tableCharge"],
      discount: json["discount"],
      grandTotal: json["grandTotal"],
    );
  }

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

class Customer {
  String? name;
  String? mobile;

  Customer({
    this.name,
    this.mobile,
  });

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
        name: json["name"],
        mobile: json["mobile"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "mobile": mobile,
      };
}

class Item {
  String? menuItemId;
  String? name;
  String? description;
  List<String>? imageUrls;
  num? quantity;
  String? variantLabel;
  num? priceAtOrderTime;
  num? total;

  Item({
    this.menuItemId,
    this.name,
    this.description,
    this.imageUrls,
    this.quantity,
    this.variantLabel,
    this.priceAtOrderTime,
    this.total,
  });

  factory Item.fromJson(Map<String, dynamic> json) => Item(
        menuItemId: json["menuItemId"],
        name: json["name"],
        description: json["description"],
        imageUrls: json["imageUrls"] == null
            ? []
            : List<String>.from(json["imageUrls"]!.map((x) => x)),
        quantity: json["quantity"],
        variantLabel: json["variantLabel"],
        priceAtOrderTime: json["priceAtOrderTime"],
        total: json["total"],
      );

  Map<String, dynamic> toJson() => {
        "menuItemId": menuItemId,
        "name": name,
        "description": description,
        "imageUrls": imageUrls == null
            ? []
            : List<dynamic>.from(imageUrls!.map((x) => x)),
        "quantity": quantity,
        "variantLabel": variantLabel,
        "priceAtOrderTime": priceAtOrderTime,
        "total": total,
      };
}

class Payment {
  String? status;
  String? method;
  String? transactionId;
  dynamic paidAt;

  Payment({
    this.status,
    this.method,
    this.transactionId,
    this.paidAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) => Payment(
        status: json["status"],
        method: json["method"],
        transactionId: json["transactionId"],
        paidAt: json["paidAt"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "method": method,
        "transactionId": transactionId,
        "paidAt": paidAt,
      };
}

class Table {
  String? tableId;
  String? tableNumber;

  Table({
    this.tableId,
    this.tableNumber,
  });

  factory Table.fromJson(Map<String, dynamic> json) => Table(
        tableId: json["tableId"],
        tableNumber: json["tableNumber"],
      );

  Map<String, dynamic> toJson() => {
        "tableId": tableId,
        "tableNumber": tableNumber,
      };
}

// To parse this JSON data, do
//
//     final userInvoiceResponse = userInvoiceResponseFromJson(jsonString);

import 'package:vfoods/core/models/response_model/invoice/user_invoice_details_response.dart';

import 'dart:convert';

UserInvoicesResponse userInvoiceResponseFromJson(String str) =>
    UserInvoicesResponse.fromJson(json.decode(str));

String userInvoiceResponseToJson(UserInvoicesResponse data) =>
    json.encode(data.toJson());

class UserInvoicesResponse {
  String? message;
  List<InvoiceData>? data;
  Pagination? pagination;

  UserInvoicesResponse({
    this.message,
    this.data,
    this.pagination,
  });

  factory UserInvoicesResponse.fromJson(Map<String, dynamic> json) =>
      UserInvoicesResponse(
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<InvoiceData>.from(
                json["data"]!.map((x) => InvoiceData.fromJson(x))),
        pagination: json["pagination"] == null
            ? null
            : Pagination.fromJson(json["pagination"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
      };
}

class InvoiceData {
  String? invoiceId;
  String? orderId;
  DateTime? invoiceDate;
  String? customerName;
  String? customerMobile;
  String? restaurantName;
  String? restaurantAddress;
  String? restaurantLogo;
  String? tableNumber;
  List<Item>? items;
  Charges? charges;
  Payment? payment;
  num? totalAmount;

  InvoiceData({
    this.invoiceId,
    this.orderId,
    this.customerName,
    this.customerMobile,
    this.restaurantName,
    this.restaurantAddress,
    this.restaurantLogo,
    this.tableNumber,
    this.totalAmount,
    this.invoiceDate,
    this.items,
    this.charges,
    this.payment,
  });

  factory InvoiceData.fromJson(Map<String, dynamic> json) => InvoiceData(
        invoiceId: json["invoiceId"],
        orderId: json["orderId"],
        customerName: json["customerName"],
        customerMobile: json["customerMobile"],
        restaurantName: json["restaurantName"],
        restaurantAddress: json["restaurantAddress"],
        restaurantLogo: json["restaurantLogo"],
        tableNumber: json["tableNumber"],
        totalAmount: json["totalAmount"],
        invoiceDate: json["invoiceDate"] == null
            ? null
            : DateTime.parse(json["invoiceDate"]),
        items: json["items"] == null
            ? null
            : List<Item>.from(json["items"].map((x) => Item.fromJson(x))),
        charges:
            json["charges"] == null ? null : Charges.fromJson(json["charges"]),
        payment:
            json["payment"] == null ? null : Payment.fromJson(json["payment"]),
      );

  Map<String, dynamic> toJson() => {
        "invoiceId": invoiceId,
        "orderId": orderId,
        "customerName": customerName,
        "customerMobile": customerMobile,
        "restaurantName": restaurantName,
        "restaurantAddress": restaurantAddress,
        "restaurantLogo": restaurantLogo,
        "tableNumber": tableNumber,
        "totalAmount": totalAmount,
        "invoiceDate": invoiceDate?.toIso8601String(),
        "items": items?.map((x) => x.toJson()).toList(),
        "charges": charges?.toJson(),
        "payment": payment?.toJson(),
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

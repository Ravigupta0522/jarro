// To parse this JSON data, do
//
//     final whatsappInvoiceResponse = whatsappInvoiceResponseFromJson(jsonString);

import 'dart:convert';

WhatsappInvoiceResponse whatsappInvoiceResponseFromJson(String str) =>
    WhatsappInvoiceResponse.fromJson(json.decode(str));

String whatsappInvoiceResponseToJson(WhatsappInvoiceResponse data) =>
    json.encode(data.toJson());

class WhatsappInvoiceResponse {
  bool? success;
  String? message;
  WhatsappInvoiceData? data;

  WhatsappInvoiceResponse({
    this.success,
    this.message,
    this.data,
  });

  factory WhatsappInvoiceResponse.fromJson(Map<String, dynamic> json) =>
      WhatsappInvoiceResponse(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? null
            : WhatsappInvoiceData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class WhatsappInvoiceData {
  String? customerMobile;
  String? orderNumber;
  String? invoiceUrl;

  WhatsappInvoiceData({
    this.customerMobile,
    this.orderNumber,
    this.invoiceUrl,
  });

  factory WhatsappInvoiceData.fromJson(Map<String, dynamic> json) =>
      WhatsappInvoiceData(
        customerMobile: json["customerMobile"],
        orderNumber: json["orderNumber"],
        invoiceUrl: json["invoiceUrl"],
      );

  Map<String, dynamic> toJson() => {
        "customerMobile": customerMobile,
        "orderNumber": orderNumber,
        "invoiceUrl": invoiceUrl,
      };
}

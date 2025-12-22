// To parse this JSON data, do
//
//     final paymentGstResponse = paymentGstResponseFromJson(jsonString);

import 'dart:convert';

PaymentGstResponse paymentGstResponseFromJson(String str) =>
    PaymentGstResponse.fromJson(json.decode(str));

String paymentGstResponseToJson(PaymentGstResponse data) =>
    json.encode(data.toJson());

class PaymentGstResponse {
  String? message;
  GstUpiQrConfig? settings;

  PaymentGstResponse({
    this.message,
    this.settings,
  });

  factory PaymentGstResponse.fromJson(Map<String, dynamic> json) =>
      PaymentGstResponse(
        message: json["message"],
        settings: json["settings"] == null
            ? null
            : GstUpiQrConfig.fromJson(json["settings"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "settings": settings?.toJson(),
      };
}

class GstUpiQrConfig {
  String? id;
  String? restaurantId;
  int? v;
  int? cgstPercentage;
  DateTime? createdAt;
  String? gstNumber;
  int? sgstPercentage;
  DateTime? updatedAt;
  String? upiId;
  String? upiQrCodeUrl;
  String? logoUrl;

  GstUpiQrConfig({
    this.id,
    this.restaurantId,
    this.v,
    this.cgstPercentage,
    this.createdAt,
    this.gstNumber,
    this.sgstPercentage,
    this.updatedAt,
    this.upiId,
    this.upiQrCodeUrl,
    this.logoUrl,
  });

  factory GstUpiQrConfig.fromJson(Map<String, dynamic> json) => GstUpiQrConfig(
        id: json["_id"],
        restaurantId: json["restaurantId"],
        v: json["__v"],
        cgstPercentage: json["cgstPercentage"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        gstNumber: json["gstNumber"],
        sgstPercentage: json["sgstPercentage"],
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        upiId: json["upiId"],
        upiQrCodeUrl: json["upiQrCodeUrl"],
        logoUrl: json["logoUrl"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "restaurantId": restaurantId,
        "__v": v,
        "cgstPercentage": cgstPercentage,
        "createdAt": createdAt?.toIso8601String(),
        "gstNumber": gstNumber,
        "sgstPercentage": sgstPercentage,
        "updatedAt": updatedAt?.toIso8601String(),
        "upiId": upiId,
        "upiQrCodeUrl": upiQrCodeUrl,
        "logoUrl": logoUrl,
      };
}

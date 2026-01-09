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
  DateTime? createdAt;
  String? gstNumber;
  DateTime? updatedAt;
  String? upiId;
  String? upiQrCodeUrl;
  List<Charge>? charges;

  GstUpiQrConfig({
    this.id,
    this.restaurantId,
    this.v,
    this.createdAt,
    this.gstNumber,
    this.updatedAt,
    this.upiId,
    this.upiQrCodeUrl,
    this.charges,
  });

  factory GstUpiQrConfig.fromJson(Map<String, dynamic> json) => GstUpiQrConfig(
        id: json["_id"],
        restaurantId: json["restaurantId"],
        v: json["__v"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        gstNumber: json["gstNumber"],
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        upiId: json["upiId"],
        upiQrCodeUrl: json["upiQrCodeUrl"],
        charges: json["charges"] == null
            ? []
            : List<Charge>.from(
                json["charges"]!.map((x) => Charge.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "restaurantId": restaurantId,
        "__v": v,
        "createdAt": createdAt?.toIso8601String(),
        "gstNumber": gstNumber,
        "updatedAt": updatedAt?.toIso8601String(),
        "upiId": upiId,
        "upiQrCodeUrl": upiQrCodeUrl,
        "charges": charges == null
            ? []
            : List<dynamic>.from(charges!.map((x) => x.toJson())),
      };
}

class Charge {
  String? name;
  String? type;
  num? value;
  bool? isActive;

  Charge({
    this.name,
    this.type,
    this.value,
    this.isActive,
  });

  factory Charge.fromJson(Map<String, dynamic> json) => Charge(
        name: json["name"],
        type: json["type"],
        value: json["value"] is String
            ? num.tryParse(json["value"])
            : json["value"],
        isActive: json["isActive"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "type": type,
        "value": value,
        "isActive": isActive,
      };
}

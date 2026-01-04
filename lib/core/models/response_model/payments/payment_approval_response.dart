// To parse this JSON data, do
//
//     final paymentApprovalResponce = paymentApprovalResponceFromJson(jsonString);

import 'dart:convert';

PaymentApprovalResponce paymentApprovalResponceFromJson(String str) =>
    PaymentApprovalResponce.fromJson(json.decode(str));

String paymentApprovalResponceToJson(PaymentApprovalResponce data) =>
    json.encode(data.toJson());

class PaymentApprovalResponce {
  bool? success;
  String? message;
  Data? data;

  PaymentApprovalResponce({
    this.success,
    this.message,
    this.data,
  });

  factory PaymentApprovalResponce.fromJson(Map<String, dynamic> json) =>
      PaymentApprovalResponce(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  String? id;
  User? user;
  String? restaurantId;
  String? tableId;
  int? amount;
  String? screenshotUrl;
  String? comments;
  String? status;
  DateTime? verifiedAt;
  String? rejectionReason;
  dynamic invoiceId;
  DateTime? submittedAt;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  Data({
    this.id,
    this.user,
    this.restaurantId,
    this.tableId,
    this.amount,
    this.screenshotUrl,
    this.comments,
    this.status,
    this.verifiedAt,
    this.rejectionReason,
    this.invoiceId,
    this.submittedAt,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        id: json["_id"],
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        restaurantId: json["restaurantId"],
        tableId: json["tableId"],
        amount: json["amount"] == null
            ? null
            : (json["amount"] is int
                ? json["amount"]
                : (json["amount"] as num).toInt()),
        screenshotUrl: json["screenshotUrl"],
        comments: json["comments"],
        status: json["status"],
        verifiedAt: json["verifiedAt"] == null
            ? null
            : DateTime.parse(json["verifiedAt"]),
        rejectionReason: json["rejectionReason"],
        invoiceId: json["invoiceId"],
        submittedAt: json["submittedAt"] == null
            ? null
            : DateTime.parse(json["submittedAt"]),
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "user": user?.toJson(),
        "restaurantId": restaurantId,
        "tableId": tableId,
        "amount": amount,
        "screenshotUrl": screenshotUrl,
        "comments": comments,
        "status": status,
        "verifiedAt": verifiedAt?.toIso8601String(),
        "rejectionReason": rejectionReason,
        "invoiceId": invoiceId,
        "submittedAt": submittedAt?.toIso8601String(),
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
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

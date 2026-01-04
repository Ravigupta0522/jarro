// To parse this JSON data, do
//
//     final loginResponse = loginResponseFromJson(jsonString);

import 'dart:convert';

import 'package:vfoods/core/models/response_model/restaurant/common_restaurent.dart';

LoginResponse loginResponseFromJson(String str) =>
    LoginResponse.fromJson(json.decode(str));

String loginResponseToJson(LoginResponse data) => json.encode(data.toJson());

class LoginResponse {
  final String? token;
  final User? user;
  final Subscription? subscription;
  final CommonRestaurent? restaurant;
  final PaymentSettings? paymentSettings;

  LoginResponse({
    this.token,
    this.user,
    this.subscription,
    this.restaurant,
    this.paymentSettings,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
        token: json["token"],
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        subscription: json["subscription"] == null
            ? null
            : Subscription.fromJson(json["subscription"]),
        restaurant: json["restaurant"] == null
            ? null
            : CommonRestaurent.fromJson(json["restaurant"]),
        paymentSettings: json["paymentSettings"] == null
            ? null
            : PaymentSettings.fromJson(json["paymentSettings"]),
      );

  Map<String, dynamic> toJson() => {
        "token": token,
        "user": user?.toJson(),
        "subscription": subscription?.toJson(),
        "restaurant": restaurant?.toJson(),
        "paymentSettings": paymentSettings?.toJson(),
      };
}

class User {
  final String? id;
  final String? username;
  final String? email;
  final String? mobile;
  final String? role;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? restaurantId;

  User({
    this.id,
    this.username,
    this.email,
    this.mobile,
    this.role,
    this.createdAt,
    this.updatedAt,
    this.restaurantId,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["_id"],
        username: json["username"],
        email: json["email"],
        mobile: json["mobile"],
        role: json["role"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        restaurantId: json["restaurantId"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "username": username,
        "email": email,
        "mobile": mobile,
        "role": role,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "restaurantId": restaurantId,
      };
}

class Subscription {
  String? id;
  String? userId;
  String? type;
  DateTime? startDate;
  DateTime? endDate;
  String? status;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  Subscription({
    this.id,
    this.userId,
    this.type,
    this.startDate,
    this.endDate,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) => Subscription(
        id: json["_id"],
        userId: json["userId"],
        type: json["type"],
        startDate: json["startDate"] == null
            ? null
            : DateTime.parse(json["startDate"]),
        endDate:
            json["endDate"] == null ? null : DateTime.parse(json["endDate"]),
        status: json["status"],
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
        "userId": userId,
        "type": type,
        "startDate": startDate?.toIso8601String(),
        "endDate": endDate?.toIso8601String(),
        "status": status,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
      };
}

class PaymentSettings {
  String? upiId;
  String? gstNumber;
  List<Charge>? charges;

  PaymentSettings({
    this.upiId,
    this.gstNumber,
    this.charges,
  });

  factory PaymentSettings.fromJson(Map<String, dynamic> json) =>
      PaymentSettings(
        upiId: json["upiId"],
        gstNumber: json["gstNumber"],
        charges: json["charges"] == null
            ? []
            : List<Charge>.from(
                json["charges"]!.map((x) => Charge.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "upiId": upiId,
        "gstNumber": gstNumber,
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
        value: json["value"],
        isActive: json["isActive"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "type": type,
        "value": value,
        "isActive": isActive,
      };
}

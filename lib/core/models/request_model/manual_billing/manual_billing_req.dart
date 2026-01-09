// To parse this JSON data, do
//
//     final manualBillingRequest = manualBillingRequestFromJson(jsonString);

import 'dart:convert';

import 'package:vfoods/core/models/request_model/users/place_order_request.dart';

ManualBillingRequest manualBillingRequestFromJson(String str) =>
    ManualBillingRequest.fromJson(json.decode(str));

String manualBillingRequestToJson(ManualBillingRequest data) =>
    json.encode(data.toJson());

class ManualBillingRequest {
  UserInfo? user;
  String? restaurantId;
  String? tableId;
  List<Item>? items;
  double? discount;
  String? discountType;
  String? paymentMethod;
  List<AppliedCharge>? appliedCharges;

  ManualBillingRequest({
    this.user,
    this.restaurantId,
    this.tableId,
    this.items,
    this.discount,
    this.discountType,
    this.paymentMethod,
    this.appliedCharges,
  });

  factory ManualBillingRequest.fromJson(Map<String, dynamic> json) =>
      ManualBillingRequest(
        user: json["user"] == null ? null : UserInfo.fromJson(json["user"]),
        restaurantId: json["restaurantId"],
        tableId: json["tableId"],
        items: json["items"] == null
            ? []
            : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
        discount: json["discount"]?.toDouble(),
        discountType: json["discountType"],
        paymentMethod: json["paymentMethod"],
        appliedCharges: json["appliedCharges"] == null
            ? []
            : List<AppliedCharge>.from(
                json["appliedCharges"]!.map((x) => AppliedCharge.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "user": user?.toJson(),
        "restaurantId": restaurantId,
        "tableId": tableId,
        "items": items == null
            ? []
            : List<dynamic>.from(items!.map((x) => x.toJson())),
        "discount": discount,
        "discountType": discountType,
        "paymentMethod": paymentMethod,
        "appliedCharges": appliedCharges == null
            ? []
            : List<dynamic>.from(appliedCharges!.map((x) => x.toJson())),
      };
}

class AppliedCharge {
  String? name;
  String? type;
  num? value;
  bool? isActive;

  AppliedCharge({
    this.name,
    this.type,
    this.value,
    this.isActive,
  });

  factory AppliedCharge.fromJson(Map<String, dynamic> json) => AppliedCharge(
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

class Item {
  String? menuItemId;
  int? quantity;
  String? variantLabel;

  Item({
    this.menuItemId,
    this.quantity,
    this.variantLabel,
  });

  factory Item.fromJson(Map<String, dynamic> json) => Item(
        menuItemId: json["menuItemId"],
        quantity: json["quantity"],
        variantLabel: json["variantLabel"],
      );

  Map<String, dynamic> toJson() => {
        "menuItemId": menuItemId,
        "quantity": quantity,
        "variantLabel": variantLabel,
      };
}

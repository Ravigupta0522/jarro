// To parse this JSON data, do
//
//     final userFeedbackRequest = userFeedbackRequestFromJson(jsonString);

import 'dart:convert';

import 'package:vfoods/core/models/request_model/users/place_order_request.dart';

UserFeedbackRequest userFeedbackRequestFromJson(String str) =>
    UserFeedbackRequest.fromJson(json.decode(str));

String userFeedbackRequestToJson(UserFeedbackRequest data) =>
    json.encode(data.toJson());

class UserFeedbackRequest {
  UserInfo? user;
  String? restaurantId;
  String? orderId;
  int? foodQuality;
  int? foodTaste;
  int? serviceQuality;
  int? cleanliness;
  int? valueForMoney;
  int? deliverySpeed;
  int? overallRating;
  String? featureRequest;
  String? comments;

  UserFeedbackRequest({
    this.user,
    this.restaurantId,
    this.orderId,
    this.foodQuality,
    this.foodTaste,
    this.serviceQuality,
    this.cleanliness,
    this.valueForMoney,
    this.deliverySpeed,
    this.overallRating,
    this.featureRequest,
    this.comments,
  });

  factory UserFeedbackRequest.fromJson(Map<String, dynamic> json) =>
      UserFeedbackRequest(
        user: json["user"] == null ? null : UserInfo.fromJson(json["user"]),
        restaurantId: json["restaurantId"],
        orderId: json["orderId"],
        foodQuality: json["foodQuality"],
        foodTaste: json["foodTaste"],
        serviceQuality: json["serviceQuality"],
        cleanliness: json["cleanliness"],
        valueForMoney: json["valueForMoney"],
        deliverySpeed: json["deliverySpeed"],
        overallRating: json["overallRating"],
        featureRequest: json["featureRequest"],
        comments: json["comments"],
      );

  Map<String, dynamic> toJson() => {
        "user": user?.toJson(),
        "restaurantId": restaurantId,
        "orderId": orderId,
        "foodQuality": foodQuality,
        "foodTaste": foodTaste,
        "serviceQuality": serviceQuality,
        "cleanliness": cleanliness,
        "valueForMoney": valueForMoney,
        "deliverySpeed": deliverySpeed,
        "overallRating": overallRating,
        "featureRequest": featureRequest,
        "comments": comments,
      };
}

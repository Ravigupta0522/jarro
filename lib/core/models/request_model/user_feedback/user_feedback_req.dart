// To parse this JSON data, do
//
//     final userFeedbackRequest = userFeedbackRequestFromJson(jsonString);

import 'dart:convert';

UserFeedbackRequest userFeedbackRequestFromJson(String str) =>
    UserFeedbackRequest.fromJson(json.decode(str));

String userFeedbackRequestToJson(UserFeedbackRequest data) =>
    json.encode(data.toJson());

class UserFeedbackRequest {
  User? user;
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
        user: json["user"] == null ? null : User.fromJson(json["user"]),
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

class User {
  String? mobile;
  String? name;

  User({
    this.mobile,
    this.name,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        mobile: json["mobile"],
        name: json["name"],
      );

  Map<String, dynamic> toJson() => {
        "mobile": mobile,
        "name": name,
      };
}

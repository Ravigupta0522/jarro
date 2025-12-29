// To parse this JSON data, do
//
//     final userFeedbackResponse = userFeedbackResponseFromJson(jsonString);

import 'dart:convert';

UserFeedbackResponse userFeedbackResponseFromJson(String str) =>
    UserFeedbackResponse.fromJson(json.decode(str));

String userFeedbackResponseToJson(UserFeedbackResponse data) =>
    json.encode(data.toJson());

class UserFeedbackResponse {
  bool? success;
  String? message;
  Data? data;

  UserFeedbackResponse({
    this.success,
    this.message,
    this.data,
  });

  factory UserFeedbackResponse.fromJson(Map<String, dynamic> json) =>
      UserFeedbackResponse(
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
  User? user;
  String? restaurantId;
  String? orderId;
  Ratings? ratings;
  int? overallRating;
  String? featureRequest;
  String? comments;
  String? id;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  Data({
    this.user,
    this.restaurantId,
    this.orderId,
    this.ratings,
    this.overallRating,
    this.featureRequest,
    this.comments,
    this.id,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        restaurantId: json["restaurantId"],
        orderId: json["orderId"],
        ratings:
            json["ratings"] == null ? null : Ratings.fromJson(json["ratings"]),
        overallRating: json["overallRating"],
        featureRequest: json["featureRequest"],
        comments: json["comments"],
        id: json["_id"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
      );

  Map<String, dynamic> toJson() => {
        "user": user?.toJson(),
        "restaurantId": restaurantId,
        "orderId": orderId,
        "ratings": ratings?.toJson(),
        "overallRating": overallRating,
        "featureRequest": featureRequest,
        "comments": comments,
        "_id": id,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
      };
}

class Ratings {
  int? foodQuality;
  int? foodTaste;
  int? serviceQuality;
  int? cleanliness;
  int? valueForMoney;
  int? deliverySpeed;

  Ratings({
    this.foodQuality,
    this.foodTaste,
    this.serviceQuality,
    this.cleanliness,
    this.valueForMoney,
    this.deliverySpeed,
  });

  factory Ratings.fromJson(Map<String, dynamic> json) => Ratings(
        foodQuality: json["foodQuality"],
        foodTaste: json["foodTaste"],
        serviceQuality: json["serviceQuality"],
        cleanliness: json["cleanliness"],
        valueForMoney: json["valueForMoney"],
        deliverySpeed: json["deliverySpeed"],
      );

  Map<String, dynamic> toJson() => {
        "foodQuality": foodQuality,
        "foodTaste": foodTaste,
        "serviceQuality": serviceQuality,
        "cleanliness": cleanliness,
        "valueForMoney": valueForMoney,
        "deliverySpeed": deliverySpeed,
      };
}

class User {
  dynamic userId;
  String? name;
  String? mobile;

  User({
    this.userId,
    this.name,
    this.mobile,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        userId: json["userId"],
        name: json["name"],
        mobile: json["mobile"],
      );

  Map<String, dynamic> toJson() => {
        "userId": userId,
        "name": name,
        "mobile": mobile,
      };
}

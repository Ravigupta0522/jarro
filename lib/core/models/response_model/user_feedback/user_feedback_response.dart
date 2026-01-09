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
  List<Feedback>? feedbacks;
  Stats? stats;
  Pagination? pagination;

  Data({
    this.feedbacks,
    this.stats,
    this.pagination,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        feedbacks: json["feedbacks"] == null
            ? []
            : List<Feedback>.from(
                json["feedbacks"]!.map((x) => Feedback.fromJson(x))),
        stats: json["stats"] == null ? null : Stats.fromJson(json["stats"]),
        pagination: json["pagination"] == null
            ? null
            : Pagination.fromJson(json["pagination"]),
      );

  Map<String, dynamic> toJson() => {
        "feedbacks": feedbacks == null
            ? []
            : List<dynamic>.from(feedbacks!.map((x) => x.toJson())),
        "stats": stats?.toJson(),
        "pagination": pagination?.toJson(),
      };
}

class Feedback {
  String? id;
  User? user;
  String? restaurantId;
  String? orderId;
  Ratings? ratings;
  int? overallRating;
  String? featureRequest;
  String? comments;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  Feedback({
    this.id,
    this.user,
    this.restaurantId,
    this.orderId,
    this.ratings,
    this.overallRating,
    this.featureRequest,
    this.comments,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory Feedback.fromJson(Map<String, dynamic> json) => Feedback(
        id: json["_id"],
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        restaurantId: json["restaurantId"],
        orderId: json["orderId"],
        ratings:
            json["ratings"] == null ? null : Ratings.fromJson(json["ratings"]),
        overallRating: json["overallRating"],
        featureRequest: json["featureRequest"],
        comments: json["comments"],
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
        "orderId": orderId,
        "ratings": ratings?.toJson(),
        "overallRating": overallRating,
        "featureRequest": featureRequest,
        "comments": comments,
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
        foodQuality: _toInt(json["foodQuality"]),
        foodTaste: _toInt(json["foodTaste"]),
        serviceQuality: _toInt(json["serviceQuality"]),
        cleanliness: _toInt(json["cleanliness"]),
        valueForMoney: _toInt(json["valueForMoney"]),
        deliverySpeed: _toInt(json["deliverySpeed"]),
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
        page: _toInt(json["page"]),
        limit: _toInt(json["limit"]),
        totalPages: _toInt(json["totalPages"]),
        totalCount: _toInt(json["totalCount"]),
      );

  Map<String, dynamic> toJson() => {
        "page": page,
        "limit": limit,
        "totalPages": totalPages,
        "totalCount": totalCount,
      };
}

class Stats {
  dynamic id;
  double? avgFoodQuality;
  double? avgFoodTaste;
  double? avgServiceQuality;
  double? avgCleanliness;
  double? avgValueForMoney;
  double? avgDeliverySpeed;
  double? avgOverallRating;
  int? totalFeedbacks;

  Stats({
    this.id,
    this.avgFoodQuality,
    this.avgFoodTaste,
    this.avgServiceQuality,
    this.avgCleanliness,
    this.avgValueForMoney,
    this.avgDeliverySpeed,
    this.avgOverallRating,
    this.totalFeedbacks,
  });

  factory Stats.fromJson(Map<String, dynamic> json) => Stats(
        id: json["_id"],
        avgFoodQuality: _toDouble(json["avgFoodQuality"]),
        avgFoodTaste: _toDouble(json["avgFoodTaste"]),
        avgServiceQuality: _toDouble(json["avgServiceQuality"]),
        avgCleanliness: _toDouble(json["avgCleanliness"]),
        avgValueForMoney: _toDouble(json["avgValueForMoney"]),
        avgDeliverySpeed: _toDouble(json["avgDeliverySpeed"]),
        avgOverallRating: _toDouble(json["avgOverallRating"]),
        totalFeedbacks: _toInt(json["totalFeedbacks"]),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "avgFoodQuality": avgFoodQuality,
        "avgFoodTaste": avgFoodTaste,
        "avgServiceQuality": avgServiceQuality,
        "avgCleanliness": avgCleanliness,
        "avgValueForMoney": avgValueForMoney,
        "avgDeliverySpeed": avgDeliverySpeed,
        "avgOverallRating": avgOverallRating,
        "totalFeedbacks": totalFeedbacks,
      };
}

// Helper functions for safe type conversion
int? _toInt(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

double? _toDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

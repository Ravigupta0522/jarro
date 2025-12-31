// To parse this JSON data, do
//
//     final userFeedbackResponse = userFeedbackResponseFromJson(jsonString);

import 'dart:convert';

UserFeedbackResponse userFeedbackResponseFromJson(String str) =>
    UserFeedbackResponse.fromJson(json.decode(str));

String userFeedbackResponseToJson(UserFeedbackResponse data) =>
    json.encode(data.toJson());

class UserFeedbackResponse {
  bool success;
  String message;
  Data data;

  UserFeedbackResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory UserFeedbackResponse.fromJson(Map<String, dynamic> json) =>
      UserFeedbackResponse(
        success: json["success"],
        message: json["message"],
        data: Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data.toJson(),
      };
}

class Data {
  List<Feedback> feedbacks;
  Stats stats;
  Pagination pagination;

  Data({
    required this.feedbacks,
    required this.stats,
    required this.pagination,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        feedbacks: List<Feedback>.from(
            json["feedbacks"].map((x) => Feedback.fromJson(x))),
        stats: Stats.fromJson(json["stats"]),
        pagination: Pagination.fromJson(json["pagination"]),
      );

  Map<String, dynamic> toJson() => {
        "feedbacks": List<dynamic>.from(feedbacks.map((x) => x.toJson())),
        "stats": stats.toJson(),
        "pagination": pagination.toJson(),
      };
}

class Feedback {
  String id;
  User user;
  RestaurantId restaurantId;
  String orderId;
  Ratings ratings;
  int overallRating;
  String featureRequest;
  String comments;
  DateTime createdAt;
  DateTime updatedAt;
  int v;

  Feedback({
    required this.id,
    required this.user,
    required this.restaurantId,
    required this.orderId,
    required this.ratings,
    required this.overallRating,
    required this.featureRequest,
    required this.comments,
    required this.createdAt,
    required this.updatedAt,
    required this.v,
  });

  factory Feedback.fromJson(Map<String, dynamic> json) => Feedback(
        id: json["_id"],
        user: User.fromJson(json["user"]),
        restaurantId: restaurantIdValues.map[json["restaurantId"]]!,
        orderId: json["orderId"],
        ratings: Ratings.fromJson(json["ratings"]),
        overallRating: json["overallRating"],
        featureRequest: json["featureRequest"],
        comments: json["comments"],
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
        v: json["__v"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "user": user.toJson(),
        "restaurantId": restaurantIdValues.reverse[restaurantId],
        "orderId": orderId,
        "ratings": ratings.toJson(),
        "overallRating": overallRating,
        "featureRequest": featureRequest,
        "comments": comments,
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "__v": v,
      };
}

class Ratings {
  int foodQuality;
  int foodTaste;
  int serviceQuality;
  int cleanliness;
  int valueForMoney;
  int deliverySpeed;

  Ratings({
    required this.foodQuality,
    required this.foodTaste,
    required this.serviceQuality,
    required this.cleanliness,
    required this.valueForMoney,
    required this.deliverySpeed,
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

enum RestaurantId { THE_67_CCD3_CE0_ECD779_AF0229_BE9 }

final restaurantIdValues = EnumValues({
  "67ccd3ce0ecd779af0229be9": RestaurantId.THE_67_CCD3_CE0_ECD779_AF0229_BE9
});

class User {
  dynamic userId;
  String name;
  String mobile;

  User({
    required this.userId,
    required this.name,
    required this.mobile,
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
  int page;
  int limit;
  int totalPages;
  int totalCount;

  Pagination({
    required this.page,
    required this.limit,
    required this.totalPages,
    required this.totalCount,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        page: json["page"],
        limit: json["limit"],
        totalPages: json["totalPages"],
        totalCount: json["totalCount"],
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
  double avgFoodQuality;
  double avgFoodTaste;
  double avgServiceQuality;
  double avgCleanliness;
  double avgValueForMoney;
  double avgDeliverySpeed;
  double avgOverallRating;
  int totalFeedbacks;

  Stats({
    required this.id,
    required this.avgFoodQuality,
    required this.avgFoodTaste,
    required this.avgServiceQuality,
    required this.avgCleanliness,
    required this.avgValueForMoney,
    required this.avgDeliverySpeed,
    required this.avgOverallRating,
    required this.totalFeedbacks,
  });

  factory Stats.fromJson(Map<String, dynamic> json) => Stats(
        id: json["_id"],
        avgFoodQuality: json["avgFoodQuality"]?.toDouble(),
        avgFoodTaste: json["avgFoodTaste"]?.toDouble(),
        avgServiceQuality: json["avgServiceQuality"]?.toDouble(),
        avgCleanliness: json["avgCleanliness"]?.toDouble(),
        avgValueForMoney: json["avgValueForMoney"]?.toDouble(),
        avgDeliverySpeed: json["avgDeliverySpeed"]?.toDouble(),
        avgOverallRating: json["avgOverallRating"]?.toDouble(),
        totalFeedbacks: json["totalFeedbacks"],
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

class EnumValues<T> {
  Map<String, T> map;
  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));
    return reverseMap;
  }
}

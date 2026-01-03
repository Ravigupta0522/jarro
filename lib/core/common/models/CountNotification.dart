// To parse this JSON data, do
//
//     final countNotification = countNotificationFromJson(jsonString);

import 'dart:convert';

CountNotification countNotificationFromJson(String str) =>
    CountNotification.fromJson(json.decode(str));

String countNotificationToJson(CountNotification data) =>
    json.encode(data.toJson());

class CountNotification {
  bool? success;
  String? message;
  Data? data;

  CountNotification({
    this.success,
    this.message,
    this.data,
  });

  factory CountNotification.fromJson(Map<String, dynamic> json) =>
      CountNotification(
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
  int? unreadCount;
  String? mobileNumber;

  Data({
    this.unreadCount,
    this.mobileNumber,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        unreadCount: json["unreadCount"],
        mobileNumber: json["mobileNumber"],
      );

  Map<String, dynamic> toJson() => {
        "unreadCount": unreadCount,
        "mobileNumber": mobileNumber,
      };
}

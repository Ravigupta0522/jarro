// To parse this JSON data, do
//
//     final countNotification = countNotificationFromJson(jsonString);

import 'dart:convert';

CountNotificationResponce countNotificationFromJson(String str) =>
    CountNotificationResponce.fromJson(json.decode(str));

String countNotificationToJson(CountNotificationResponce data) =>
    json.encode(data.toJson());

class CountNotificationResponce {
  bool? success;
  String? message;
  Data? data;

  CountNotificationResponce({
    this.success,
    this.message,
    this.data,
  });

  factory CountNotificationResponce.fromJson(Map<String, dynamic> json) =>
      CountNotificationResponce(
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

// To parse this JSON data, do
//
//     final notificationHistory = notificationHistoryFromJson(jsonString);

import 'dart:convert';

NotificationHistory notificationHistoryFromJson(String str) =>
    NotificationHistory.fromJson(json.decode(str));

String notificationHistoryToJson(NotificationHistory data) =>
    json.encode(data.toJson());

class NotificationHistory {
  bool? success;
  String? message;
  List<NotificationItem>? data;

  NotificationHistory({
    this.success,
    this.message,
    this.data,
  });

  factory NotificationHistory.fromJson(Map<String, dynamic> json) =>
      NotificationHistory(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<NotificationItem>.from(
                json["data"]!.map((x) => NotificationItem.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class NotificationItem {
  String? id;
  String? mobileNumber;
  String? title;
  String? body;
  String? type;
  bool? isRead;
  DateTime? createdAt;
  DateTime? updatedAt;

  NotificationItem({
    this.id,
    this.mobileNumber,
    this.title,
    this.body,
    this.type,
    this.isRead,
    this.createdAt,
    this.updatedAt,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) =>
      NotificationItem(
        id: json["_id"],
        mobileNumber: json["mobileNumber"],
        title: json["title"],
        body: json["body"],
        type: json["type"],
        isRead: json["isRead"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "mobileNumber": mobileNumber,
        "title": title,
        "body": body,
        "type": type,
        "isRead": isRead,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
      };
}

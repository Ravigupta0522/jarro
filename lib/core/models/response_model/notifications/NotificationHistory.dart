// To parse this JSON data, do
//
//     final notificationHistory = notificationHistoryFromJson(jsonString);

import 'dart:convert';

NotificationHistoryResponce notificationHistoryFromJson(String str) =>
    NotificationHistoryResponce.fromJson(json.decode(str));

String notificationHistoryToJson(NotificationHistoryResponce data) =>
    json.encode(data.toJson());

class NotificationHistoryResponce {
  bool? success;
  String? message;
  List<NotificationItem>? data;
  Pagination? pagination;

  NotificationHistoryResponce({
    this.success,
    this.message,
    this.data,
    this.pagination,
  });

  factory NotificationHistoryResponce.fromJson(Map<String, dynamic> json) =>
      NotificationHistoryResponce(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? null
            : List<NotificationItem>.from(
                json["data"].map((x) => NotificationItem.fromJson(x))),
        pagination: json["pagination"] == null
            ? null
            : Pagination.fromJson(json["pagination"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null
            ? null
            : List<dynamic>.from(data!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
      };
}

class Pagination {
  int? page;
  int? limit;
  int? totalPages;
  int? totalNotifications; // Changed from totalCount to match API
  int? unreadCount;

  Pagination({
    this.page,
    this.limit,
    this.totalPages,
    this.totalNotifications,
    this.unreadCount,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        page: json["page"],
        limit: json["limit"],
        totalPages: json["totalPages"],
        totalNotifications: json["totalNotifications"], // Match API field
        unreadCount: json["unreadCount"],
      );

  Map<String, dynamic> toJson() => {
        "page": page,
        "limit": limit,
        "totalPages": totalPages,
        "totalNotifications": totalNotifications,
        "unreadCount": unreadCount,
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

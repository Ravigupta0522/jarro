// To parse this JSON data, do
//
//     final orderCountResponse = orderCountResponseFromJson(jsonString);

import 'dart:convert';

OrderCountResponse orderCountResponseFromJson(String str) =>
    OrderCountResponse.fromJson(json.decode(str));

String orderCountResponseToJson(OrderCountResponse data) =>
    json.encode(data.toJson());

class OrderCountResponse {
  String? restaurantId;
  Counts? counts;

  OrderCountResponse({
    this.restaurantId,
    this.counts,
  });

  factory OrderCountResponse.fromJson(Map<String, dynamic> json) =>
      OrderCountResponse(
        restaurantId: json["restaurantId"],
        counts: json["counts"] == null ? null : Counts.fromJson(json["counts"]),
      );

  Map<String, dynamic> toJson() => {
        "restaurantId": restaurantId,
        "counts": counts?.toJson(),
      };
}

class Counts {
  int? pending;
  int? preparing;
  int? ready;
  int? delivered;
  int? cancelled;
  int? completed;

  Counts({
    this.pending,
    this.preparing,
    this.ready,
    this.delivered,
    this.cancelled,
    this.completed,
  });

  factory Counts.fromJson(Map<String, dynamic> json) => Counts(
        pending: json["pending"],
        preparing: json["preparing"],
        ready: json["ready"],
        delivered: json["delivered"],
        cancelled: json["cancelled"],
        completed: json["completed"],
      );

  Map<String, dynamic> toJson() => {
        "pending": pending,
        "preparing": preparing,
        "ready": ready,
        "delivered": delivered,
        "cancelled": cancelled,
        "completed": completed,
      };
}

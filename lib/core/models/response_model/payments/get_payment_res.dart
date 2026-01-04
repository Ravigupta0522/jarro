import 'dart:convert';

GetPaymentResponse getPaymentResponseFromJson(String str) =>
    GetPaymentResponse.fromJson(json.decode(str));

String getPaymentResponseToJson(GetPaymentResponse data) =>
    json.encode(data.toJson());

class GetPaymentResponse {
  bool? success;
  String? message;
  PaymentData? data;

  GetPaymentResponse({
    this.success,
    this.message,
    this.data,
  });

  factory GetPaymentResponse.fromJson(Map<String, dynamic> json) =>
      GetPaymentResponse(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : PaymentData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class PaymentData {
  List<PaymentSubmission>? submissions;
  PaymentPagination? pagination;

  PaymentData({
    this.submissions,
    this.pagination,
  });

  factory PaymentData.fromJson(Map<String, dynamic> json) => PaymentData(
        submissions: json["submissions"] == null
            ? []
            : List<PaymentSubmission>.from(
                json["submissions"]!.map((x) => PaymentSubmission.fromJson(x))),
        pagination: json["pagination"] == null
            ? null
            : PaymentPagination.fromJson(json["pagination"]),
      );

  Map<String, dynamic> toJson() => {
        "submissions": submissions == null
            ? []
            : List<dynamic>.from(submissions!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
      };
}

class PaymentPagination {
  int? page;
  int? limit;
  int? totalPages;
  int? totalCount;

  PaymentPagination({
    this.page,
    this.limit,
    this.totalPages,
    this.totalCount,
  });

  factory PaymentPagination.fromJson(Map<String, dynamic> json) =>
      PaymentPagination(
        page: json["page"] == null
            ? null
            : (json["page"] is int
                ? json["page"]
                : (json["page"] as num).toInt()),
        limit: json["limit"] == null
            ? null
            : (json["limit"] is int
                ? json["limit"]
                : (json["limit"] as num).toInt()),
        totalPages: json["totalPages"] == null
            ? null
            : (json["totalPages"] is int
                ? json["totalPages"]
                : (json["totalPages"] as num).toInt()),
        totalCount: json["totalCount"] == null
            ? null
            : (json["totalCount"] is int
                ? json["totalCount"]
                : (json["totalCount"] as num).toInt()),
      );

  Map<String, dynamic> toJson() => {
        "page": page,
        "limit": limit,
        "totalPages": totalPages,
        "totalCount": totalCount,
      };
}

class PaymentSubmission {
  String? id;
  PaymentUser? user;
  String? restaurantId;
  PaymentTableId? tableId;
  int? amount;
  String? screenshotUrl;
  String? comments;
  String? status;
  dynamic verifiedAt;
  dynamic verifiedBy;
  String? rejectionReason;
  dynamic invoiceId;
  DateTime? submittedAt;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  PaymentSubmission({
    this.id,
    this.user,
    this.restaurantId,
    this.tableId,
    this.amount,
    this.screenshotUrl,
    this.comments,
    this.status,
    this.verifiedAt,
    this.verifiedBy,
    this.rejectionReason,
    this.invoiceId,
    this.submittedAt,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory PaymentSubmission.fromJson(Map<String, dynamic> json) =>
      PaymentSubmission(
        id: json["_id"],
        user: json["user"] == null ? null : PaymentUser.fromJson(json["user"]),
        restaurantId: json["restaurantId"],
        tableId: json["tableId"] == null
            ? null
            : PaymentTableId.fromJson(json["tableId"]),
        amount: json["amount"] == null
            ? null
            : (json["amount"] is int
                ? json["amount"]
                : (json["amount"] as num).toInt()),
        screenshotUrl: json["screenshotUrl"],
        comments: json["comments"],
        status: json["status"],
        verifiedAt: json["verifiedAt"],
        verifiedBy: json["verifiedBy"],
        rejectionReason: json["rejectionReason"],
        invoiceId: json["invoiceId"],
        submittedAt: json["submittedAt"] == null
            ? null
            : DateTime.parse(json["submittedAt"]),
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
        "tableId": tableId?.toJson(),
        "amount": amount,
        "screenshotUrl": screenshotUrl,
        "comments": comments,
        "status": status,
        "verifiedAt": verifiedAt,
        "verifiedBy": verifiedBy,
        "rejectionReason": rejectionReason,
        "invoiceId": invoiceId,
        "submittedAt": submittedAt?.toIso8601String(),
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
      };
}

class PaymentTableId {
  String? id;
  String? tableNumber;

  PaymentTableId({
    this.id,
    this.tableNumber,
  });

  factory PaymentTableId.fromJson(Map<String, dynamic> json) => PaymentTableId(
        id: json["_id"],
        tableNumber: json["tableNumber"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "tableNumber": tableNumber,
      };
}

class PaymentUser {
  String? name;
  String? mobile;

  PaymentUser({
    this.name,
    this.mobile,
  });

  factory PaymentUser.fromJson(Map<String, dynamic> json) => PaymentUser(
        name: json["name"],
        mobile: json["mobile"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "mobile": mobile,
      };
}

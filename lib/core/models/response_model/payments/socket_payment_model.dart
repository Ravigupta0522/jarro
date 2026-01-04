/// Model for 'new_payment_submission' event (Target: Restaurant)
class NewPaymentSubmissionSocketModel {
  final String? submissionId;
  final String? userName;
  final String? userMobile;
  final String? tableId;
  final String? tableName;
  final String? amount;
  final String? message;
  final String? screenshotUrl;
  final String? comments;

  NewPaymentSubmissionSocketModel({
    this.submissionId,
    this.userName,
    this.userMobile,
    this.tableId,
    this.tableName,
    this.amount,
    this.message,
    this.screenshotUrl,
    this.comments,
  });

  factory NewPaymentSubmissionSocketModel.fromJson(Map<String, dynamic> json) =>
      NewPaymentSubmissionSocketModel(
        submissionId: json["submissionId"],
        userName: json["userName"],
        userMobile: json["userMobile"],
        tableId: json["tableId"],
        tableName: json["tableName"],
        amount: json["amount"],
        message: json["message"],
        screenshotUrl: json["screenshotUrl"],
        comments: json["comments"],
      );

  Map<String, dynamic> toJson() => {
        "submissionId": submissionId,
        "userName": userName,
        "userMobile": userMobile,
        "tableId": tableId,
        "tableName": tableName,
        "amount": amount,
        "message": message,
        "screenshotUrl": screenshotUrl,
        "comments": comments,
      };
}

/// Model for 'payment_status_updated' event (Target: User)
class PaymentStatusUpdatedSocketModel {
  final String? submissionId;
  final String? status;
  final String? message;
  final String? rejectionReason;
  final DateTime? verifiedAt;

  PaymentStatusUpdatedSocketModel({
    this.submissionId,
    this.status,
    this.message,
    this.rejectionReason,
    this.verifiedAt,
  });

  factory PaymentStatusUpdatedSocketModel.fromJson(Map<String, dynamic> json) =>
      PaymentStatusUpdatedSocketModel(
        submissionId: json["submissionId"],
        status: json["status"],
        message: json["message"],
        rejectionReason: json["rejectionReason"],
        verifiedAt: json["verifiedAt"] == null
            ? null
            : DateTime.parse(json["verifiedAt"]),
      );

  Map<String, dynamic> toJson() => {
        "submissionId": submissionId,
        "status": status,
        "message": message,
        "rejectionReason": rejectionReason,
        "verifiedAt": verifiedAt?.toIso8601String(),
      };
}

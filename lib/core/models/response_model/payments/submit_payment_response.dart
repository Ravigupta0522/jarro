import 'dart:convert';

SubmitPaymentResponse submitPaymentResponseFromJson(String str) =>
    SubmitPaymentResponse.fromJson(json.decode(str));

String submitPaymentResponseToJson(SubmitPaymentResponse data) =>
    json.encode(data.toJson());

class SubmitPaymentResponse {
  bool? success;
  String? message;
  SubmitPaymentData? data;

  SubmitPaymentResponse({
    this.success,
    this.message,
    this.data,
  });

  factory SubmitPaymentResponse.fromJson(Map<String, dynamic> json) =>
      SubmitPaymentResponse(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? null
            : SubmitPaymentData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class SubmitPaymentData {
  String? submissionId;
  String? status;
  DateTime? submittedAt;

  SubmitPaymentData({
    this.submissionId,
    this.status,
    this.submittedAt,
  });

  factory SubmitPaymentData.fromJson(Map<String, dynamic> json) =>
      SubmitPaymentData(
        submissionId: json["submissionId"],
        status: json["status"],
        submittedAt: json["submittedAt"] == null
            ? null
            : DateTime.parse(json["submittedAt"]),
      );

  Map<String, dynamic> toJson() => {
        "submissionId": submissionId,
        "status": status,
        "submittedAt": submittedAt?.toIso8601String(),
      };
}

import 'dart:convert';

PaymentStats paymentStatsFromJson(String str) =>
    PaymentStats.fromJson(json.decode(str));

String paymentStatsToJson(PaymentStats data) => json.encode(data.toJson());

class PaymentStats {
  bool? success;
  String? message;
  PaymentData? data;

  PaymentStats({
    this.success,
    this.message,
    this.data,
  });

  factory PaymentStats.fromJson(Map<String, dynamic> json) => PaymentStats(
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
  PaymentPeriod? period;
  List<PaymentMethodStat>? paymentMethodStats;
  List<PaymentStatusStat>? paymentStatusStats;
  PaymentMetrics? metrics;

  PaymentData({
    this.period,
    this.paymentMethodStats,
    this.paymentStatusStats,
    this.metrics,
  });

  factory PaymentData.fromJson(Map<String, dynamic> json) => PaymentData(
        period: json["period"] == null
            ? null
            : PaymentPeriod.fromJson(json["period"]),
        paymentMethodStats: json["paymentMethodStats"] == null
            ? []
            : List<PaymentMethodStat>.from(json["paymentMethodStats"]!
                .map((x) => PaymentMethodStat.fromJson(x))),
        paymentStatusStats: json["paymentStatusStats"] == null
            ? []
            : List<PaymentStatusStat>.from(json["paymentStatusStats"]!
                .map((x) => PaymentStatusStat.fromJson(x))),
        metrics: json["metrics"] == null
            ? null
            : PaymentMetrics.fromJson(json["metrics"]),
      );

  Map<String, dynamic> toJson() => {
        "period": period?.toJson(),
        "paymentMethodStats": paymentMethodStats == null
            ? []
            : List<dynamic>.from(paymentMethodStats!.map((x) => x.toJson())),
        "paymentStatusStats": paymentStatusStats == null
            ? []
            : List<dynamic>.from(paymentStatusStats!.map((x) => x.toJson())),
        "metrics": metrics?.toJson(),
      };
}

class PaymentMetrics {
  double? paymentCompletionRate;
  PendingPayments? pendingPayments;

  PaymentMetrics({
    this.paymentCompletionRate,
    this.pendingPayments,
  });

  factory PaymentMetrics.fromJson(Map<String, dynamic> json) => PaymentMetrics(
        paymentCompletionRate: json["paymentCompletionRate"]?.toDouble(),
        pendingPayments: json["pendingPayments"] == null
            ? null
            : PendingPayments.fromJson(json["pendingPayments"]),
      );

  Map<String, dynamic> toJson() => {
        "paymentCompletionRate": paymentCompletionRate,
        "pendingPayments": pendingPayments?.toJson(),
      };
}

class PendingPayments {
  int? count;
  double? totalAmount;

  PendingPayments({
    this.count,
    this.totalAmount,
  });

  factory PendingPayments.fromJson(Map<String, dynamic> json) =>
      PendingPayments(
        count: json["count"],
        totalAmount: json["totalAmount"]?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "count": count,
        "totalAmount": totalAmount,
      };
}

class PaymentMethodStat {
  String? method;
  int? count;
  double? totalAmount;
  double? avgTransactionValue;

  PaymentMethodStat({
    this.method,
    this.count,
    this.totalAmount,
    this.avgTransactionValue,
  });

  factory PaymentMethodStat.fromJson(Map<String, dynamic> json) =>
      PaymentMethodStat(
        method: json["method"],
        count: json["count"],
        totalAmount: json["totalAmount"]?.toDouble(),
        avgTransactionValue: json["avgTransactionValue"]?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "method": method,
        "count": count,
        "totalAmount": totalAmount,
        "avgTransactionValue": avgTransactionValue,
      };
}

class PaymentPeriod {
  DateTime? start;
  DateTime? end;

  PaymentPeriod({
    this.start,
    this.end,
  });

  factory PaymentPeriod.fromJson(Map<String, dynamic> json) => PaymentPeriod(
        start: json["start"] == null ? null : DateTime.parse(json["start"]),
        end: json["end"] == null ? null : DateTime.parse(json["end"]),
      );

  Map<String, dynamic> toJson() => {
        "start": start?.toIso8601String(),
        "end": end?.toIso8601String(),
      };
}

class PaymentStatusStat {
  String? status;
  int? count;
  double? totalAmount;

  PaymentStatusStat({
    this.status,
    this.count,
    this.totalAmount,
  });

  factory PaymentStatusStat.fromJson(Map<String, dynamic> json) =>
      PaymentStatusStat(
        status: json["status"],
        count: json["count"],
        totalAmount: json["totalAmount"]?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "count": count,
        "totalAmount": totalAmount,
      };
}

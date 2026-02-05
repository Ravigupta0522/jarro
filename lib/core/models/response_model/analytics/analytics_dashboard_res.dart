import 'dart:convert';

AnalyticsDashboardResponse analyticsDashboardResponseFromJson(String str) =>
    AnalyticsDashboardResponse.fromJson(json.decode(str));

String analyticsDashboardResponseToJson(AnalyticsDashboardResponse data) =>
    json.encode(data.toJson());

class AnalyticsDashboardResponse {
  bool? success;
  String? message;
  DashboardData? data;

  AnalyticsDashboardResponse({
    this.success,
    this.message,
    this.data,
  });

  factory AnalyticsDashboardResponse.fromJson(Map<String, dynamic> json) =>
      AnalyticsDashboardResponse(
        success: json["success"],
        message: json["message"],
        data:
            json["data"] == null ? null : DashboardData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class DashboardData {
  Period? period;
  Summary? summary;
  Comparison? comparison;
  List<StatusDistribution>? statusDistribution;
  List<PaymentStatus>? paymentStatus;
  List<TopItem>? topItems;

  DashboardData({
    this.period,
    this.summary,
    this.comparison,
    this.statusDistribution,
    this.paymentStatus,
    this.topItems,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) => DashboardData(
        period: json["period"] == null ? null : Period.fromJson(json["period"]),
        summary:
            json["summary"] == null ? null : Summary.fromJson(json["summary"]),
        comparison: json["comparison"] == null
            ? null
            : Comparison.fromJson(json["comparison"]),
        statusDistribution: json["statusDistribution"] == null
            ? []
            : List<StatusDistribution>.from(json["statusDistribution"]!
                .map((x) => StatusDistribution.fromJson(x))),
        paymentStatus: json["paymentStatus"] == null
            ? []
            : List<PaymentStatus>.from(
                json["paymentStatus"]!.map((x) => PaymentStatus.fromJson(x))),
        topItems: json["topItems"] == null
            ? []
            : List<TopItem>.from(
                json["topItems"]!.map((x) => TopItem.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "period": period?.toJson(),
        "summary": summary?.toJson(),
        "comparison": comparison?.toJson(),
        "statusDistribution": statusDistribution == null
            ? []
            : List<dynamic>.from(statusDistribution!.map((x) => x.toJson())),
        "paymentStatus": paymentStatus == null
            ? []
            : List<dynamic>.from(paymentStatus!.map((x) => x.toJson())),
        "topItems": topItems == null
            ? []
            : List<dynamic>.from(topItems!.map((x) => x.toJson())),
      };
}

class Comparison {
  double? revenueChange;
  double? ordersChange;
  PreviousPeriod? previousPeriod;

  Comparison({
    this.revenueChange,
    this.ordersChange,
    this.previousPeriod,
  });

  factory Comparison.fromJson(Map<String, dynamic> json) => Comparison(
        revenueChange: json["revenueChange"]?.toDouble(),
        ordersChange: json["ordersChange"]?.toDouble(),
        previousPeriod: json["previousPeriod"] == null
            ? null
            : PreviousPeriod.fromJson(json["previousPeriod"]),
      );

  Map<String, dynamic> toJson() => {
        "revenueChange": revenueChange,
        "ordersChange": ordersChange,
        "previousPeriod": previousPeriod?.toJson(),
      };
}

class PreviousPeriod {
  num? totalRevenue;
  num? totalOrders;

  PreviousPeriod({
    this.totalRevenue,
    this.totalOrders,
  });

  factory PreviousPeriod.fromJson(Map<String, dynamic> json) => PreviousPeriod(
        totalRevenue: json["totalRevenue"],
        totalOrders: json["totalOrders"],
      );

  Map<String, dynamic> toJson() => {
        "totalRevenue": totalRevenue,
        "totalOrders": totalOrders,
      };
}

class PaymentStatus {
  String? id;
  int? count;
  num? amount;

  PaymentStatus({
    this.id,
    this.count,
    this.amount,
  });

  factory PaymentStatus.fromJson(Map<String, dynamic> json) => PaymentStatus(
        id: json["_id"],
        count: json["count"],
        amount: json["amount"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "count": count,
        "amount": amount,
      };
}

class Period {
  DateTime? start;
  DateTime? end;

  Period({
    this.start,
    this.end,
  });

  factory Period.fromJson(Map<String, dynamic> json) => Period(
        start: json["start"] == null ? null : DateTime.parse(json["start"]),
        end: json["end"] == null ? null : DateTime.parse(json["end"]),
      );

  Map<String, dynamic> toJson() => {
        "start": start?.toIso8601String(),
        "end": end?.toIso8601String(),
      };
}

class StatusDistribution {
  String? id;
  int? count;

  StatusDistribution({
    this.id,
    this.count,
  });

  factory StatusDistribution.fromJson(Map<String, dynamic> json) =>
      StatusDistribution(
        id: json["_id"],
        count: json["count"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "count": count,
      };
}

class Summary {
  num? totalRevenue;
  num? totalOrders;
  double? avgOrderValue;
  RevenueBreakdown? revenueBreakdown;

  Summary({
    this.totalRevenue,
    this.totalOrders,
    this.avgOrderValue,
    this.revenueBreakdown,
  });

  factory Summary.fromJson(Map<String, dynamic> json) => Summary(
        totalRevenue: json["totalRevenue"],
        totalOrders: json["totalOrders"],
        avgOrderValue: json["avgOrderValue"]?.toDouble(),
        revenueBreakdown: json["revenueBreakdown"] == null
            ? null
            : RevenueBreakdown.fromJson(json["revenueBreakdown"]),
      );

  Map<String, dynamic> toJson() => {
        "totalRevenue": totalRevenue,
        "totalOrders": totalOrders,
        "avgOrderValue": avgOrderValue,
        "revenueBreakdown": revenueBreakdown?.toJson(),
      };
}

class RevenueBreakdown {
  num? subTotal;
  num? taxes;
  num? serviceCharge;
  num? discount;
  num? appliedCharges;

  RevenueBreakdown({
    this.subTotal,
    this.taxes,
    this.serviceCharge,
    this.discount,
    this.appliedCharges,
  });

  factory RevenueBreakdown.fromJson(Map<String, dynamic> json) =>
      RevenueBreakdown(
        subTotal: json["subTotal"],
        taxes: json["taxes"],
        serviceCharge: json["serviceCharge"],
        discount: json["discount"],
        appliedCharges: json["appliedCharges"],
      );

  Map<String, dynamic> toJson() => {
        "subTotal": subTotal,
        "taxes": taxes,
        "serviceCharge": serviceCharge,
        "discount": discount,
        "appliedCharges": appliedCharges,
      };
}

class TopItem {
  String? id;
  int? totalQuantity;
  num? totalRevenue;
  String? itemName;

  TopItem({
    this.id,
    this.totalQuantity,
    this.totalRevenue,
    this.itemName,
  });

  factory TopItem.fromJson(Map<String, dynamic> json) => TopItem(
        id: json["_id"],
        totalQuantity: json["totalQuantity"],
        totalRevenue: json["totalRevenue"],
        itemName: json["itemName"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "totalQuantity": totalQuantity,
        "totalRevenue": totalRevenue,
        "itemName": itemName,
      };
}

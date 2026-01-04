import 'dart:convert';

RevenueAnalytics revenueAnalyticsFromJson(String str) =>
    RevenueAnalytics.fromJson(json.decode(str));

String revenueAnalyticsToJson(RevenueAnalytics data) =>
    json.encode(data.toJson());

class RevenueAnalytics {
  bool? success;
  String? message;
  RevenueData? data;

  RevenueAnalytics({
    this.success,
    this.message,
    this.data,
  });

  factory RevenueAnalytics.fromJson(Map<String, dynamic> json) =>
      RevenueAnalytics(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : RevenueData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class RevenueData {
  RevenuePeriod? period;
  List<TimeSeries>? timeSeries;
  List<PaymentMethodRevenue>? paymentMethodRevenue;
  List<dynamic>? taxBreakdown;

  RevenueData({
    this.period,
    this.timeSeries,
    this.paymentMethodRevenue,
    this.taxBreakdown,
  });

  factory RevenueData.fromJson(Map<String, dynamic> json) => RevenueData(
        period: json["period"] == null
            ? null
            : RevenuePeriod.fromJson(json["period"]),
        timeSeries: json["timeSeries"] == null
            ? []
            : List<TimeSeries>.from(
                json["timeSeries"]!.map((x) => TimeSeries.fromJson(x))),
        paymentMethodRevenue: json["paymentMethodRevenue"] == null
            ? []
            : List<PaymentMethodRevenue>.from(json["paymentMethodRevenue"]!
                .map((x) => PaymentMethodRevenue.fromJson(x))),
        taxBreakdown: json["taxBreakdown"] == null
            ? []
            : List<dynamic>.from(json["taxBreakdown"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "period": period?.toJson(),
        "timeSeries": timeSeries == null
            ? []
            : List<dynamic>.from(timeSeries!.map((x) => x.toJson())),
        "paymentMethodRevenue": paymentMethodRevenue == null
            ? []
            : List<dynamic>.from(paymentMethodRevenue!.map((x) => x.toJson())),
        "taxBreakdown": taxBreakdown == null
            ? []
            : List<dynamic>.from(taxBreakdown!.map((x) => x)),
      };
}

class PaymentMethodRevenue {
  String? id;
  double? totalRevenue;
  int? count;

  PaymentMethodRevenue({
    this.id,
    this.totalRevenue,
    this.count,
  });

  factory PaymentMethodRevenue.fromJson(Map<String, dynamic> json) =>
      PaymentMethodRevenue(
        id: json["_id"],
        totalRevenue: json["totalRevenue"]?.toDouble(),
        count: json["count"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "totalRevenue": totalRevenue,
        "count": count,
      };
}

class RevenuePeriod {
  DateTime? start;
  DateTime? end;
  String? groupBy;

  RevenuePeriod({
    this.start,
    this.end,
    this.groupBy,
  });

  factory RevenuePeriod.fromJson(Map<String, dynamic> json) => RevenuePeriod(
        start: json["start"] == null ? null : DateTime.parse(json["start"]),
        end: json["end"] == null ? null : DateTime.parse(json["end"]),
        groupBy: json["groupBy"],
      );

  Map<String, dynamic> toJson() => {
        "start": start?.toIso8601String(),
        "end": end?.toIso8601String(),
        "groupBy": groupBy,
      };
}

class TimeSeries {
  DateInfo? date;
  double? totalRevenue;
  double? subTotal;
  double? taxes;
  double? serviceCharge;
  double? tableCharge;
  double? discount;
  int? orderCount;

  TimeSeries({
    this.date,
    this.totalRevenue,
    this.subTotal,
    this.taxes,
    this.serviceCharge,
    this.tableCharge,
    this.discount,
    this.orderCount,
  });

  factory TimeSeries.fromJson(Map<String, dynamic> json) => TimeSeries(
        date: json["date"] == null ? null : DateInfo.fromJson(json["date"]),
        totalRevenue: json["totalRevenue"]?.toDouble(),
        subTotal: json["subTotal"]?.toDouble(),
        taxes: json["taxes"]?.toDouble(),
        serviceCharge: json["serviceCharge"]?.toDouble(),
        tableCharge: json["tableCharge"]?.toDouble(),
        discount: json["discount"]?.toDouble(),
        orderCount: json["orderCount"],
      );

  Map<String, dynamic> toJson() => {
        "date": date?.toJson(),
        "totalRevenue": totalRevenue,
        "subTotal": subTotal,
        "taxes": taxes,
        "serviceCharge": serviceCharge,
        "tableCharge": tableCharge,
        "discount": discount,
        "orderCount": orderCount,
      };
}

class DateInfo {
  int? year;
  int? month;
  int? day;

  DateInfo({
    this.year,
    this.month,
    this.day,
  });

  factory DateInfo.fromJson(Map<String, dynamic> json) => DateInfo(
        year: json["year"],
        month: json["month"],
        day: json["day"],
      );

  Map<String, dynamic> toJson() => {
        "year": year,
        "month": month,
        "day": day,
      };
}

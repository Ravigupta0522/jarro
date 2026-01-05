import 'dart:convert';

OrderAnalytics orderAnalyticsFromJson(String str) =>
    OrderAnalytics.fromJson(json.decode(str));

String orderAnalyticsToJson(OrderAnalytics data) => json.encode(data.toJson());

class OrderAnalytics {
  bool? success;
  String? message;
  OrderData? data;

  OrderAnalytics({
    this.success,
    this.message,
    this.data,
  });

  factory OrderAnalytics.fromJson(Map<String, dynamic> json) => OrderAnalytics(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : OrderData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class OrderData {
  OrderPeriod? period;
  List<OrderTimeSeries>? timeSeries;
  List<AvgOrderValue>? avgOrderValue;
  List<StatusDistribution>? statusDistribution;
  OrderMetrics? metrics;

  OrderData({
    this.period,
    this.timeSeries,
    this.avgOrderValue,
    this.statusDistribution,
    this.metrics,
  });

  factory OrderData.fromJson(Map<String, dynamic> json) => OrderData(
        period: json["period"] == null
            ? null
            : OrderPeriod.fromJson(json["period"]),
        timeSeries: json["timeSeries"] == null
            ? []
            : List<OrderTimeSeries>.from(
                json["timeSeries"]!.map((x) => OrderTimeSeries.fromJson(x))),
        avgOrderValue: json["avgOrderValue"] == null
            ? []
            : List<AvgOrderValue>.from(
                json["avgOrderValue"]!.map((x) => AvgOrderValue.fromJson(x))),
        statusDistribution: json["statusDistribution"] == null
            ? []
            : List<StatusDistribution>.from(json["statusDistribution"]!
                .map((x) => StatusDistribution.fromJson(x))),
        metrics: json["metrics"] == null
            ? null
            : OrderMetrics.fromJson(json["metrics"]),
      );

  Map<String, dynamic> toJson() => {
        "period": period?.toJson(),
        "timeSeries": timeSeries == null
            ? []
            : List<dynamic>.from(timeSeries!.map((x) => x.toJson())),
        "avgOrderValue": avgOrderValue == null
            ? []
            : List<dynamic>.from(avgOrderValue!.map((x) => x.toJson())),
        "statusDistribution": statusDistribution == null
            ? []
            : List<dynamic>.from(statusDistribution!.map((x) => x.toJson())),
        "metrics": metrics?.toJson(),
      };
}

class AvgOrderValue {
  OrderDate? date;
  double? avgValue;
  int? count;

  AvgOrderValue({
    this.date,
    this.avgValue,
    this.count,
  });

  factory AvgOrderValue.fromJson(Map<String, dynamic> json) => AvgOrderValue(
        date: json["date"] == null ? null : OrderDate.fromJson(json["date"]),
        avgValue: json["avgValue"]?.toDouble(),
        count: json["count"],
      );

  Map<String, dynamic> toJson() => {
        "date": date?.toJson(),
        "avgValue": avgValue,
        "count": count,
      };
}

class OrderDate {
  int? year;
  int? month;
  int? day;

  OrderDate({
    this.year,
    this.month,
    this.day,
  });

  factory OrderDate.fromJson(Map<String, dynamic> json) => OrderDate(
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

class OrderMetrics {
  int? totalOrders;
  double? completionRate;

  OrderMetrics({
    this.totalOrders,
    this.completionRate,
  });

  factory OrderMetrics.fromJson(Map<String, dynamic> json) => OrderMetrics(
        totalOrders: json["totalOrders"],
        completionRate: json["completionRate"]?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "totalOrders": totalOrders,
        "completionRate": completionRate,
      };
}

class OrderPeriod {
  DateTime? start;
  DateTime? end;
  String? groupBy;

  OrderPeriod({
    this.start,
    this.end,
    this.groupBy,
  });

  factory OrderPeriod.fromJson(Map<String, dynamic> json) => OrderPeriod(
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

class OrderTimeSeries {
  TimeSeriesId? id;
  int? count;
  double? totalValue;

  OrderTimeSeries({
    this.id,
    this.count,
    this.totalValue,
  });

  factory OrderTimeSeries.fromJson(Map<String, dynamic> json) =>
      OrderTimeSeries(
        id: json["_id"] == null ? null : TimeSeriesId.fromJson(json["_id"]),
        count: json["count"],
        totalValue: json["totalValue"]?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "_id": id?.toJson(),
        "count": count,
        "totalValue": totalValue,
      };
}

class TimeSeriesId {
  OrderDate? date;
  String? status;

  TimeSeriesId({
    this.date,
    this.status,
  });

  factory TimeSeriesId.fromJson(Map<String, dynamic> json) => TimeSeriesId(
        date: json["date"] == null ? null : OrderDate.fromJson(json["date"]),
        status: json["status"],
      );

  Map<String, dynamic> toJson() => {
        "date": date?.toJson(),
        "status": status,
      };
}

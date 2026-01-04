import 'dart:convert';

HourlyTrends hourlyTrendsFromJson(String str) =>
    HourlyTrends.fromJson(json.decode(str));

String hourlyTrendsToJson(HourlyTrends data) => json.encode(data.toJson());

class HourlyTrends {
  bool? success;
  String? message;
  HourlyData? data;

  HourlyTrends({
    this.success,
    this.message,
    this.data,
  });

  factory HourlyTrends.fromJson(Map<String, dynamic> json) => HourlyTrends(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : HourlyData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class HourlyData {
  HourlyPeriod? period;
  List<HourlyDataPoint>? hourlyData;
  List<DayOfWeekData>? dayOfWeekData;
  HourlyInsights? insights;

  HourlyData({
    this.period,
    this.hourlyData,
    this.dayOfWeekData,
    this.insights,
  });

  factory HourlyData.fromJson(Map<String, dynamic> json) => HourlyData(
        period: json["period"] == null
            ? null
            : HourlyPeriod.fromJson(json["period"]),
        hourlyData: json["hourlyData"] == null
            ? []
            : List<HourlyDataPoint>.from(
                json["hourlyData"]!.map((x) => HourlyDataPoint.fromJson(x))),
        dayOfWeekData: json["dayOfWeekData"] == null
            ? []
            : List<DayOfWeekData>.from(
                json["dayOfWeekData"]!.map((x) => DayOfWeekData.fromJson(x))),
        insights: json["insights"] == null
            ? null
            : HourlyInsights.fromJson(json["insights"]),
      );

  Map<String, dynamic> toJson() => {
        "period": period?.toJson(),
        "hourlyData": hourlyData == null
            ? []
            : List<dynamic>.from(hourlyData!.map((x) => x.toJson())),
        "dayOfWeekData": dayOfWeekData == null
            ? []
            : List<dynamic>.from(dayOfWeekData!.map((x) => x.toJson())),
        "insights": insights?.toJson(),
      };
}

class DayOfWeekData {
  int? day;
  String? dayName;
  int? orderCount;
  double? totalRevenue;

  DayOfWeekData({
    this.day,
    this.dayName,
    this.orderCount,
    this.totalRevenue,
  });

  factory DayOfWeekData.fromJson(Map<String, dynamic> json) => DayOfWeekData(
        day: json["day"],
        dayName: json["dayName"],
        orderCount: json["orderCount"],
        totalRevenue: json["totalRevenue"]?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "day": day,
        "dayName": dayName,
        "orderCount": orderCount,
        "totalRevenue": totalRevenue,
      };
}

class HourlyDataPoint {
  int? hour;
  int? orderCount;
  double? totalRevenue;
  double? avgOrderValue;

  HourlyDataPoint({
    this.hour,
    this.orderCount,
    this.totalRevenue,
    this.avgOrderValue,
  });

  factory HourlyDataPoint.fromJson(Map<String, dynamic> json) =>
      HourlyDataPoint(
        hour: json["hour"],
        orderCount: json["orderCount"],
        totalRevenue: json["totalRevenue"]?.toDouble(),
        avgOrderValue: json["avgOrderValue"]?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "hour": hour,
        "orderCount": orderCount,
        "totalRevenue": totalRevenue,
        "avgOrderValue": avgOrderValue,
      };
}

class HourlyInsights {
  PeakHour? peakHour;

  HourlyInsights({
    this.peakHour,
  });

  factory HourlyInsights.fromJson(Map<String, dynamic> json) => HourlyInsights(
        peakHour: json["peakHour"] == null
            ? null
            : PeakHour.fromJson(json["peakHour"]),
      );

  Map<String, dynamic> toJson() => {
        "peakHour": peakHour?.toJson(),
      };
}

class PeakHour {
  int? hour;
  int? orderCount;
  double? revenue;

  PeakHour({
    this.hour,
    this.orderCount,
    this.revenue,
  });

  factory PeakHour.fromJson(Map<String, dynamic> json) => PeakHour(
        hour: json["hour"],
        orderCount: json["orderCount"],
        revenue: json["revenue"]?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "hour": hour,
        "orderCount": orderCount,
        "revenue": revenue,
      };
}

class HourlyPeriod {
  DateTime? start;
  DateTime? end;

  HourlyPeriod({
    this.start,
    this.end,
  });

  factory HourlyPeriod.fromJson(Map<String, dynamic> json) => HourlyPeriod(
        start: json["start"] == null ? null : DateTime.parse(json["start"]),
        end: json["end"] == null ? null : DateTime.parse(json["end"]),
      );

  Map<String, dynamic> toJson() => {
        "start": start?.toIso8601String(),
        "end": end?.toIso8601String(),
      };
}

import 'dart:convert';

MenuAnalysis menuAnalysisFromJson(String str) =>
    MenuAnalysis.fromJson(json.decode(str));

String menuAnalysisToJson(MenuAnalysis data) => json.encode(data.toJson());

class MenuAnalysis {
  bool? success;
  String? message;
  Data? data;

  MenuAnalysis({
    this.success,
    this.message,
    this.data,
  });

  factory MenuAnalysis.fromJson(Map<String, dynamic> json) => MenuAnalysis(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  Period? period;
  List<TopItem>? topItems;
  List<CategoryPerformance>? categoryPerformance;

  Data({
    this.period,
    this.topItems,
    this.categoryPerformance,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        period: json["period"] == null ? null : Period.fromJson(json["period"]),
        topItems: json["topItems"] == null
            ? []
            : List<TopItem>.from(
                json["topItems"]!.map((x) => TopItem.fromJson(x))),
        categoryPerformance: json["categoryPerformance"] == null
            ? []
            : List<CategoryPerformance>.from(json["categoryPerformance"]!
                .map((x) => CategoryPerformance.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "period": period?.toJson(),
        "topItems": topItems == null
            ? []
            : List<dynamic>.from(topItems!.map((x) => x.toJson())),
        "categoryPerformance": categoryPerformance == null
            ? []
            : List<dynamic>.from(categoryPerformance!.map((x) => x.toJson())),
      };
}

class CategoryPerformance {
  String? id;
  String? categoryName;
  int? totalQuantity;
  double? totalRevenue;

  CategoryPerformance({
    this.id,
    this.categoryName,
    this.totalQuantity,
    this.totalRevenue,
  });

  factory CategoryPerformance.fromJson(Map<String, dynamic> json) =>
      CategoryPerformance(
        id: json["_id"],
        categoryName: json["categoryName"],
        totalQuantity: json["totalQuantity"],
        totalRevenue: json["totalRevenue"]?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "categoryName": categoryName,
        "totalQuantity": totalQuantity,
        "totalRevenue": totalRevenue,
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

class TopItem {
  Id? id;
  int? totalQuantity;
  double? totalRevenue;
  int? orderCount;
  String? itemId;
  String? itemName;
  String? variant;
  double? avgPricePerUnit;

  TopItem({
    this.id,
    this.totalQuantity,
    this.totalRevenue,
    this.orderCount,
    this.itemId,
    this.itemName,
    this.variant,
    this.avgPricePerUnit,
  });

  factory TopItem.fromJson(Map<String, dynamic> json) => TopItem(
        id: json["_id"] == null ? null : Id.fromJson(json["_id"]),
        totalQuantity: json["totalQuantity"],
        totalRevenue: json["totalRevenue"]?.toDouble(),
        orderCount: json["orderCount"],
        itemId: json["itemId"],
        itemName: json["itemName"],
        variant: json["variant"],
        avgPricePerUnit: json["avgPricePerUnit"]?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "_id": id?.toJson(),
        "totalQuantity": totalQuantity,
        "totalRevenue": totalRevenue,
        "orderCount": orderCount,
        "itemId": itemId,
        "itemName": itemName,
        "variant": variant,
        "avgPricePerUnit": avgPricePerUnit,
      };
}

class Id {
  String? menuItemId;
  String? variantLabel;

  Id({
    this.menuItemId,
    this.variantLabel,
  });

  factory Id.fromJson(Map<String, dynamic> json) => Id(
        menuItemId: json["menuItemId"],
        variantLabel: json["variantLabel"],
      );

  Map<String, dynamic> toJson() => {
        "menuItemId": menuItemId,
        "variantLabel": variantLabel,
      };
}

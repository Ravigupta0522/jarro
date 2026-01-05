// To parse this JSON data, do
//
//     final getSubscriptionResponse = getSubscriptionResponseFromJson(jsonString);

import 'dart:convert';

GetSubscriptionResponse getSubscriptionResponseFromJson(String str) =>
    GetSubscriptionResponse.fromJson(json.decode(str));

String getSubscriptionResponseToJson(GetSubscriptionResponse data) =>
    json.encode(data.toJson());

class GetSubscriptionResponse {
  String? message;
  List<SubscriptionPlans>? plans;
  PlanDetails? planDetails;
  Recommendations? recommendations;

  GetSubscriptionResponse({
    this.message,
    this.plans,
    this.planDetails,
    this.recommendations,
  });

  factory GetSubscriptionResponse.fromJson(Map<String, dynamic> json) =>
      GetSubscriptionResponse(
        message: json["message"],
        plans: json["plans"] == null
            ? []
            : List<SubscriptionPlans>.from(
                json["plans"].map((x) => SubscriptionPlans.fromJson(x))),
        planDetails: json["planDetails"] == null
            ? null
            : PlanDetails.fromJson(json["planDetails"]),
        recommendations: json["recommendations"] == null
            ? null
            : Recommendations.fromJson(json["recommendations"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "plans": plans == null
            ? []
            : List<dynamic>.from(plans!.map((x) => x.toJson())),
        "planDetails": planDetails?.toJson(),
        "recommendations": recommendations?.toJson(),
      };
}

class PlanDetails {
  List<String>? payg;
  List<String>? yearly;
  List<String>? yearlyLimitations;

  PlanDetails({
    this.payg,
    this.yearly,
    this.yearlyLimitations,
  });

  factory PlanDetails.fromJson(Map<String, dynamic> json) => PlanDetails(
        payg: json["payg"] == null
            ? []
            : List<String>.from(json["payg"].map((x) => x)),
        yearly: json["yearly"] == null
            ? []
            : List<String>.from(json["yearly"].map((x) => x)),
        yearlyLimitations: json["yearlyLimitations"] == null
            ? []
            : List<String>.from(json["yearlyLimitations"].map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "payg": payg ?? [],
        "yearly": yearly ?? [],
        "yearlyLimitations": yearlyLimitations ?? [],
      };
}

class SubscriptionPlans {
  String? id;
  String? type;
  String? name;
  int? basePrice;
  double? price;
  int? discountPercentage;
  String? currency;
  String? duration;
  String? billing;
  bool? popular;
  int? minimumTopup;
  String? savings;

  SubscriptionPlans({
    this.id,
    this.type,
    this.name,
    this.basePrice,
    this.price,
    this.discountPercentage,
    this.currency,
    this.duration,
    this.billing,
    this.popular,
    this.minimumTopup,
    this.savings,
  });

  factory SubscriptionPlans.fromJson(Map<String, dynamic> json) =>
      SubscriptionPlans(
        id: json["id"],
        type: json["type"],
        name: json["name"],
        basePrice: json["basePrice"],
        price: json["price"]?.toDouble(),
        discountPercentage: json["discountPercentage"],
        currency: json["currency"],
        duration: json["duration"],
        billing: json["billing"],
        popular: json["popular"],
        minimumTopup: json["minimumTopup"],
        savings: json["savings"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "type": type,
        "name": name,
        "basePrice": basePrice,
        "price": price,
        "discountPercentage": discountPercentage,
        "currency": currency,
        "duration": duration,
        "billing": billing,
        "popular": popular,
        "minimumTopup": minimumTopup,
        "savings": savings,
      };
}

class Recommendations {
  String? fullFeatures;
  String? budgetFriendly;
  String? costBreakeven;
  String? suggestion;

  Recommendations({
    this.fullFeatures,
    this.budgetFriendly,
    this.costBreakeven,
    this.suggestion,
  });

  factory Recommendations.fromJson(Map<String, dynamic> json) =>
      Recommendations(
        fullFeatures: json["fullFeatures"],
        budgetFriendly: json["budgetFriendly"],
        costBreakeven: json["costBreakeven"],
        suggestion: json["suggestion"],
      );

  Map<String, dynamic> toJson() => {
        "fullFeatures": fullFeatures,
        "budgetFriendly": budgetFriendly,
        "costBreakeven": costBreakeven,
        "suggestion": suggestion,
      };
}

import 'dart:convert';

SubmitPaymentRequest submitPaymentRequestFromJson(String str) =>
    SubmitPaymentRequest.fromJson(json.decode(str));

String submitPaymentRequestToJson(SubmitPaymentRequest data) =>
    json.encode(data.toJson());

class SubmitPaymentRequest {
  UserDetails? user;
  String? restaurantId;
  String? tableId;
  double? amount;
  String? comments;

  SubmitPaymentRequest({
    this.user,
    this.restaurantId,
    this.tableId,
    this.amount,
    this.comments,
  });

  factory SubmitPaymentRequest.fromJson(Map<String, dynamic> json) =>
      SubmitPaymentRequest(
        user: json["user"] == null ? null : UserDetails.fromJson(json["user"]),
        restaurantId: json["restaurantId"],
        tableId: json["tableId"],
        amount: json["amount"]?.toDouble(),
        comments: json["comments"],
      );

  Map<String, dynamic> toJson() => {
        "user": user?.toJson(),
        "restaurantId": restaurantId,
        "tableId": tableId,
        "amount": amount,
        "comments": comments,
      };
}

class UserDetails {
  String? name;
  String? mobile;

  UserDetails({
    this.name,
    this.mobile,
  });

  factory UserDetails.fromJson(Map<String, dynamic> json) => UserDetails(
        name: json["name"],
        mobile: json["mobile"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "mobile": mobile,
      };
}

import 'dart:html' as html;

void openUpiApp(double amount) {
  final url =
      "upi://pay?pa=atin8874@okaxis&pn=Jarro&am=$amount&cu=INR&tn=Table Payment";

  html.window.location.href = url; // Opens Paytm/PhonePe/GPay on mobile browser
}

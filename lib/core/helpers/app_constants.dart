class AppConstants {
  static const fontFamily = 'AvertaStd';
  static const bool isProdMode =
      true; // Set to true for production, false for development

  static const baseUrl = isProdMode
      ? 'https://api.jarro.in'
      : String.fromEnvironment(
          'BASE_URL',
          defaultValue: 'https://dev-api.jarro.in',
        );
  static const isDev = baseUrl == 'https://dev-api.jarro.in';
  static const isProd = baseUrl == 'https://api.jarro.in';
  static const currency = '₹';
  static const List<String> mainRoutes = [
    '/AdminDashboardScreen',
    '/ManualBilling',
    '/OrdersScreen',
    '/AdminMenuScreen',
    '/TablesScreen',
    '/CategoriesScreen',
    '/SubscriptionScreen',
    '/AnalyticsScreen',
    '/AdminPaymentScreen',
    '/AdminFeedbackScreen',
    '/SettingScreen',
    '/home',
    '/',
  ];
}

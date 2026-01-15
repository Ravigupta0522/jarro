class AppConstants {
  static const fontFamily = 'AvertaStd';
  static const baseUrl = String.fromEnvironment(
    'BASE_URL',
    // defaultValue: 'https://api.jarro.in',
    defaultValue: 'https://dev-api.jarro.in',
  );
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

enum HomeScreenType {
  dashboard,
  manualBill,
  inventory,
  categories,
  tables,
  menu,
  order,
  subscription,
  analytics,
  feedback,
  payments,
  settings,
}

enum UserRole { admin, manager, user }

enum OrderStatus {
  pending,
  preparing,
  ready,
  delivered,
  completed,
  cancelled,
}

enum PaymentStatus {
  pending,
  verified,
  rejected,
}

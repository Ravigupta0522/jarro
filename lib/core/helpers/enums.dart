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

extension PaymentStatusExtension on PaymentStatus {
  String get value {
    switch (this) {
      case PaymentStatus.pending:
        return 'pending_verification';
      case PaymentStatus.verified:
        return 'verified';
      case PaymentStatus.rejected:
        return 'rejected';
    }
  }

  String get label {
    switch (this) {
      case PaymentStatus.pending:
        return 'Pending Verification';
      case PaymentStatus.verified:
        return 'Verified';
      case PaymentStatus.rejected:
        return 'Rejected';
    }
  }
}

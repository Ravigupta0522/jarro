# 🗑️ Unused Files Analysis Report
**Generated:** 2026-01-09 23:52 IST  
**Project:** VFoods - JARRo

---

## ✅ CONFIRMED UNUSED FILES (12 files)

These files are **definitely not imported or used** anywhere in the codebase and can be safely deleted:

### 1. Theme & Styling
- ❌ `lib/core/common/theme/theme.dart`

### 2. Widgets
- ❌ `lib/core/common/widgets/app_textfield.dart`
- ❌ `lib/core/common/widgets/top_appbar_widgets/admin_top_bar_widget.dart`

### 3. Request Models
- ❌ `lib/core/models/request_model/category/create_category_request.dart`
- ❌ `lib/core/models/request_model/payment/submit_payment_request.dart`

### 4. Admin Features
- ❌ `lib/features/admin/menu/views/widgets/file_picker_widget.dart`
- ❌ `lib/features/admin/orders/views/widgets/order_pagging_widget.dart`

### 5. User Features
- ❌ `lib/features/jarro_user/add_cart/widget/order_summry_widgets.dart`
- ❌ `lib/features/jarro_user/notifications/controller/fmc_controller.dart`
- ❌ `lib/features/jarro_user/user payment/services/qr_code_service_web.dart`
- ❌ `lib/features/jarro_user/user_invoice/invoice_share_utils.dart`

### 6. Services
- ❌ `lib/services/syncing/app_database.dart`

---

## ⚠️ POTENTIALLY UNUSED FILES (4 files)

These files contain widgets/screens but are not directly imported. They might be:
- Navigated to dynamically using Get.to() or routes
- Old code that was replaced
- Future features

**Recommendation:** Manually verify if these are still needed:

### Screens/Dialogs
- ⚠️  `lib/features/admin/dashboard/views/dashboard.dart`
  - Contains `DashboardScreen` widget
  - Not imported anywhere
  - Possibly replaced by `admin_dashboard.dart`

- ⚠️  `lib/features/jarro_user/add_cart/views/successful_dialogbox.dart`
  - Success dialog for cart operations
  - Not imported anywhere

- ⚠️  `lib/features/jarro_user/notifications/view/notification_permission.dart`
  - Notification permission screen
  - Not imported anywhere

- ⚠️  `lib/features/jarro_user/user_widgets/order_status_dialog.dart`
  - Order status dialog
  - Not imported anywhere

---

## ✅ CORRECTLY USED FILES (Not Unused)

These files appeared in initial scan but are actually used:

- ✅ `lib/services/network/api_service.g.dart` - **Generated file** (part of api_service.dart)
- ✅ `lib/features/jarro_user/scanner/scanner.dart` - **Used** by scanner_controller.dart
- ✅ Files exported in `lib/core/helpers/exports.dart` - **Used** via barrel export

---

## 📊 Summary

| Category | Count |
|----------|-------|
| **Definitely Unused** | 12 files |
| **Potentially Unused** | 4 files |
| **Total to Review** | 16 files |

---

## 🎯 Recommended Actions

### Immediate Deletion (Safe)
Delete these 12 files immediately as they're confirmed unused:
```bash
# Theme
rm lib/core/common/theme/theme.dart

# Widgets
rm lib/core/common/widgets/app_textfield.dart
rm lib/core/common/widgets/top_appbar_widgets/admin_top_bar_widget.dart

# Models
rm lib/core/models/request_model/category/create_category_request.dart
rm lib/core/models/request_model/payment/submit_payment_request.dart

# Admin Features
rm lib/features/admin/menu/views/widgets/file_picker_widget.dart
rm lib/features/admin/orders/views/widgets/order_pagging_widget.dart

# User Features
rm lib/features/jarro_user/add_cart/widget/order_summry_widgets.dart
rm lib/features/jarro_user/notifications/controller/fmc_controller.dart
rm "lib/features/jarro_user/user payment/services/qr_code_service_web.dart"
rm lib/features/jarro_user/user_invoice/invoice_share_utils.dart

# Services
rm lib/services/syncing/app_database.dart
```

### Manual Review Required
Check these 4 files to confirm they're not needed:
1. `dashboard.dart` - Likely replaced by `admin_dashboard.dart`
2. `successful_dialogbox.dart` - Check cart flow
3. `notification_permission.dart` - Check notification flow
4. `order_status_dialog.dart` - Check order status updates

---

## 📝 Notes

- Analysis performed by scanning all `.dart` files in `lib/` directory
- Checked both direct imports and barrel exports (`exports.dart`)
- Generated files (`.g.dart`) are excluded from deletion recommendations
- Entry points (`main.dart`, `firebase_options.dart`) are protected

**Total Dart Files in Project:** 237 files  
**Unused Percentage:** ~6.7% (16/237)

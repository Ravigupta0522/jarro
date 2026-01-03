# Notification Count System - Documentation

## Overview
This system provides a unified way to display unread notification counts on both the admin and user sides of the application. The notification count is fetched from the API and displayed as a badge on the notification icon.

## Components

### 1. NotificationCountController
**Location**: `lib/core/common/controllers/notification_count_controller.dart`

A common controller that manages the unread notification count for both admin and user modes.

**Features**:
- Fetches unread count from API using mobile number
- Auto-refreshes every 30 seconds
- Provides manual refresh functionality
- Supports marking notifications as read
- Works for both admin and user modes

**Key Methods**:
```dart
// Fetch unread count from API
await controller.fetchUnreadCount();

// Manually refresh count
await controller.refreshCount();

// Mark notifications as read (decrease count)
controller.markAsRead(count: 1);

// Reset count to zero
controller.resetCount();
```

**Observable Properties**:
```dart
controller.unreadCount.value  // Current unread count (RxInt)
controller.isLoading.value    // Loading state (RxBool)
```

### 2. NotificationIconWithBadge Widget
**Location**: `lib/core/common/widgets/notification_icon_with_badge.dart`

A reusable widget that displays a notification icon with an unread count badge.

**Features**:
- Displays notification icon
- Shows badge with unread count
- Badge auto-hides when count is 0
- Shows "99+" for counts over 99
- Customizable colors and sizes

**Usage**:
```dart
NotificationIconWithBadge(
  onTap: () => navigateToNotifications(),
  iconColor: AppColors.primary,      // Optional
  badgeColor: AppColors.red,         // Optional
  iconSize: 24,                      // Optional
)
```

### 3. Integration Points

#### Admin Side
**File**: `lib/core/common/widgets/top_appbar_widgets/admin_top_bar_widget.dart`

The admin header now displays the notification icon with badge:
```dart
NotificationIconWithBadge()
```

#### User Side
**File**: `lib/core/common/widgets/top_appbar_widgets/user_notification_icon.dart`

The user notification icon has been updated to use the badge:
```dart
class UserNotificationIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return NotificationIconWithBadge(
      onTap: () => Get.to(() => const NotificationScreen()),
    );
  }
}
```

## API Integration

### Endpoint
```
GET /api/public/notifications/unread-count
```

### Query Parameters
- `mobileNumber` (required): User's mobile number

### Response Format
```json
{
  "success": true,
  "message": "Success message",
  "data": {
    "unreadCount": 5,
    "mobileNumber": "88744327867"
  }
}
```

### API Service Method
**Location**: `lib/services/network/api_service.dart`

```dart
@GET("/api/public/notifications/unread-count")
Future<CountNotification> getUnreadNotificationCount({
  @Query("mobileNumber") required String mobileNumber,
});
```

## Initialization

The `NotificationCountController` is automatically initialized in the `DashboardController`:

**File**: `lib/features/admin/dashboard/dashboard_controller.dart`

```dart
initializeController() {
  if (prmData == null) {
    Get.put(AdminSocketService(), permanent: true);
  } else {
    Get.put(UserSocketService(), permanent: true);
  }
  // Initialize notification count controller for both admin and user
  Get.put(NotificationCountController(), permanent: true);
}
```

This ensures the controller is available throughout the app lifecycle.

## How It Works

1. **App Startup**:
   - `DashboardController` initializes
   - `NotificationCountController` is created as a permanent controller
   - Controller fetches initial unread count using user's mobile number

2. **Auto-Refresh**:
   - Every 30 seconds, the controller automatically fetches updated count
   - This keeps the badge up-to-date without user interaction

3. **Display**:
   - `NotificationIconWithBadge` widget observes `unreadCount`
   - When count > 0, badge is displayed
   - When count = 0, badge is hidden
   - Badge shows "99+" for counts over 99

4. **User Interaction**:
   - User taps notification icon
   - Navigates to notification screen
   - Can manually mark notifications as read
   - Badge updates accordingly

## Customization

### Change Auto-Refresh Interval
Edit `notification_count_controller.dart`:
```dart
void _startAutoRefresh() {
  // Change 30 to desired seconds
  Future.delayed(const Duration(seconds: 30), () {
    if (!isClosed) {
      fetchUnreadCount();
      _startAutoRefresh();
    }
  });
}
```

### Customize Badge Appearance
When using the widget:
```dart
NotificationIconWithBadge(
  iconColor: Colors.blue,        // Change icon color
  badgeColor: Colors.orange,     // Change badge color
  iconSize: 28,                  // Change icon size
)
```

### Add Click Handler
```dart
NotificationIconWithBadge(
  onTap: () {
    // Your custom logic
    Get.to(() => YourNotificationScreen());
  },
)
```

## Troubleshooting

### Badge Not Showing
1. Check if mobile number is available: `authController.user.value?.mobile`
2. Verify API is returning correct response
3. Check console for debug messages: `NotificationCountController: ...`

### Count Not Updating
1. Verify auto-refresh is working (check debug logs every 30 seconds)
2. Manually call `controller.refreshCount()`
3. Check if controller is properly initialized

### Mobile Number Not Found
The controller requires the user to be logged in with a mobile number. If `authController.user.value?.mobile` is null, the API call won't be made.

## Future Enhancements

Potential improvements:
1. Real-time updates via WebSocket
2. Different badge colors based on notification priority
3. Sound/vibration on new notifications
4. Notification categories with separate counts
5. Mark all as read functionality
6. Notification history with pagination

## Testing

To test the notification system:

1. **Manual Test**:
```dart
final controller = Get.find<NotificationCountController>();
await controller.fetchUnreadCount();
print('Unread count: ${controller.unreadCount.value}');
```

2. **Simulate Notifications**:
```dart
// Manually set count for testing
controller.unreadCount.value = 5;
```

3. **Test Mark as Read**:
```dart
controller.markAsRead(count: 1);
// Count should decrease by 1
```

## Notes

- The controller uses the mobile number from `AuthController.user.value.mobile`
- Both admin and user modes use the same controller
- The controller is initialized as permanent, so it persists throughout the app lifecycle
- Auto-refresh runs in the background and stops when controller is closed
- All API errors are logged but not shown to the user to avoid disrupting UX

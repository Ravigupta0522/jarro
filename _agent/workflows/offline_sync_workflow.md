---
description: How our Offline Sync mechanism works in JArro
---

# JArro Offline Sync Workflow

This document explains the step-by-step process used to achieve offline-first data fetching and synchronization using Sembast.

## 1. Directory Structure
- `lib/services/local_db_service.dart`: Singleton for Sembast database operations.
- `lib/core/common/controllers/sync_controller.dart`: Global state for connectivity and sync status.
- `lib/core/common/widgets/top_appbar_widgets/sync_icon_widget.dart`: Visual indicator for sync states.

## 2. Sync States (SyncStatus)
- **`synced`**: Fresh data from the server is displayed.
- **`partiallySynced`**: Local/Cached data is displayed while fetching.
- **`syncing`**: API call is in progress.
- **`offline`**: Network is down; showing cached data.

## 3. Data Fetching Workflow (Example: Dashboard)

### Function: `fetchInventory()` (in DashboardController)

1. **Initialize Sync Tracking**: 
   - Get instance of `SyncController`.
2. **Attempt Local Load**:
   - Call `LocalDatabaseService.instance.getInventory()`.
   - If data exists:
     - Update `inventoryData` (Rx).
     - Set `syncController.setStatus(SyncStatus.partiallySynced)`.
3. **Execute Network Fetch**:
   - Check `syncController.isOnline`.
   - If online:
     - Set `syncController.setStatus(SyncStatus.syncing)`.
     - Request data from `apiService.getInventory()`.
     - On Success:
       - Update `inventoryData` (Rx).
       - Call `LocalDatabaseService.instance.saveInventory(response.toJson())`.
       - Set `syncController.setStatus(SyncStatus.synced)`.
4. **Error Handling**:
   - If API fails or is unreachable:
     - Keep current UI data (if loaded from local).
     - Set `syncController.setStatus(SyncStatus.offline)`.

## 4. Key Functions Used

### LocalDatabaseService (Sembast)
- `saveInventory(Map<String, dynamic> data)`: Persists data into the 'inventory' store.
- `getInventory()`: Retrieves the last saved inventory record.
- `saveAnalyticsDashboard(Map<String, dynamic> data)`: Persists analytics summary.
- `getAnalyticsDashboard()`: Retrieves the last cached analytics summary.

### SyncController (Connectivity)
- `setStatus(SyncStatus status)`: Updates the global sync indicator.
- `isOnline`: Boolean observable tracking network connectivity.
- `Connectivity().onConnectivityChanged`: Stream listener for real-time network changes.

## 5. UI Integration
- Add `SyncIconWidget()` to any App Bar to provide user feedback.
- Uses `Obx` to react immediately to `SyncController` state changes.

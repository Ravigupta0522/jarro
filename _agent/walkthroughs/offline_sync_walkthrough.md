# JArro Offline Sync Walkthrough

This document details how the offline-first synchronization mechanism is achieved in **JArro** using **Sembast** and **GetX**.

## 🏗️ Core Architecture

The system relies on four main pillars:

1.  **`LocalDatabaseService`**: A singleton service managing the Sembast database (NoSQL). It handles file-based storage on Mobile/Desktop (`sembast_io`) and IndexedDB on Web (`sembast_web`).
2.  **`SyncController`**: A global GetX controller that monitors network connectivity using `connectivity_plus` and tracks the current synchronization state.
3.  **`SyncStatus` Enum**: Defines the states: `synced`, `partiallySynced`, `syncing`, and `offline`.
4.  **`SyncIconWidget`**: A reactive UI component placed in the AppBar to provide real-time feedback to the user.

---

## 🔄 Data Fetching Logic (Dashboard Example)

The logic is encapsulated in the `fetchInventory()` method within `DashboardController`.

### 1. Initial Local Load
```dart
final localData = await LocalDatabaseService.instance.getInventory();
if (localData != null) {
  inventoryData(GetInventoryResponse.fromJson(localData));
  syncController.setStatus(SyncStatus.partiallySynced);
}
```
*   **Goal**: Show data to the user within milliseconds.
*   **Outcome**: User sees cached data; status icon turns **Orange** (Partially Synced).

### 2. Network Synchronization
```dart
if (syncController.isOnline) {
  syncController.setStatus(SyncStatus.syncing);
  final response = await apiService.getInventory();
  inventoryData(response);
  
  // Save to local for future offline use
  await LocalDatabaseService.instance.saveInventory(response.toJson());
  syncController.setStatus(SyncStatus.synced);
}
```
*   **Goal**: Fetch fresh data and update the cache.
*   **Outcome**: UI updates with latest numbers; status icon turns **Green** (Synced).

---

## 📡 Connectivity Monitoring

The `SyncController` listens to the device's connectivity stream:

```dart
Connectivity().onConnectivityChanged.listen((result) {
  bool connected = result.any((r) => r != ConnectivityResult.none);
  _isOnline.value = connected;
  if (!connected) {
     _status.value = SyncStatus.offline; // Icon turns Red
  }
});
```

---

## 💾 Sembast Storage Strategy

Data is stored in "Stores" analogous to tables in SQL.
*   **`inventory` store**: Stores dashboard metrics, category lists, and table lists.
*   **`analytics` store**: Stores graphs, trends, and performance data.

Example of saving data:
```dart
Future<void> saveInventory(Map<String, dynamic> data) async {
  final db = await database;
  await _inventoryStore.record('dashboard_inventory').put(db, data);
}
```

---

## 🎨 UI Feedback

The `SyncIconWidget` reacts to `SyncController.status` and displays the appropriate icon:

| Status | Icon | Color | Meaning |
| :--- | :--- | :--- | :--- |
| `synced` | `cloud_done` | Green | Data is fresh from server. |
| `partiallySynced` | `cloud_queue` | Orange | Showing local data, sync pending. |
| `syncing` | `CircularProgress` | Primary | Fetching from API. |
| `offline` | `cloud_off` | Red | No internet, showing cached data. |

---

## 🚿 Data Sanitization

On logout, the local database must be cleared to prevent data leaked between different restaurant accounts:

```dart
Future<void> clearAll() async {
  final db = await database;
  await _inventoryStore.delete(db);
  await _analyticsStore.delete(db);
}
```

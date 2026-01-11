# Discount Field - Fixed Grand Total Update Issue

## Problem
Discount functionality was not updating the grand total when discount value was changed.

## Root Cause
The `CompactTextField` widget didn't have an `onChanged` callback, so when the user typed a discount value, the `controller.updateCharges()` method wasn't being called to recalculate the grand total.

## Solution
Replaced `CompactTextField` with a standard `TextField` that includes an `onChanged` callback.

## Changes Made

### 1. Replaced CompactTextField
**Before:**
```dart
CompactTextField(
  controller: controller.discountCtrl,
  labelText: "",
  // No onChanged callback available
)
```

**After:**
```dart
TextField(
  controller: controller.discountCtrl,
  onChanged: (_) => controller.updateCharges(), // ✅ Added this!
  decoration: InputDecoration(
    // Same styling as CompactTextField
  ),
)
```

### 2. Key Addition
```dart
onChanged: (_) => controller.updateCharges()
```
This callback triggers whenever the user types in the discount field, which:
1. Calls `controller.updateCharges()`
2. Updates `controller.refreshTrigger.value`
3. Forces the Obx widget to rebuild
4. Recalculates and displays the new grand total

### 3. Removed Unused Import
Removed the `CompactTextField` import since we're now using TextField directly.

## How It Works Now

1. **User types discount value** → `onChanged` fires
2. **`controller.updateCharges()` called** → `refreshTrigger++`
3. **Obx widget rebuilds** → Wraps the charges section
4. **`_calculateGrandTotal()` re-runs** → New total calculated
5. **Grand total updates** → User sees new value immediately

## Testing Scenarios

### Amount Discount
```
Subtotal: ₹1000
Discount: 100 (₹)
Grand Total: ₹900 ✅
```

### Percentage Discount
```
Subtotal: ₹1000
Discount: 10 (%)
Grand Total: ₹900 ✅
```

### Real-time Updates
```
User types: 5 → Grand Total updates
User types: 50 → Grand Total updates again
User types: 500 → Grand Total updates again
```

## Files Modified

1. **create_invoice.dart**
   - Replaced `CompactTextField` with `TextField`
   - Added `onChanged: (_) => controller.updateCharges()`
   - Removed unused import

## Result

✅ **Discount field now works perfectly!**
- Grand total updates in real-time as you type
- Both ₹ and % modes work correctly
- Dropdown type change also triggers recalculation
- Smooth user experience with immediate feedback

## Technical Details

The charges section is wrapped in `Obx()` which watches `controller.refreshTrigger.value`. When `updateCharges()` is called, it increments this value, causing the entire section to rebuild with the new calculated grand total.

```dart
Widget _chargesSection() {
  return Obx(() {
    controller.refreshTrigger.value; // Watches this
    // ... calculations ...
    _grandTotal(_calculateGrandTotal()); // Recalculates
  });
}
```

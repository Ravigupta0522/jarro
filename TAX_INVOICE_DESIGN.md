# Invoice Layout Update - Tax Invoice Design

## Changes Made

### 1. **Title Change**
- **Before**: "Create Invoice"
- **After**: "Tax Invoice"

### 2. **Layout Reorganization**
Changed from vertical stacked layout to side-by-side layout:

**Before:**
```
[Header]
[User Info]
[Order Info]
[Menu Items - Full Width]
[Charges Summary - Full Width]
[Payment]
```

**After:**
```
[Header]
[User Info]
[Order Info]
[Menu Items (60%)] | [Charges Summary (40%)]
                    | [Payment]
```

### 3. **Menu Items Section**

**Design Updates:**
- Clean table layout with border
- Grey header with "Menu Items", "Variants", "Qty", "Price" labels
- Simple rows with dividers (no individual cards)
- Read-only display (removed editable fields)
- Minimal styling for cleaner look

**Before:**
- Individual cards for each item
- Editable quantity and price fields
- Heavy styling with backgrounds

**After:**
- Simple table rows
- Clean dividers between items
- Text-only display
- Professional table appearance

### 4. **Charges Summary Section**

**Design Updates:**
- Card-style container with border
- Grey header with "Charges Summary" title
- All charges inside padded container
- Includes:
  - Subtotal
  - CGST/SGST (if applicable)
  - Service Charge (if applicable)
  - Table Charge (if applicable)
  - Discount field with ₹/% dropdown
  - Grand Total (highlighted)

**Layout:**
```
┌─────────────────────────┐
│ Charges Summary         │ ← Grey header
├─────────────────────────┤
│ Subtotal         45.00  │
│ CGST (9%)         4.05  │
│ SGST (9%)         4.05  │
│ Service Charge   10.00  │
│ Discount    [  ] [₹ ▼] │
│ ─────────────────────── │
│ Total :          50.00  │ ← Bold/highlighted
└─────────────────────────┘
```

### 5. **Field Order Change**

**Before:**
```
Row 1: Order No, Invoice ID
Row 2: Name, Mobile
Row 3: Table Number
```

**After:**
```
Row 1: Name, Mobile, Table Number
Row 2: Order No, Invoice ID (swapped)
```

## Visual Improvements

✅ **Side-by-Side Layout** - Better space utilization
✅ **Clean Table Design** - Professional menu items display
✅ **Card-Style Summary** - Organized charges section
✅ **Consistent Headers** - Grey background for all section titles
✅ **Better Hierarchy** - Clear visual separation of sections

## Code Structure

### Layout Structure
```dart
Row(
  children: [
    Expanded(
      flex: 3,
      child: _itemsSection(), // Menu Items table
    ),
    Expanded(
      flex: 2,
      child: Column([
        _chargesSection(), // Charges card
        _paymentSection(), // Payment dropdown
      ]),
    ),
  ],
)
```

### Items Section
```dart
Container(
  border: Border.all(),
  child: Column([
    _itemsHeader(), // Grey header
    _itemsList(),   // Simple rows
  ]),
)
```

### Charges Section
```dart
Container(
  border: Border.all(),
  child: Column([
    Header('Charges Summary'), // Grey header
    Padding(
      child: Column([
        Subtotal,
        Charges,
        Discount,
        Grand Total,
      ]),
    ),
  ]),
)
```

## Files Modified

- **create_invoice.dart**
  - Changed title to "Tax Invoice"
  - Reorganized layout to side-by-side
  - Updated items section to table format
  - Updated charges section to card format
  - Swapped user info and order info positions
  - Removed editable fields from items list

## Result

The invoice now has a professional, clean design matching the reference image:
- Tax Invoice title
- Side-by-side layout for better space usage
- Clean table for menu items
- Card-style charges summary
- Professional and organized appearance! 🎉

# VFoods Admin Panel - Design Style Guide

## 📋 Overview
This document defines the consistent design system used across all admin screens in the VFoods application. Follow these guidelines strictly to maintain visual consistency.

---

## 🎨 Typography Hierarchy

### Main Heading (Section Titles)
- **Style:** `f16BoldBlack`
- **Size:** 16px
- **Weight:** Bold (700)
- **Color:** `AppColors.black`
- **Usage:** Section titles like "Orders Management", "Inventory Management", "Sales Summary"
- **Example Locations:**
  - Dashboard section titles
  - Main screen headings

### Sub Heading (Card Titles)
- **Style:** `f14BoldBlack`
- **Size:** 14px
- **Weight:** Bold (700)
- **Color:** `AppColors.black`
- **Usage:** Card titles, subsection headings
- **Example Locations:**
  - "Revenue Breakdown" in sales cards
  - Card headers

### Label Text (Small Labels)
- **Style:** `f12RegularGrey`
- **Size:** 12px
- **Weight:** Regular (400)
- **Color:** `AppColors.grey`
- **Usage:** Small descriptive text, subtitles, helper text
- **Example Locations:**
  - "Overview of Performance" subtitle
  - Card status labels (e.g., "Pending", "Preparing")

### Label Text (Medium Labels)
- **Style:** `f13RegularGrey` or `f14RegularGrey`
- **Size:** 13-14px
- **Weight:** Regular (400)
- **Color:** `AppColors.grey` or `AppColors.textSecondary`
- **Usage:** Form labels, breakdown row labels
- **Example Locations:**
  - "Sub Total", "Applied Charges", "Discount" labels
  - Metric card titles

### Emphasized Label
- **Style:** `f12SemiboldGrey`
- **Size:** 12px
- **Weight:** SemiBold (600)
- **Color:** `AppColors.textSecondary`
- **Usage:** Order card status labels
- **Example Locations:**
  - Order status text in cards

### Primary Values (Large Numbers)
- **Style:** `f18BoldBlack` or `f20BoldBlack` (with fontSize override to 22)
- **Size:** 18-22px
- **Weight:** Bold (700)
- **Color:** Dynamic (based on context - can be colored)
- **Usage:** Main metric values, counts
- **Example Locations:**
  - Order count numbers
  - Dashboard metric values

### Secondary Values (Medium Numbers)
- **Style:** `f16BoldBlack`
- **Size:** 16px
- **Weight:** Bold (700)
- **Color:** `AppColors.black`
- **Usage:** Summary metric values
- **Example Locations:**
  - Total Revenue, Total Orders, Avg Order Value

### Breakdown Values
- **Style:** `f14BoldBlack`
- **Size:** 14px
- **Weight:** Bold (700)
- **Color:** `AppColors.black` (or `Colors.red` for destructive values like discounts)
- **Usage:** Revenue breakdown amounts
- **Example Locations:**
  - Sub Total, Applied Charges, Discount amounts

---

## 🎨 Color Palette

### Text Colors
- **Primary Text:** `AppColors.black` (#000000)
- **Secondary Text:** `AppColors.textSecondary` (#6B7280)
- **Grey Text:** `AppColors.grey` (#616161)
- **White Text:** `AppColors.white` (#FFFFFF)

### Status Colors
- **Pending:** `AppColors.purple` (#7646F1) with background `AppColors.purple500.withOpacity(0.1)`
- **Preparing:** `AppColors.orange` (RGB 206, 58, 30) with background `AppColors.amber50`
- **Ready:** `AppColors.dangerRed` (#FF3B30) with background `AppColors.dangerRed.withOpacity(0.1)`
- **Delivered:** `AppColors.accentBlue` (#00AEEF) with background `AppColors.accentBlue.withOpacity(0.1)`
- **Completed:** `AppColors.successGreen` (#28A745) with background `AppColors.successGreen.withOpacity(0.1)`
- **Cancelled:** `AppColors.red` (#b00020) with background `AppColors.red.withOpacity(0.1)`

### Dashboard Metric Colors
- **Pending:** `Color(0xFFF97316)` (Orange)
- **Preparing:** `Color(0xFF3B82F6)` (Blue)
- **Ready:** `Color(0xFFA855F7)` (Purple)
- **Delivered:** `Color(0xFF22C55E)` (Green)
- **Completed:** `Color(0xFF64748B)` (Slate)
- **Cancelled:** `Color(0xFF64748B)` (Slate)

### Background Colors
- **Surface/Card Background:** `AppColors.white` or `Colors.white`
- **App Background:** `AppColors.white`
- **Icon Background:** `AppColors.background` (#F3F4F6)

---

## 📦 Card Design System

### Card Container
```dart
decoration: BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(10),  // Standard: 10px
  border: Border.all(
    color: AppColors.border,  // or Colors.grey.withOpacity(0.2)
    width: 1,                 // Standard: 1px
  ),
  boxShadow: [
    BoxShadow(
      color: AppColors.black.withOpacity(0.02),
      blurRadius: 4,
      offset: Offset(0, 2),
    )
  ],
)
```

### Card Hover State
```dart
border: Border.all(
  color: isHovered ? color.withOpacity(0.5) : AppColors.border,
  width: isHovered ? 1.5 : 1,
),
boxShadow: [
  BoxShadow(
    color: AppColors.black.withOpacity(isHovered ? 0.08 : 0.02),
    blurRadius: isHovered ? 10 : 4,
    offset: Offset(0, isHovered ? 4 : 2),
  )
]
```

### Card Selected State
```dart
border: Border.all(
  color: isSelected ? color.withOpacity(0.5) : AppColors.border,
  width: isSelected ? 1.5 : 1,
)
```

### Large Card (Sales/Dashboard Cards)
```dart
decoration: BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(16),  // Larger cards: 16px
  border: Border.all(
    color: Colors.grey.shade300,
    width: 1,
  ),
)
```

---

## 📐 Spacing Guidelines

### Vertical Spacing
- **Extra Small:** `verticalSpace2` (2px) - Between label and value
- **Small:** `verticalSpace4` or `verticalSpace5` (4-5px) - Between subtitle and content
- **Medium:** `verticalSpace8` (8px) - Between section title and content (desktop)
- **Large:** `verticalSpace10` (10px) - Between major sections
- **Extra Large:** `verticalSpace12` (12px) - Between cards
- **Section Gap:** `verticalSpace15` or `verticalSpace20` (15-20px) - Between major sections

### Horizontal Spacing
- **Small:** `horizontalSpace10` (10px) - Between card elements
- **Medium:** `horizontalSpace12` (12px) - Between metrics
- **Large:** `horizontalSpace16` (16px) - Between major card sections

### Card Padding
- **Small Cards:** `EdgeInsets.all(12)` or `EdgeInsets.only(left: 15, right: 10, top: 10, bottom: 10)`
- **Large Cards:** `EdgeInsets.all(20)`
- **Screen Padding:** `EdgeInsets.symmetric(horizontal: 20, vertical: 12)`

---

## 🎯 Border Specifications

### Standard Border
- **Color:** `AppColors.border` (#E5E7EB) or `Colors.grey.withOpacity(0.2)` or `Colors.grey.shade300`
- **Width:** `1px`
- **Radius:** `10px` (small cards) or `16px` (large cards)

### Hover Border
- **Color:** `color.withOpacity(0.5)` (accent color)
- **Width:** `1.5px`

### Selected Border
- **Color:** `color.withOpacity(0.5)` (accent color)
- **Width:** `1.5px`

### Color Bar (Order Cards)
- **Width:** `5px`
- **Position:** Left edge
- **Color:** Status-specific accent color

---

## 🎨 Icon Specifications

### Icon Container
- **Size:** `40px × 40px` (dashboard metrics) or `18px` (order cards)
- **Background:** `color.withOpacity(0.1)` (status color with 10% opacity)
- **Border Radius:** `10px` (dashboard) or `6px` (order cards)
- **Icon Size:** `20px` (dashboard) or `18px` (order cards)
- **Icon Color:** Status-specific accent color or `AppColors.textSecondary`

---

## 📱 Responsive Considerations

### Desktop vs Mobile
- **Section Title Spacing:** Desktop uses `verticalSpace8`, Mobile uses `verticalSpace5`
- **Section Gap:** Desktop uses `verticalSpace20`, Mobile uses `verticalSpace15`
- **Card Width:** Order cards are `160px` on desktop, `135px` on mobile
- **Font Sizes:** Some screens use conditional sizing (e.g., `Helpers.isDesktop ? f16BoldBlack : f14BoldBlack`)

---

## ✅ Quick Reference Table

| Element | Font Style | Size | Weight | Color |
|---------|-----------|------|--------|-------|
| Section Title | f16BoldBlack | 16px | Bold (700) | Black |
| Card Title | f14BoldBlack | 14px | Bold (700) | Black |
| Subtitle | f12RegularGrey | 12px | Regular (400) | Grey |
| Label | f14RegularGrey | 14px | Regular (400) | Grey/TextSecondary |
| Small Label | f12SemiboldGrey | 12px | SemiBold (600) | TextSecondary |
| Large Value | f18BoldBlack / f20BoldBlack | 18-22px | Bold (700) | Dynamic |
| Medium Value | f16BoldBlack | 16px | Bold (700) | Black |
| Small Value | f14BoldBlack | 14px | Bold (700) | Black |

| Card Property | Value |
|--------------|-------|
| Border Radius (Small) | 10px |
| Border Radius (Large) | 16px |
| Border Color | AppColors.border / Colors.grey.shade300 |
| Border Width | 1px (normal), 1.5px (hover/selected) |
| Shadow Blur | 4px (normal), 10px (hover) |
| Shadow Offset | (0, 2) normal, (0, 4) hover |
| Shadow Opacity | 0.02 (normal), 0.08 (hover) |

---

## 📝 Implementation Notes

1. **Always use predefined text styles** from `textstyle.dart` - avoid creating custom TextStyle objects
2. **Use AppColors constants** - never hardcode color values
3. **Follow the spacing system** - use predefined spacing widgets (verticalSpace*, horizontalSpace*)
4. **Maintain border consistency** - use the standard border specifications
5. **Apply hover effects** - use HoverWidget for interactive cards
6. **Use proper color opacity** - background colors should use `.withOpacity(0.1)` for status colors
7. **Responsive design** - check `Helpers.isDesktop` and `Helpers.isMobile` for conditional styling

---

## 🔄 Last Updated
February 3, 2026

---

**Note:** This style guide is based on the current implementation in:
- `lib/features/admin/orders/views/admin_orders_widgets.dart`
- `lib/features/admin/dashboard/views/widgets/dashboard_widget.dart`
- `lib/features/admin/orders/views/widgets/order_card_widget.dart`
- `lib/features/admin/dashboard/views/widgets/dashboard_metric_card.dart`
- `lib/features/admin/dashboard/views/widgets/sales_trend_card.dart`

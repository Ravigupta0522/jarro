/// Example usage of EmptyStateWidget
///
/// This file demonstrates different ways to use the EmptyStateWidget
/// throughout the application.

import 'package:vfoods/core/helpers/exports.dart';

class EmptyStateExamples {
  /// Example 1: Basic usage with default icon
  Widget basicExample() {
    return const EmptyStateWidget(
      title: 'No Menu Items Found',
      subtitle: 'Start by adding your first menu item to get started',
    );
  }

  /// Example 2: With custom image from assets
  Widget customImageExample() {
    return const EmptyStateWidget(
      imagePath: 'assets/icons/logo.png',
      title: 'No Orders Yet',
      subtitle: 'Your orders will appear here once customers start ordering',
      imageWidth: 180,
      imageHeight: 180,
    );
  }

  /// Example 3: Only title, no subtitle
  Widget titleOnlyExample() {
    return const EmptyStateWidget(
      title: 'No Categories Found',
    );
  }

  /// Example 4: Custom sizes
  Widget customSizeExample() {
    return const EmptyStateWidget(
      title: 'No Feedback Available',
      subtitle: 'Customer feedback will be displayed here',
      imageWidth: 250,
      imageHeight: 250,
    );
  }

  /// Example 5: For reservations
  Widget reservationsExample() {
    return const EmptyStateWidget(
      title: 'Table for... no one? 🍽️',
      subtitle: 'We double-checked—still no reservations.',
    );
  }

  /// Example 6: For tables
  Widget tablesExample() {
    return const EmptyStateWidget(
      title: 'No Tables Available',
      subtitle: 'Add tables to start managing your restaurant seating',
    );
  }

  /// Example 7: For analytics/reports
  Widget analyticsExample() {
    return const EmptyStateWidget(
      title: 'No Data Available',
      subtitle: 'Analytics data will appear once you have some activity',
    );
  }
}

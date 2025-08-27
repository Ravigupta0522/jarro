import 'package:flutter/material.dart';
import 'package:vfoods/core/common/theme/textstyle.dart';
import 'package:vfoods/core/common/widgets/sizebox.dart';

class SuccessfulOrdrDialogbox extends StatelessWidget {
  const SuccessfulOrdrDialogbox({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "😍",
              style: TextStyle(fontSize: 60),
            ),
            verticalSpace20,
            const Text(
              "Successful Order Placed",
              style: f18BoldGreen,
            ),
            verticalSpace10,
            const Text(
              "Enjoy your meal!\nSee you in the next order :)",
              textAlign: TextAlign.center,
              style: f14RegularBlack,
            ),
            verticalSpace20,
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text("OK", style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Example usage
void showSuccessfulOrdrDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => const SuccessfulOrdrDialogbox(),
  );
}

import 'dart:async';
import '../../../../core/helpers/exports.dart';

class QrCodeSectionWithTimer extends StatefulWidget {
  const QrCodeSectionWithTimer({super.key});

  @override
  State<QrCodeSectionWithTimer> createState() => _QrCodeSectionWithTimerState();
}

class _QrCodeSectionWithTimerState extends State<QrCodeSectionWithTimer> {
  static const int initialSeconds = 300; // 5 minutes
  int secondsLeft = initialSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsLeft > 0) {
        setState(() {
          secondsLeft--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get timerText {
    final minutes = (secondsLeft ~/ 60).toString().padLeft(2, '0');
    final seconds = (secondsLeft % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.grey300),
              ),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      Assets.icons.qr.path,
                      width: 200,
                      height: 200,
                      fit: BoxFit.fill,
                    ),
                  ),
                  verticalSpace10,
                  const Text(
                    'Scan with Google Pay, PhonePe, or any UPI App',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.grey600),
                  ),
                ],
              ),
            ),
            verticalSpace10,
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.timer, size: 16, color: AppColors.red),
                horizontalSpace5,
                Text('QR expires in $timerText', style: f14BoldRed),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

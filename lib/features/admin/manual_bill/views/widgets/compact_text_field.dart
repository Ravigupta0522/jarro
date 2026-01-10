import 'package:vfoods/core/helpers/exports.dart';

class CompactTextField extends StatelessWidget {
  final TextEditingController controller;
  final String labelText;
  final TextInputType? keyboardType;
  final int? maxLength;
  final String? prefixText;
  final List<TextInputFormatter>? inputFormatters;
  final EdgeInsetsGeometry? contentPadding;

  const CompactTextField({
    super.key,
    required this.controller,
    required this.labelText,
    this.keyboardType,
    this.maxLength,
    this.prefixText,
    this.inputFormatters,
    this.contentPadding,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLength: maxLength,
      style: f12RegularBlack,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        labelText: labelText,
        labelStyle: f12RegularGrey,
        prefixText: prefixText,
        prefixStyle: f12RegularBlack,
        counterText: maxLength != null ? "" : null,
        contentPadding: contentPadding ??
            const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 15,
            ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
        isDense: true,
      ),
    );
  }
}

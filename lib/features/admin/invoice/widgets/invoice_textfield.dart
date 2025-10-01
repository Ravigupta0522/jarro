import '../../../../core/helpers/exports.dart';

class InvoiceField extends StatelessWidget {
  final String? title;
  final TextEditingController controller;
  final bool readOnly;
  final TextAlign textAlign;
  final double fontSize;
  final Color? fillColor;
  final FontWeight? fontWeight;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  const InvoiceField({
    super.key,
    this.title,
    required this.controller,
    this.readOnly = false,
    this.textAlign = TextAlign.start,
    this.fontSize = 14,
    this.fillColor = AppColors.black87,
    this.fontWeight = FontWeight.w400,
    this.onChanged,
    this.keyboardType,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          Text(title!, style: f14BoldBlack.copyWith(color: AppColors.black60)),
          verticalSpace5,
        ],
        TextField(
          controller: controller,
          readOnly: readOnly,
          textAlign: textAlign,
          style: TextStyle(
            fontSize: fontSize,
            color: fillColor,
            fontWeight: fontWeight,
          ),
          onChanged: onChanged,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          decoration: InputDecoration(
            isDense: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
            border: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.grey.shade400, width: 0.8),
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.grey.shade400, width: 0.8),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.blue.shade400, width: 1),
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:vfoods/core/helpers/exports.dart';

class AppTextField extends StatefulWidget {
  final bool capitalizeFirstLetter;
  final TextEditingController? textEditingController;
  final Function(String)? onTextChanged;
  final Function()? onEditComplete;
  final Function()? onSuffixIconPressed;
  final String? Function(String?)? onValidate;
  final bool isObscureText;
  final IconData? suffixIcon;
  final IconData? prefixIcon;
  final FocusNode? focusNode;
  final List<TextInputFormatter>? textInputFormatters;
  final BorderSide? enabledBorder;
  final Widget? suffixImage;
  final TextInputType? keyboardType;
  final int? textMaxLength;
  final TextAlign textAlign;
  final String? errorText;
  final InputDecoration? inputDecoration;
  final bool? enabled;
  final String titleText;
  final String? hintText;
  final String? labelText;
  final TextStyle hintStyle;
  final String? semanticLabel;
  final bool isShowErrorBorder;
  final bool autocorrect;
  final TextCapitalization textCapitalization;
  final Color fillColor;
  final Color? suffixIconColor;
  final bool autoFocus;
  final bool enableSuggestions;
  final bool showSuccessBorder;
  final bool readOnly;
  final TextStyle? labelStyle;
  final TextStyle? errorStyle;
  final TextStyle? style;
  final TextInputAction? textInputAction;
  final bool isRequired;
  final int? maxLines;
  final GestureTapCallback? onTap;
  final EdgeInsetsGeometry? contentPadding;
  final EdgeInsets? scrollPadding;

  const AppTextField({
    super.key,
    this.textEditingController,
    this.isRequired = true,
    this.onTextChanged,
    this.onEditComplete,
    this.isObscureText = false,
    this.onValidate,
    this.suffixIcon,
    this.prefixIcon,
    this.onSuffixIconPressed,
    this.focusNode,
    this.textInputFormatters,
    this.enabledBorder,
    this.suffixImage,
    this.keyboardType = TextInputType.text,
    this.textMaxLength,
    this.textAlign = TextAlign.start,
    this.errorText,
    this.inputDecoration,
    this.enabled,
    this.titleText = '',
    this.hintText,
    this.labelText,
    this.isShowErrorBorder = false,
    this.autocorrect = true,
    this.semanticLabel = 'InputText',
    this.textCapitalization = TextCapitalization.none,
    this.fillColor = AppColors.textBackgroundColor,
    this.suffixIconColor = AppColors.black,
    this.autoFocus = false,
    this.enableSuggestions = true,
    this.showSuccessBorder = false,
    this.readOnly = false,
    this.hintStyle = f14RegularLightGrey,
    this.labelStyle,
    this.errorStyle,
    this.style,
    this.textInputAction,
    this.maxLines,
    this.onTap,
    this.contentPadding,
    this.scrollPadding,
    this.capitalizeFirstLetter = false,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  List<TextInputFormatter>? get _effectiveFormatters {
    final formatters = widget.textInputFormatters ?? [];
    if (widget.capitalizeFirstLetter) {
      return [...formatters, FirstLetterCapitalFormatter()];
    }
    return formatters.isEmpty ? null : formatters;
  }

  @override
  Widget build(BuildContext context) {
    return widget.titleText.isNotNullEmptyOrWhitespace
        ? _labelWithTextFormField()
        : _textFormField();
  }

  Widget _labelWithTextFormField() {
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(),
          Helpers.isDesktop ? verticalSpace8 : verticalSpace5,
          _textFormField(),
        ],
      ),
    );
  }

  Semantics _textFormField() {
    return Semantics(
      label: widget.semanticLabel,
      value: widget.semanticLabel,
      child: TextFormField(
        onTap: widget.onTap,
        textInputAction: widget.textInputAction,
        controller: widget.textEditingController,
        onChanged: widget.onTextChanged,
        focusNode: widget.focusNode,
        textAlign: widget.textAlign,
        keyboardType: widget.keyboardType,
        obscureText: widget.suffixIcon == Icons.visibility_off_outlined,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        inputFormatters: _effectiveFormatters,
        style: widget.style ?? f14SemiboldBlack,
        validator: widget.onValidate,
        decoration: widget.inputDecoration ?? _inputDecoration(),
        maxLength: widget.textMaxLength,
        enabled: widget.enabled,
        autofocus: widget.autoFocus,
        textCapitalization: widget.textCapitalization,
        scrollPadding:
            widget.scrollPadding ?? const EdgeInsets.only(bottom: 80),
        autocorrect: widget.autocorrect,
        onEditingComplete: widget.onEditComplete,
        enableSuggestions: widget.enableSuggestions,
        readOnly: widget.readOnly,
        maxLines: widget.maxLines ?? 1,
      ),
    );
  }

  InputDecoration _inputDecoration() {
    return InputDecoration(
      focusColor: AppColors.white,
      counterText: '',
      prefixIcon: widget.prefixIcon != null
          ? Icon(widget.prefixIcon, color: AppColors.grey600)
          : null,
      suffixIcon: _suffixWidget(),
      focusedBorder: _focusedBorder(),
      fillColor: widget.fillColor,
      filled: true,
      enabledBorder: _enabledBorder(),
      disabledBorder: _enabledBorder(),
      errorText: _errorText(),
      errorStyle: widget.errorStyle,
      hintText: widget.hintText,
      labelText: widget.labelText,
      hintStyle: widget.hintStyle,
      errorMaxLines: 2,
      isDense: true,
      contentPadding: widget.contentPadding ??
          const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    );
  }

  Widget? _suffixWidget() {
    return widget.suffixImage == null && widget.suffixIcon != null
        ? _suffixIcon()
        : _suffixImage();
  }

  IconButton _suffixIcon() {
    return IconButton(
      onPressed: widget.onSuffixIconPressed,
      icon: Icon(
        widget.suffixIcon!,
        color: widget.suffixIconColor,
      ),
    );
  }

  Widget? _suffixImage() {
    return widget.suffixImage != null && widget.suffixIcon == null
        ? widget.suffixImage
        : const SizedBox.shrink();
  }

  String? _errorText() {
    return widget.errorText != null && widget.errorText!.isNotEmpty
        ? widget.errorText
        : null;
  }

  OutlineInputBorder _focusedBorder() {
    if (widget.showSuccessBorder) {
      return const OutlineInputBorder(
        borderSide: BorderSide(
          color: AppColors.green,
        ),
      );
    } else {
      return widget.isShowErrorBorder
          ? const OutlineInputBorder(borderSide: BorderSide(color: Colors.red))
          : OutlineInputBorder(
              borderSide: const BorderSide(color: AppColors.primary),
              borderRadius: BorderRadius.circular(10),
            );
    }
  }

  OutlineInputBorder _enabledBorder() {
    if (widget.showSuccessBorder) {
      return OutlineInputBorder(
        borderSide: const BorderSide(
          color: AppColors.green,
        ),
        borderRadius: BorderRadius.circular(10),
      );
    } else {
      return widget.isShowErrorBorder
          ? OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.red),
              borderRadius: BorderRadius.circular(10))
          : OutlineInputBorder(
              borderSide: const BorderSide(color: AppColors.enableBorderColor),
              borderRadius: BorderRadius.circular(10),
            );
    }
  }

  Widget _label() {
    return Semantics(
      container: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(widget.titleText, style: widget.labelStyle ?? f14SemiboldGrey),
          if (widget.isRequired) ...[
            horizontalSpace5,
            const Text('*', style: f14BoldRed),
          ]
        ],
      ),
    );
  }
}

class FirstLetterCapitalFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.isEmpty) return newValue;
    final first = text[0].toUpperCase();
    final rest = text.length > 1 ? text.substring(1) : '';
    final newText = '$first$rest';
    return newValue.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}

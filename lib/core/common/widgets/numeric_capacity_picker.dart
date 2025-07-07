import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vfoods/core/common/theme/colors.dart';
import 'package:vfoods/core/common/theme/textstyle.dart';
import 'package:vfoods/core/common/widgets/sizebox.dart';

class NumericCapacityPicker extends StatefulWidget {
  final int initialValue;
  final int minValue;
  final int maxValue;
  final String? label;
  final bool isRequired;
  final ValueChanged<int> onChanged;

  const NumericCapacityPicker({
    super.key,
    this.initialValue = 1,
    this.minValue = 1,
    this.maxValue = 20,
    this.label,
    this.isRequired = false,
    required this.onChanged,
  });

  @override
  State<NumericCapacityPicker> createState() => _NumericCapacityPickerState();
}

class _NumericCapacityPickerState extends State<NumericCapacityPicker> {
  late int _value;
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
    _controller = TextEditingController(text: _value.toString());
  }

  void _updateValue(int newValue) {
    if (newValue >= widget.minValue && newValue <= widget.maxValue) {
      setState(() {
        _value = newValue;
        _controller.text = _value.toString();
        widget.onChanged(_value);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return UnconstrainedBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.label != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(widget.label!, style: f14SemiboldGrey),
                if (widget.isRequired) ...[
                  horizontalSpace5,
                  const Text('*', style: f14BoldRed),
                ]
              ],
            ),
          verticalSpace10,
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                backgroundColor: AppColors.primary,
                child: IconButton(
                  icon: const Icon(
                    Icons.remove,
                    color: AppColors.white,
                  ),
                  onPressed: () => _updateValue(_value - 1),
                ),
              ),
              horizontalSpace10,
              SizedBox(
                width: 100,
                child: TextFormField(
                  controller: _controller,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  style: f14SemiboldBlack,
                  textAlign: TextAlign.center,
                  onChanged: (text) {
                    final newValue = int.tryParse(text);
                    if (newValue != null) {
                      _updateValue(newValue);
                    }
                  },
                  decoration: InputDecoration(
                      focusColor: AppColors.white,
                      focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: AppColors.primary),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      filled: true,
                      fillColor: AppColors.textBackgroundColor,
                      enabledBorder: OutlineInputBorder(
                        borderSide: const BorderSide(
                            color: AppColors.enableBorderColor),
                        borderRadius: BorderRadius.circular(4),
                      )),
                  textInputAction: TextInputAction.next,
                ),
              ),
              horizontalSpace10,
              CircleAvatar(
                backgroundColor: AppColors.primary,
                child: IconButton(
                  icon: const Icon(
                    Icons.add,
                    color: AppColors.white,
                  ),
                  onPressed: () => _updateValue(_value + 1),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

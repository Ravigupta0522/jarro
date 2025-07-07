import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/helpers/extentions.dart';

class AppDropdown<T> extends StatelessWidget {
  final String? titleText;
  final String? hintText;
  final T? selectedItem;
  final List<T> items;
  final String Function(T item) itemAsString;
  final ValueChanged<T> onChanged;
  final bool isShowErrorBorder;
  final String? errorText;
  final Color fillColor;
  final TextStyle? style;
  final TextStyle? hintStyle;
  final TextStyle? labelStyle;
  final TextStyle? errorStyle;
  final String? semanticLabel;
  final bool showSuccessBorder;
  final bool readOnly;
  final bool enableSearch; // NEW

  const AppDropdown({
    super.key,
    this.titleText,
    required this.items,
    required this.itemAsString,
    required this.onChanged,
    this.selectedItem,
    this.hintText,
    this.isShowErrorBorder = false,
    this.errorText,
    this.fillColor = AppColors.textBackgroundColor,
    this.style,
    this.hintStyle,
    this.labelStyle,
    this.errorStyle,
    this.semanticLabel,
    this.showSuccessBorder = false,
    this.readOnly = false,
    this.enableSearch = true, // default: true
  });

  @override
  Widget build(BuildContext context) {
    return titleText.isNotNullEmptyOrWhitespace
        ? _labelWithDropdown(context)
        : _dropdownField(context);
  }

  Widget _labelWithDropdown(BuildContext context) {
    return SizedBox(
      width: Helpers.isDesktop ? 400 : double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(),
          verticalSpace10,
          _dropdownField(context),
        ],
      ),
    );
  }

  Widget _dropdownField(BuildContext context) {
    if (!enableSearch) {
      // Native Dropdown
      return DropdownButtonFormField<T>(
        value: selectedItem,
        decoration: InputDecoration(
          filled: true,
          fillColor: fillColor,
          errorText: errorText,
          errorStyle: errorStyle,
          hintText: hintText,
          hintStyle: hintStyle ?? f14RegularLightGrey,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          enabledBorder: _enabledBorder(),
          focusedBorder: _focusedBorder(),
          errorBorder: _errorBorder(),
          focusedErrorBorder: _errorBorder(),
        ),
        icon: const Icon(Icons.keyboard_arrow_down_rounded),
        items: items.map((item) {
          return DropdownMenuItem<T>(
            value: item,
            child: Text(itemAsString(item).toUpperCase(),
                style: style ?? f14SemiboldBlack),
          );
        }).toList(),
        onChanged: readOnly
            ? null
            : (val) {
                if (val != null) {
                  onChanged(val);
                }
              },
      );
    }

    // Searchable Dropdown
    return GestureDetector(
      onTap: readOnly ? null : () => _openSearchDialog(context),
      child: Semantics(
        label: semanticLabel ?? 'Dropdown',
        child: InputDecorator(
          decoration: InputDecoration(
            filled: true,
            fillColor: fillColor,
            errorText: errorText,
            errorStyle: errorStyle,
            hintText: hintText,
            hintStyle: hintStyle ?? f14RegularLightGrey,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            enabledBorder: _enabledBorder(),
            focusedBorder: _focusedBorder(),
            errorBorder: _errorBorder(),
            focusedErrorBorder: _errorBorder(),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  selectedItem != null
                      ? itemAsString(selectedItem as T)
                      : hintText ?? '',
                  style: selectedItem != null
                      ? (style ?? f14SemiboldBlack)
                      : (hintStyle ?? f14RegularLightGrey),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(Icons.keyboard_arrow_down_rounded),
            ],
          ),
        ),
      ),
    );
  }

  OutlineInputBorder _enabledBorder() => OutlineInputBorder(
        borderSide: BorderSide(
          color: showSuccessBorder
              ? AppColors.green
              : isShowErrorBorder
                  ? Colors.red
                  : AppColors.enableBorderColor,
        ),
        borderRadius: BorderRadius.circular(4),
      );

  OutlineInputBorder _focusedBorder() => OutlineInputBorder(
        borderSide: BorderSide(
          color: showSuccessBorder
              ? AppColors.green
              : isShowErrorBorder
                  ? Colors.red
                  : AppColors.primary,
        ),
        borderRadius: BorderRadius.circular(4),
      );

  OutlineInputBorder _errorBorder() => const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.red),
        borderRadius: BorderRadius.all(Radius.circular(4)),
      );

  Widget _label() => Semantics(
        container: true,
        child: Text(titleText ?? '', style: labelStyle ?? f14SemiboldGrey),
      );

  void _openSearchDialog(BuildContext context) async {
    final result = await showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return _SearchDropdown<T>(
          items: items,
          itemAsString: itemAsString,
          selected: selectedItem,
        );
      },
    );

    if (result != null) onChanged(result);
  }
}

class _SearchDropdown<T> extends StatefulWidget {
  final List<T> items;
  final String Function(T) itemAsString;
  final T? selected;

  const _SearchDropdown({
    required this.items,
    required this.itemAsString,
    this.selected,
  });

  @override
  State<_SearchDropdown<T>> createState() => _SearchDropdownState<T>();
}

class _SearchDropdownState<T> extends State<_SearchDropdown<T>> {
  late List<T> _filtered;
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filtered = widget.items;
  }

  void _onSearchChanged(String query) {
    setState(() {
      _filtered = widget.items
          .where((e) => widget
              .itemAsString(e)
              .toLowerCase()
              .contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                hintText: 'Search...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: _onSearchChanged,
            ),
            verticalSpace10,
            SizedBox(
              height: 300,
              child: ListView.builder(
                itemCount: _filtered.length,
                itemBuilder: (_, i) {
                  final item = _filtered[i];
                  return ListTile(
                    title: Text(widget.itemAsString(item)),
                    trailing: widget.selected == item
                        ? const Icon(Icons.check)
                        : null,
                    onTap: () => Navigator.pop(context, item),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

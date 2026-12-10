// dropdown_search_field_widget.dart
import 'package:dropdown_search/dropdown_search.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/utility/utility.dart';

class DropdownSearchFieldWidget<T> extends StatelessWidget {
  final String labelText;
  final String hintText;
  final T? selectedValue;
  final List<T>? items;
  final Future<List<T>> Function(String)? asyncItems;
  final String Function(T) itemAsString;
  final void Function(T?)? onChanged;
  final bool Function(T, T) compareFn;
  final bool enable;
  final Color? fillColor;
  final bool hideLabel;
  final Widget Function(BuildContext, T?)? dropdownBuilder;

  const DropdownSearchFieldWidget({
    super.key,
    required this.labelText,
    required this.hintText,
    required this.selectedValue,
    this.items,
    this.asyncItems,
    required this.itemAsString,
    this.onChanged,
    required this.compareFn,
    this.enable = true,
    this.hideLabel = false,
    this.fillColor,
    this.dropdownBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // FIX: Added labelText.isNotEmpty to prevent empty text from breaking alignment
        if (!hideLabel && labelText.isNotEmpty) ...[
          Text(labelText.toTitleCase(), style: body(fontSize: 12, color: Colors.grey.shade600)),
          const SizedBox(height: 6),
        ],
        DropdownSearch<T>(
          items: (filter, loadProps) async {
            if (asyncItems == null) return [];
            return asyncItems!(filter);
          },
          onSelected: onChanged,
          itemAsString: itemAsString,
          selectedItem: selectedValue,
          enabled: enable,

          decoratorProps: DropDownDecoratorProps(
            decoration: InputDecoration(
              hintText: dropdownBuilder == null ? hintText : null,
              fillColor: fillColor ?? Colors.grey.shade100, // Softer default color
              hintStyle: body(fontSize: 13, color: Colors.grey.shade400),
              labelStyle: body(fontSize: 13, color: Colors.black87),
              floatingLabelBehavior: FloatingLabelBehavior.always,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              isDense: true, // FIX: Allows the field to fit perfectly inside a 45px height
              filled: true,
              // FIX: Removed harsh grey borders and updated border radius to 8
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Colors.transparent),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Colors.transparent),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: const Color(0xFF5B8DEF).withOpacity(0.5)),
              ),
              alignLabelWithHint: false,
            ),
          ),
          compareFn: compareFn,
          dropdownBuilder: dropdownBuilder,
          popupProps: PopupProps.menu(
            showSearchBox: true,
            searchFieldProps: TextFieldProps(
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                isDense: true,
                border: OutlineInputBorder(
                  borderSide: BorderSide.none,
                  borderRadius: BorderRadius.circular(8), // Match futuristic radius
                ),
                filled: true,
                fillColor: Colors.blueGrey.shade50,
                hintText: tr('search_here').toSentenceCase(),
                hintStyle: body(fontSize: 13, color: textLightColor),
              ),
            ),
            showSelectedItems: true,
            loadingBuilder: (context, searchEntry) {
              return Container(alignment: Alignment.center, child: const CircularProgressIndicator(strokeWidth: 2));
            },
            itemBuilder: (context, item, isDisabled, isSelected) {
              return ListTile(
                title: Text(itemAsString(item), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
                trailing: isSelected ? const Icon(Icons.check, size: 18) : const SizedBox.shrink(),
              );
            },
          ),
        ),
      ],
    );
  }
}

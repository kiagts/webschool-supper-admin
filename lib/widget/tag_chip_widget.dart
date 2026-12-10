import 'package:material_ui/material_ui.dart';
import 'package:teraschool/utility/utility.dart';

class TagChipWidget extends StatelessWidget {
  const TagChipWidget({
    super.key,
    required this.label,
    required this.onDeleted,
    required this.index,
  });

  final String label;
  final ValueChanged<int> onDeleted;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Chip(
      backgroundColor: primary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      labelPadding: const EdgeInsets.only(left: 8.0),
      label: Text(label, style: body(color: white)),
      deleteIcon: const Icon(Icons.highlight_remove, size: 18, color: white),
      onDeleted: () {
        onDeleted(index);
      },
    );
  }
}

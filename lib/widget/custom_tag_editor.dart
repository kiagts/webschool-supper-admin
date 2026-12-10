import 'package:material_ui/material_ui.dart';

class CustomTagEditor extends StatefulWidget {
  final List<String> initialTags;
  final List<String> suggestions;
  final bool showSuggestions;
  final int maxTags;
  final Function(List<String>) onChanged;
  final TextEditingController? controller;
  final List<String> delimiters;
  final String? hintText;
  final InputDecoration? inputDecoration;
  final TextStyle? textStyle;
  final bool Function(String tag)? onBeforeAdd;
  final Widget Function(
    BuildContext context,
    int index,
    String tag,
    VoidCallback onDelete,
  )?
  tagBuilder;

  const CustomTagEditor({
    super.key,
    required this.initialTags,
    required this.onChanged,
    this.suggestions = const [],
    this.showSuggestions = false,
    this.maxTags = 10,
    this.controller,
    this.delimiters = const [',', ' '],
    this.hintText,
    this.inputDecoration,
    this.textStyle,
    this.onBeforeAdd,
    this.tagBuilder,
  });

  @override
  State<CustomTagEditor> createState() => _CustomTagEditorState();
}

class _CustomTagEditorState extends State<CustomTagEditor> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();
  late List<String> _tags;

  bool get _ownsController => widget.controller == null;

  // === SMOOTH PASTEL COLOR ===
  // Menggunakan warna soft red/pink untuk kesan elegan dan modern
  final Color _smoothColor = const Color(0xFFE56A63);

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _tags = List<String>.from(widget.initialTags);
  }

  @override
  void didUpdateWidget(covariant CustomTagEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_listEquals(_tags, widget.initialTags)) {
      _tags = List<String>.from(widget.initialTags);
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    _focusNode.dispose();
    super.dispose();
  }

  bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _addTag(String rawTag) {
    final String tag = rawTag.trim().toLowerCase();
    _controller.clear();
    if (tag.isEmpty) return;

    if (widget.onBeforeAdd != null) {
      if (!widget.onBeforeAdd!(tag)) return;
    }

    if (!_tags.contains(tag) && _tags.length < widget.maxTags) {
      setState(() {
        _tags.add(tag);
      });
      widget.onChanged(List<String>.from(_tags));
    }
  }

  void _removeTagAt(int index) {
    if (index < 0 || index >= _tags.length) return;
    setState(() {
      _tags.removeAt(index);
    });
    widget.onChanged(List<String>.from(_tags));
  }

  @override
  Widget build(BuildContext context) {
    final bool canAddMore = _tags.length < widget.maxTags;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_tags.isNotEmpty)
          Wrap(
            spacing: widget.tagBuilder != null ? 8 : 0,
            runSpacing: widget.tagBuilder != null ? 8 : 0,
            children: List.generate(_tags.length, (index) {
              final tag = _tags[index];
              if (widget.tagBuilder != null) {
                return widget.tagBuilder!(
                  context,
                  index,
                  tag,
                  () => _removeTagAt(index),
                );
              }
              return _buildSelectedTagChip(tag, index);
            }),
          ),
        if (_tags.isNotEmpty && widget.tagBuilder != null) const SizedBox(height: 8),
        TextField(
          controller: _controller,
          focusNode: _focusNode,
          enabled: canAddMore,
          style: widget.textStyle ?? const TextStyle(fontSize: 14, color: Colors.black87),
          // Menghilangkan border bawaan agar menyatu dengan container parent
          decoration:
              widget.inputDecoration ??
              InputDecoration(
                hintText: canAddMore ? (widget.hintText ?? 'Enter tags...') : 'Tag limit reached',
                hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
          onChanged: (value) {
            for (final delimiter in widget.delimiters) {
              if (value.endsWith(delimiter)) {
                _addTag(value.substring(0, value.length - delimiter.length));
                break;
              }
            }
          },
          onSubmitted: _addTag,
        ),
        if (widget.showSuggestions && widget.suggestions.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.suggestions.where((s) => !_tags.contains(s.trim().toLowerCase())).map(_buildSuggestionChip).toList(),
          ),
        ],
      ],
    );
  }

  // === WIDGET: SELECTED TAG CHIP ===
  Widget _buildSelectedTagChip(String tag, int index) {
    return Container(
      margin: const EdgeInsets.only(right: 6, bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _smoothColor.withOpacity(0.15), // Opasitas sedikit lebih tinggi untuk tag yang aktif
        borderRadius: BorderRadius.circular(20), // Bentuk Pil (Pill shape)
        border: Border.all(color: _smoothColor.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            tag,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _smoothColor,
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => _removeTagAt(index),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: _smoothColor.withOpacity(0.2), // Latar belakang tombol silang
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.close, size: 12, color: _smoothColor),
            ),
          ),
        ],
      ),
    );
  }

  // === WIDGET: SUGGESTION CHIP (SMOOTH DESIGN) ===
  Widget _buildSuggestionChip(String label) {
    return GestureDetector(
      onTap: () => _addTag(label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: _smoothColor.withOpacity(0.05), // Opasitas sangat tipis untuk rekomendasi
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _smoothColor.withOpacity(0.15), width: 1),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: _smoothColor.withOpacity(0.8),
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}

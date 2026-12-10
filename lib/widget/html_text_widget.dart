import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_markdown_plus_latex/flutter_markdown_plus_latex.dart';
import 'package:markdown/markdown.dart' as md;

import 'package:teraschool/helper/helper.dart'; // Untuk QuillHelper
import 'package:teraschool/utility/responsive_builder.dart';

class HtmlTextWidget extends StatefulWidget {
  final String text;
  final double? fontSize;

  const HtmlTextWidget({
    super.key,
    required this.text,
    this.fontSize,
  });

  @override
  State<HtmlTextWidget> createState() => _HtmlTextWidgetState();
}

class _HtmlTextWidgetState extends State<HtmlTextWidget> {
  late String _processedMarkdown;

  // Warna utama Teraschool
  final Color _primarySoft = const Color(0xFF5B8DEF);

  @override
  void initState() {
    super.initState();
    _processedMarkdown = _prepareContent(widget.text);
  }

  @override
  void didUpdateWidget(covariant HtmlTextWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      setState(() {
        _processedMarkdown = _prepareContent(widget.text);
      });
    }
  }

  String _prepareContent(String rawDelta) {
    // Cek apakah string ini adalah JSON array (Delta format lama dari Quill Editor)
    if (rawDelta.trim().startsWith('[') && rawDelta.trim().endsWith(']')) {
      try {
        jsonDecode(rawDelta);
        return QuillHelper.deltaStringToMarkdown(rawDelta);
      } catch (e) {
        // Jika gagal decode, berarti ini murni Markdown langsung
        return rawDelta;
      }
    }
    // Jika bukan array, berarti format teks Markdown
    return rawDelta;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final double defaultFontSize = widget.fontSize ?? (ResponsiveBuilder.isDesktop(context) ? 15 : 14);

    return SizedBox(
      width: double.infinity,
      child: MarkdownBody(
        data: _processedMarkdown,
        selectable: true, // User tetap bisa mem-blok/copy teks biasa jika diperlukan
        builders: {
          'latex': LatexElementBuilder(),
        },
        extensionSet: md.ExtensionSet(
          [LatexBlockSyntax()],
          [LatexInlineSyntax()],
        ),
        styleSheet: MarkdownStyleSheet(
          p: TextStyle(
            fontSize: defaultFontSize,
            height: 1.6,
            color: textColor,
          ),
          a: TextStyle(color: _primarySoft, fontWeight: FontWeight.w600),
          h1: TextStyle(fontSize: defaultFontSize + 6, fontWeight: FontWeight.bold, color: textColor),
          h2: TextStyle(fontSize: defaultFontSize + 4, fontWeight: FontWeight.bold, color: textColor),
          blockquote: TextStyle(
            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            fontStyle: FontStyle.italic,
          ),
          code: TextStyle(
            backgroundColor: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
            fontFamily: 'monospace',
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }
}

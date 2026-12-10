import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:teraschool/utility/app_decoration.dart';
import 'package:teraschool/utility/utility.dart';

class OutlineInputWidget extends StatelessWidget {
  final TextEditingController textEditingController;
  final String hintText;
  final Color? inputColor;
  final Color? borderColor;
  final int? maxLines;
  final TextInputType? keyBoardType;
  final MultiValidator? validator;
  final Function? onChange;
  final Function? onFieldSubmitted;
  final TextInputAction? textInputAction;
  final bool? obscureText;
  final bool hasLabel;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Color? iconColor;
  final bool enable;
  final Color? labelColor;
  final String? label;
  final double? borderRadius;
  final FocusNode? focusNode;
  final List<TextInputFormatter>? inputFormatter;
  const OutlineInputWidget({
    super.key,
    required this.textEditingController,
    required this.hintText,
    this.inputColor,
    this.borderColor,
    this.maxLines,
    this.keyBoardType,
    this.validator,
    this.onChange,
    this.onFieldSubmitted,
    this.suffixIcon,
    this.textInputAction,
    this.obscureText,
    this.hasLabel = true,
    this.prefixIcon,
    this.iconColor,
    this.enable = true,
    this.labelColor,
    this.label,
    this.borderRadius,
    this.inputFormatter,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasLabel) ...[
          Text(label ?? hintText, style: bodyMedium(fontSize: 14)),
          const SizedBox(height: 5),
        ],
        TextFormField(
          obscureText: obscureText ?? false,
          controller: textEditingController,
          cursorColor: textColor,
          textInputAction: textInputAction ?? TextInputAction.newline,
          keyboardType: keyBoardType ?? TextInputType.multiline,
          maxLines: maxLines,
          enabled: enable,
          focusNode: focusNode,
          style: body(fontSize: 14),
          inputFormatters: inputFormatter,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius ?? 5),
              borderSide: BorderSide(color: borderColor ?? Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius ?? 5),
              borderSide: BorderSide(color: borderColor ?? Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius ?? 5),
              borderSide: BorderSide(color: borderColor ?? Colors.grey.shade300),
            ),
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
            fillColor: inputColor ?? Colors.grey.shade50,
            filled: true,
            contentPadding: const EdgeInsets.all(15),
            hintText: hintText,
            hintStyle: bodyLight(color: Colors.grey),
            labelStyle: bodyBold(fontSize: 14, color: labelColor ?? Colors.black87),
            floatingLabelBehavior: FloatingLabelBehavior.always,
            floatingLabelStyle: bodyBold(),
          ),
          validator: (validator ?? MultiValidator([])).call,
          onChanged: (value) {
            if (onChange == null) return;
            onChange!(value);
          },
          onFieldSubmitted: (value) {
            if (onFieldSubmitted == null) return;
            onFieldSubmitted!(value);
          },
        ),
      ],
    );
  }
}

class SolidInputWidget extends StatelessWidget {
  final TextEditingController? textEditingController;
  final String hintText;
  final Color? inputColor;
  final Color? borderColor;
  final int? maxLines;
  final TextInputType? keyBoardType;
  final MultiValidator? validator;
  final Function? onChange;
  final Function? onFieldSubmitted;
  final TextInputAction? textInputAction;
  final bool? obscureText;
  final bool hasLabel;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Color? iconColor;
  final bool enable;
  final Color? labelColor;
  final String? label;
  final double? borderRadius;
  final FocusNode? focusNode;
  final List<TextInputFormatter>? inputFormatter;
  const SolidInputWidget({
    super.key,
    this.textEditingController,
    required this.hintText,
    this.inputColor,
    this.borderColor,
    this.maxLines,
    this.keyBoardType,
    this.validator,
    this.onChange,
    this.onFieldSubmitted,
    this.suffixIcon,
    this.textInputAction,
    this.obscureText,
    this.hasLabel = true,
    this.prefixIcon,
    this.iconColor,
    this.enable = true,
    this.labelColor,
    this.label,
    this.borderRadius,
    this.inputFormatter,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasLabel) ...[
          Text(label ?? hintText, style: bodyMedium(fontSize: 14)),
          const SizedBox(height: 8),
        ],
        TextFormField(
          obscureText: obscureText ?? false,
          controller: textEditingController,
          focusNode: focusNode,
          cursorColor: textColor,
          inputFormatters: inputFormatter,
          textInputAction: textInputAction ?? TextInputAction.newline,
          keyboardType: keyBoardType ?? TextInputType.multiline,
          maxLines: maxLines ?? 1,
          enabled: enable,
          style: AppDecoration.inputTextStyle(context),
          //minLines: 1,
          decoration: AppDecoration.customInputDecoration(
            context,
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
            hintText: hintText,
          ),
          validator: (validator ?? MultiValidator([])).call,
          onChanged: (value) {
            if (onChange == null) return;
            onChange!(value);
          },
          onFieldSubmitted: (value) {
            if (onFieldSubmitted == null) return;
            onFieldSubmitted!(value);
          },
        ),
      ],
    );
  }
}

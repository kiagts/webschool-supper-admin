import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:teraschool/utility/utility.dart';

TextStyle bodyLight({Color? color, double? fontSize, double? height, FontStyle? style, TextDecoration? decoration}) => GoogleFonts.roboto(
      fontSize: fontSize ?? 13,
      color: color ?? textColor,
      fontWeight: FontWeight.w300,
      height: height ?? 1.4,
      fontStyle: style ?? FontStyle.normal,
      decoration: decoration ?? TextDecoration.none,
    );
TextStyle body({Color? color, double? fontSize, double? height, FontStyle? style, TextDecoration? decoration}) => GoogleFonts.roboto(
      fontSize: fontSize ?? 13,
      color: color ?? textColor,
      fontWeight: FontWeight.normal,
      height: height ?? 1.4,
      fontStyle: style ?? FontStyle.normal,
      decoration: decoration ?? TextDecoration.none,
    );
TextStyle bodyMedium({Color? color, double? fontSize, double? height, FontStyle? style, TextDecoration? decoration}) => GoogleFonts.roboto(
      fontSize: fontSize ?? 13,
      color: color ?? textColor,
      fontWeight: FontWeight.w500,
      height: height ?? 1.4,
      fontStyle: style ?? FontStyle.normal,
    );
TextStyle bodySemiBold({Color? color, double? fontSize, double? height, FontStyle? style, TextDecoration? decoration}) => GoogleFonts.roboto(
      fontSize: fontSize ?? 13,
      color: color ?? textColor,
      fontWeight: FontWeight.w600,
      height: height ?? 1.4,
      fontStyle: style ?? FontStyle.normal,
      decoration: decoration ?? TextDecoration.none,
    );
TextStyle bodyBold({Color? color, double? fontSize, double? height, FontStyle? style, TextDecoration? decoration}) => GoogleFonts.roboto(
      fontSize: fontSize ?? 13,
      color: color ?? textColor,
      fontWeight: FontWeight.w700,
      height: height ?? 1.4,
      fontStyle: style ?? FontStyle.normal,
      decoration: decoration ?? TextDecoration.none,
    );

TextStyle bodyBlack({Color? color, double? fontSize, double? height, FontStyle? style, TextDecoration? decoration}) => GoogleFonts.roboto(
      fontSize: fontSize ?? 13,
      color: color ?? textColor,
      fontWeight: FontWeight.w900,
      height: height ?? 1.4,
      fontStyle: style ?? FontStyle.normal,
      decoration: decoration ?? TextDecoration.none,
    );

import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

void main(List<String> args) {
  final directory = args.isNotEmpty ? args[0] : 'lib'; // Default to 'lib' directory
  print('Scanning directory: $directory for untranslated Text widgets...');
  analyzeDirectory(Directory(directory));
}

void analyzeDirectory(Directory dir) {
  for (var entity in dir.listSync(recursive: true)) {
    if (entity is File && entity.path.endsWith('.dart')) {
      analyzeFile(entity);
    }
  }
}

void analyzeFile(File file) {
  final content = file.readAsStringSync();
  final parseResult = parseString(content: content, throwIfDiagnostics: false);
  final visitor = TextWidgetVisitor(file.path, parseResult.unit);
  parseResult.unit.accept(visitor);

  if (visitor.untranslatedTexts.isNotEmpty) {
    print('\nFile: ${file.path}');
    for (var textInfo in visitor.untranslatedTexts) {
      print('  Line ${textInfo.lineNumber}: "${textInfo.text}"');
    }
  }
}

class TextWidgetVisitor extends RecursiveAstVisitor<void> {
  final String filePath;
  final CompilationUnit unit;
  final List<TextInfo> untranslatedTexts = [];

  TextWidgetVisitor(this.filePath, this.unit);

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    super.visitInstanceCreationExpression(node);
    // Check if the constructor is for 'Text'
    if (node.constructorName.type.toString() == 'Text') {
      final args = node.argumentList.arguments;
      if (args.isNotEmpty) {
        final firstArg = args[0];
        if (firstArg is StringLiteral) {
          // Direct string literal not wrapped with tr()
          final lineNumber = unit.lineInfo.getLocation(firstArg.offset).lineNumber;
          untranslatedTexts.add(TextInfo(firstArg.stringValue ?? '', lineNumber));
        } else if (firstArg is MethodInvocation) {
          // Check if it's wrapped with tr()
          if (firstArg.methodName.name != 'tr') {
            final lineNumber = unit.lineInfo.getLocation(firstArg.offset).lineNumber;
            untranslatedTexts.add(TextInfo(firstArg.toString(), lineNumber));
          }
        } else if (firstArg is SimpleStringLiteral || firstArg is AdjacentStrings) {
          // Handle string literals directly passed
          final lineNumber = unit.lineInfo.getLocation(firstArg.offset).lineNumber;
          untranslatedTexts.add(TextInfo(firstArg.toString(), lineNumber));
        }
      }
    }
  }
}

class TextInfo {
  final String text;
  final int lineNumber;

  TextInfo(this.text, this.lineNumber);
}

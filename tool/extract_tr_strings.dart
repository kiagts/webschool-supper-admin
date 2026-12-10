import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

void main(List<String> args) {
  final directory = args.isNotEmpty ? args[0] : 'lib';
  final outputFile = args.length > 1 ? args[1] : 'assets/translations/tr_strings.txt';
  print('Scanning directory: $directory for tr() strings...');
  final trStrings = <String>{};
  analyzeDirectory(Directory(directory), trStrings);

  try {
    final file = File(outputFile);
    file.parent.createSync(recursive: true);
    final sink = file.openWrite();
    sink.write('Extracted tr() strings for translation:\n\n');
    for (var trString in trStrings) {
      sink.write('$trString\n');
    }
    sink.close();
    print('Saved ${trStrings.length} unique tr() strings to ${file.absolute.path}');
  } catch (e) {
    print('Error writing to file: $e');
  }
}

void analyzeDirectory(Directory dir, Set<String> trStrings) {
  if (!dir.existsSync()) {
    print('Directory $dir does not exist.');
    return;
  }
  for (var entity in dir.listSync(recursive: true)) {
    if (entity is File && entity.path.endsWith('.dart')) {
      analyzeFile(entity, trStrings);
    }
  }
}

void analyzeFile(File file, Set<String> trStrings) {
  try {
    final content = file.readAsStringSync();
    final parseResult = parseString(content: content, throwIfDiagnostics: false);
    final visitor = TrStringVisitor();
    parseResult.unit.accept(visitor);
    trStrings.addAll(visitor.trStrings);
  } catch (e) {
    print('Error parsing ${file.path}: $e');
  }
}

class TrStringVisitor extends RecursiveAstVisitor<void> {
  final Set<String> trStrings = {};

  @override
  void visitMethodInvocation(MethodInvocation node) {
    super.visitMethodInvocation(node);
    if (node.methodName.name == 'tr') {
      final args = node.argumentList.arguments;
      if (args.isNotEmpty) {
        final keyArg = args[0];
        if (keyArg is StringLiteral) {
          final key = keyArg.stringValue ?? '';
          String argsPart = '';

          final namedArgs = args.whereType<NamedArgument>().toList();
          NamedArgument? argsNamed;

          for (var arg in namedArgs) {
            // PERBAIKAN 1: Membaca dari string source untuk menghindari
            // ketergantungan pada properti nama token/label yang sering berubah.
            // Contoh output toSource(): "args: ['a', 'b']"
            if (arg.toSource().replaceAll(' ', '').startsWith('args:')) {
              argsNamed = arg;
              break;
            }
          }

          if (argsNamed != null) {
            // PERBAIKAN 2: Mengambil expression (value) melalui childEntities
            // Ini akan selalu berhasil menemukan nilai dari argumen terlepas dari
            // apapun nama properti getter-nya (.expression, .value, dll) di versi baru.
            final expr = argsNamed.childEntities.whereType<Expression>().lastOrNull;

            if (expr is ListLiteral) {
              argsPart = ', args: [${expr.elements.map((e) => e.toSource()).join(', ')}]';
            }
          }

          trStrings.add('$key$argsPart');
        }
      }
    }
  }
}

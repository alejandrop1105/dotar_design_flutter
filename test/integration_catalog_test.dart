import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:test/test.dart';

/// The integration skill's catalog lists every option an app can configure,
/// so its customization round asks about all of them. This keeps it in step
/// with the code: a public constructor parameter added to any package fails
/// here until the catalog has its entry, and an entry whose parameter is gone
/// fails too.
const catalogPath = 'skills/dotar-design-integration/references/catalog.md';

/// Parameters that are wiring, never an app's choice.
const ignored = {'key', 'context'};

/// `Class.parameter` for every parameter of every public constructor and
/// public static method (such as `DotarTheme.light`) of every public class
/// under packages/*/lib.
Set<String> publicParameters() {
  final found = <String>{};
  final sources = Directory('packages')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.replaceAll(r'\', '/').contains('/lib/'))
      .where((f) => f.path.endsWith('.dart'));
  for (final file in sources) {
    final unit = parseString(content: file.readAsStringSync()).unit;
    for (final type in unit.declarations.whereType<ClassDeclaration>()) {
      final className = type.namePart.typeName.lexeme;
      final body = type.body;
      if (className.startsWith('_') || body is! BlockClassBody) continue;
      final parameterLists = [
        for (final ctor in body.members.whereType<ConstructorDeclaration>())
          if (!(ctor.name?.lexeme.startsWith('_') ?? false)) ctor.parameters,
        for (final method in body.members.whereType<MethodDeclaration>())
          if (method.isStatic && !method.name.lexeme.startsWith('_'))
            ?method.parameters,
      ];
      for (final parameters in parameterLists) {
        for (final parameter in parameters.parameters) {
          final name = parameter.name?.lexeme;
          if (name == null || ignored.contains(name)) continue;
          found.add('$className.$name');
        }
      }
    }
  }
  return found;
}

/// The `Class.parameter` named by each `### \`Class.parameter\`` heading.
Set<String> catalogEntries() => RegExp(r'^### `(\w+\.\w+)`', multiLine: true)
    .allMatches(File(catalogPath).readAsStringSync())
    .map((m) => m.group(1)!)
    .toSet();

void main() {
  test('the parser finds constructor and static method parameters', () {
    expect(
      publicParameters(),
      containsAll([
        'DotarMenu.header',
        'DotarMenuShell.rotation',
        'DotarMenuItem.selected',
        'DotarMenuController.isOpen',
        'DotarTheme.brand',
      ]),
    );
  });

  test('every public parameter has a catalog entry', () {
    final missing = publicParameters().difference(catalogEntries());
    expect(missing, isEmpty, reason: 'add them to $catalogPath');
  });

  test('every catalog entry is a public parameter', () {
    final stale = catalogEntries().difference(publicParameters());
    expect(stale, isEmpty, reason: 'remove them from $catalogPath');
  });
}

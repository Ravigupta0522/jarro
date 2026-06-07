import 'dart:io';

void main() {
  final dir = Directory('lib');
  if (!dir.existsSync()) {
    print('Error: lib directory not found!');
    return;
  }

  // Regex patterns using standard escaped strings
  final patterns = {
    'Text widget': RegExp('\\bText\\(\\s*r?[\'"]([^\'"]+)[\'"]'),
    'showSnackBar call': RegExp('\\bshowSnackBar\\(\\s*r?[\'"]([^\'"]+)[\'"]'),
    'labelText property': RegExp('\\blabelText\\s*:\\s*r?[\'"]([^\'"]+)[\'"]'),
    'hintText property': RegExp('\\bhintText\\s*:\\s*r?[\'"]([^\'"]+)[\'"]'),
    'buttonText property': RegExp('\\bbuttonText\\s*:\\s*r?[\'"]([^\'"]+)[\'"]'),
    'titleText property': RegExp('\\btitleText\\s*:\\s*r?[\'"]([^\'"]+)[\'"]'),
    'errorText property': RegExp('\\berrorText\\s*:\\s*r?[\'"]([^\'"]+)[\'"]'),
    'messageText property': RegExp('\\bmessageText\\s*:\\s*r?[\'"]([^\'"]+)[\'"]'),
    'Get.defaultDialog title': RegExp('\\bdefaultDialog\\(\\s*title\\s*:\\s*r?[\'"]([^\'"]+)[\'"]'),
    'Get.snackbar title/message': RegExp('\\bsnackbar\\(\\s*r?[\'"]([^\'"]+)[\'"]\\s*,\\s*r?[\'"]([^\'"]+)[\'"]'),
  };

  final results = <String>[];

  void scanDir(Directory d) {
    for (final entity in d.listSync()) {
      if (entity is Directory) {
        final path = entity.path;
        if (path.contains('localization') || path.contains('gen') || path.contains('check_localization.dart') || path.contains('find_hardcoded.dart')) {
          continue;
        }
        scanDir(entity);
      } else if (entity is File && entity.path.endsWith('.dart')) {
        if (entity.path.endsWith('.g.dart') || entity.path.endsWith('app_strings.dart')) {
          continue;
        }
        final lines = entity.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i];
          if (line.trim().startsWith('//') || line.trim().startsWith('/*') || line.trim().startsWith('*')) {
            continue;
          }
          patterns.forEach((patternName, regex) {
            for (final match in regex.allMatches(line)) {
              final matchedText = match.group(1);
              if (matchedText != null && matchedText.trim().isNotEmpty) {
                if (matchedText.contains('/') || matchedText.contains('.png') || matchedText.contains('.svg') || matchedText.contains('.json') || matchedText == 'dd-MM-yyyy') {
                  continue;
                }
                if (matchedText.startsWith('key_') || matchedText == 'http' || matchedText == 'id') {
                  continue;
                }
                results.add('${entity.path}:${i + 1} ($patternName): "$matchedText"');
              }
            }
          });
        }
      }
    }
  }

  scanDir(dir);

  print('Found ${results.length} potential hardcoded strings:');
  for (final result in results) {
    print(result);
  }

  final outputFile = File('hardcoded_strings_report.txt');
  outputFile.writeAsStringSync(results.join('\n'));
  print('Report written to hardcoded_strings_report.txt');
}

import 'dart:io';

void main() {
  final appStringsFile = File('lib/core/helpers/app_strings.dart');
  final enUsFile = File('lib/localization/en_us.dart');
  final hiInFile = File('lib/localization/hi_in.dart');

  if (!appStringsFile.existsSync() || !enUsFile.existsSync() || !hiInFile.existsSync()) {
    print('Error: Localization files not found!');
    return;
  }

  final appStringsContent = appStringsFile.readAsStringSync();
  final enUsContent = enUsFile.readAsStringSync();
  final hiInContent = hiInFile.readAsStringSync();

  final appStringsMap = <String, String>{};
  for (var line in appStringsContent.split('\n')) {
    line = line.trim();
    if (line.startsWith('static const')) {
      final parts = line.split('=');
      if (parts.length >= 2) {
        var keyPart = parts[0].trim();
        var valPart = parts.sublist(1).join('=').trim();
        final keyWords = keyPart.split(RegExp(r'\s+'));
        final key = keyWords.last;
        if (valPart.endsWith(';')) {
          valPart = valPart.substring(0, valPart.length - 1).trim();
        }
        if ((valPart.startsWith("'") && valPart.endsWith("'")) ||
            (valPart.startsWith('"') && valPart.endsWith('"'))) {
          final val = valPart.substring(1, valPart.length - 1);
          appStringsMap[key] = val;
        }
      }
    }
  }

  final enUsMap = <String, String>{};
  for (var line in enUsContent.split('\n')) {
    line = line.trim();
    if (line.contains(':') && (line.startsWith("'") || line.startsWith('"'))) {
      final idx = line.indexOf(':');
      final keyPart = line.substring(0, idx).trim();
      var valPart = line.substring(idx + 1).trim();
      if ((keyPart.startsWith("'") && keyPart.endsWith("'")) ||
          (keyPart.startsWith('"') && keyPart.endsWith('"'))) {
        final key = keyPart.substring(1, keyPart.length - 1);
        if (valPart.endsWith(',')) {
          valPart = valPart.substring(0, valPart.length - 1).trim();
        }
        if ((valPart.startsWith("'") && valPart.endsWith("'")) ||
            (valPart.startsWith('"') && valPart.endsWith('"'))) {
          final val = valPart.substring(1, valPart.length - 1);
          enUsMap[key] = val;
        }
      }
    }
  }

  final hiInMap = <String, String>{};
  for (var line in hiInContent.split('\n')) {
    line = line.trim();
    if (line.contains(':') && (line.startsWith("'") || line.startsWith('"'))) {
      final idx = line.indexOf(':');
      final keyPart = line.substring(0, idx).trim();
      var valPart = line.substring(idx + 1).trim();
      if ((keyPart.startsWith("'") && keyPart.endsWith("'")) ||
          (keyPart.startsWith('"') && keyPart.endsWith('"'))) {
        final key = keyPart.substring(1, keyPart.length - 1);
        if (valPart.endsWith(',')) {
          valPart = valPart.substring(0, valPart.length - 1).trim();
        }
        if ((valPart.startsWith("'") && valPart.endsWith("'")) ||
            (valPart.startsWith('"') && valPart.endsWith('"'))) {
          final val = valPart.substring(1, valPart.length - 1);
          hiInMap[key] = val;
        }
      }
    }
  }

  final buffer = StringBuffer();
  buffer.writeln('Loaded ${appStringsMap.length} constants from AppStrings');
  buffer.writeln('Loaded ${enUsMap.length} translations from en_us.dart');
  buffer.writeln('Loaded ${hiInMap.length} translations from hi_in.dart');

  // Analysis 1: AppStrings value mismatch
  buffer.writeln('\n--- Analysis 1: AppStrings Constant Values vs Keys ---');
  int valueMismatches = 0;
  appStringsMap.forEach((key, val) {
    if (key != val) {
      buffer.writeln('Mismatch: AppStrings.$key has value "$val"');
      valueMismatches++;
    }
  });
  buffer.writeln('Total value mismatches: $valueMismatches');

  // Analysis 2: Check if AppStrings values exist in translation maps
  buffer.writeln('\n--- Analysis 2: Missing Translations for AppStrings Values ---');
  int missingEn = 0;
  int missingHi = 0;
  appStringsMap.forEach((key, val) {
    if (!enUsMap.containsKey(val)) {
      buffer.writeln('Missing in en_US: Key "$val" (from AppStrings.$key) not found in en_us.dart');
      missingEn++;
    }
    if (!hiInMap.containsKey(val)) {
      buffer.writeln('Missing in hi_IN: Key "$val" (from AppStrings.$key) not found in hi_in.dart');
      missingHi++;
    }
  });
  buffer.writeln('Total missing in en_US: $missingEn');
  buffer.writeln('Total missing in hi_IN: $missingHi');

  // Analysis 3: Unused translation keys
  buffer.writeln('\n--- Analysis 3: Unused Translation Keys ---');
  final appStringsValues = appStringsMap.values.toSet();
  int unusedEn = 0;
  enUsMap.forEach((key, val) {
    if (!appStringsValues.contains(key)) {
      buffer.writeln('Unused key in en_US: "$key"');
      unusedEn++;
    }
  });
  int unusedHi = 0;
  hiInMap.forEach((key, val) {
    if (!appStringsValues.contains(key)) {
      buffer.writeln('Unused key in hi_IN: "$key"');
      unusedHi++;
    }
  });
  buffer.writeln('Total unused in en_US: $unusedEn');
  buffer.writeln('Total unused in hi_IN: $unusedHi');

  File('localization_report.txt').writeAsStringSync(buffer.toString());
  print('Done! Report written to localization_report.txt');
}

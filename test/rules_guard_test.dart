import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Permanent guard for Muhammad's fleet rules: Latin digits everywhere, no
/// visible phone number, and only the approved RoidNet-skill WhatsApp message.
/// The same checks run in CI via tools/rules_guard.py.
void main() {
  final eastern = RegExp('[\\u0660-\\u0669\\u06f0-\\u06f9]');
  final turkish = '+${90}5510185488';
  final phone = RegExp(r'\+\d[\d ]{9,}\d');

  Iterable<File> scanned() sync* {
    for (final root in ['lib', 'assets', 'fastlane/metadata', 'tool']) {
      final dir = Directory(root);
      if (!dir.existsSync()) continue;
      for (final entity in dir.listSync(recursive: true)) {
        if (entity is File &&
            RegExp(r'\.(dart|arb|json|txt|md|sh|xml|plist)$')
                .hasMatch(entity.path)) {
          yield entity;
        }
      }
    }
  }

  test('no eastern Arabic digits anywhere the user reads', () {
    for (final file in scanned()) {
      final text = file.readAsStringSync();
      expect(
        eastern.hasMatch(text),
        isFalse,
        reason: '${file.path} contains an eastern Arabic digit',
      );
    }
  });

  test('no Turkish or otherwise visible phone number in the UI', () {
    for (final file in scanned()) {
      for (final line in file.readAsLinesSync()) {
        expect(
          line.replaceAll(' ', '').contains(turkish),
          isFalse,
          reason: '${file.path}: Turkish number must not appear',
        );
        for (final match in phone.allMatches(line)) {
          final allowed =
              file.path.endsWith('lib/app_config.dart') &&
              line.contains('whatsappNumber');
          expect(
            allowed,
            isTrue,
            reason: '${file.path}: visible phone ${match.group(0)}',
          );
        }
      }
    }
  });

  test('the approved WhatsApp message is the one in AppConfig', () {
    final source = File('lib/app_config.dart').readAsStringSync();
    expect(source, contains('أنا قادم من تطبيق'));
    expect(source, contains('خدمات تطوير التطبيقات'));
    expect(source, contains('I need help with the'));
    expect(source, isNot(contains('custom app development services')));
  });
}

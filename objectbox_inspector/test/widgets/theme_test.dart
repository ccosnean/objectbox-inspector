import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:objectbox_inspector/src/box/box_page.dart';
import 'package:objectbox_inspector/src/common/inspector_theme.dart';

import '../helpers.dart';

double contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
}

void main() {
  for (final (name, c) in [
    ('light', InspectorColors.light),
    ('dark', InspectorColors.dark),
  ]) {
    test('$name: texts are readable on every background', () {
      for (final background in [c.background, c.tint, c.field]) {
        for (final text in [
          c.text,
          c.muted,
          c.accent,
          c.error,
          c.string,
          c.number,
          c.date,
          c.flex,
        ]) {
          expect(contrast(text, background), greaterThanOrEqualTo(4.5));
        }
      }
      expect(contrast(c.onAccent, c.accent), greaterThanOrEqualTo(4.5));
      expect(contrast(c.text, c.searchMatch), greaterThanOrEqualTo(4.5));
    });
  }

  testWidgets('follows the brightness of the app, not its colors', (t) async {
    for (final (brightness, colors) in [
      (Brightness.light, InspectorColors.light),
      (Brightness.dark, InspectorColors.dark),
    ]) {
      await t.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.pink,
              brightness: brightness,
            ),
            inputDecorationTheme: const InputDecorationTheme(
              border: UnderlineInputBorder(),
            ),
          ),
          home: BoxPage(
            box: boxOf('Box', [
              entity(1, [prop<String>('a', 'b', onChanged: (_) {})]),
            ]),
          ),
        ),
      );
      await t.pumpAndSettle();
      final page = t.element(find.text('b'));
      expect(Theme.of(page).scaffoldBackgroundColor, colors.background);

      // The sheets are above the page, but look the same.
      await t.tap(find.byTooltip('Add a filter'));
      await t.pumpAndSettle();
      final sheet = Theme.of(t.element(find.text('Apply')));
      expect(sheet.colorScheme.primary, colors.accent);
      expect(sheet.inputDecorationTheme.border, isA<OutlineInputBorder>());
      final text = t.widget<EditableText>(find.byType(EditableText));
      expect(text.cursorColor, colors.accent);
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
    }
  });

  testWidgets('all texts except for values have the platform font', (t) async {
    for (final (platform, font) in [
      (TargetPlatform.android, 'Roboto'),
      (TargetPlatform.iOS, 'CupertinoSystemText'),
    ]) {
      await t.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          theme: ThemeData(platform: platform),
          home: BoxPage(
            box: boxOf('Box', [
              entity(1, [prop<String?>('a', 'b', onChanged: (_) {})]),
            ]),
          ),
        ),
      );
      String? fontOf(String text) =>
          t
              .renderObject<RenderParagraph>(find.text(text).last)
              .text
              .style!
              .fontFamily;
      await t.tap(find.text('b'));
      await t.pumpAndSettle();
      expect(fontOf('b'), font);
      // Titles have the display variant of the font on iOS.
      expect(fontOf('Box'), startsWith(font.replaceAll('Text', '')));
      expect(fontOf('"b"'), 'Menlo');
      await t.longPress(find.text('a'));
      await t.pumpAndSettle();
      expect(fontOf('Copied a: "b"'), font);
      await t.tap(find.text('a'));
      await t.pumpAndSettle();
      for (final text in ['Copy', 'Set to null', 'Cancel', 'Save']) {
        expect(fontOf(text), font, reason: text);
      }
    }
  });

  testWidgets('meets the guidelines for tapping and labels', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(
      MaterialApp(
        home: BoxPage(
          box: boxOf('Box', [
            entity(1, [prop<String?>('a', 'b', onChanged: (_) {})]),
          ]),
        ),
      ),
    );
    await t.tap(find.text('b'));
    await t.pumpAndSettle();
    await expectLater(t, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await t.tap(find.text('a'));
    await t.pumpAndSettle();
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}

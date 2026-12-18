import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:settings_ui/settings_ui.dart';
import 'package:settings_ui/src/tiles/platforms/android_settings_tile.dart';
import 'package:settings_ui/src/tiles/platforms/ios_settings_tile.dart';
import 'package:settings_ui/src/tiles/platforms/macos_settings_tile.dart';

/// Tests for a tile's own background color and its inline description.

const _rowColor = Color(0xFFFFE0B2);

Future<void> _pump(
  WidgetTester tester,
  DevicePlatform platform,
  List<AbstractSettingsTile> tiles,
) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SettingsList(
          platform: platform,
          sections: [SettingsSection(tiles: tiles)],
        ),
      ),
    ),
  );
}

bool _paintsRowColor(Symbol method, List<dynamic> arguments) => arguments.any(
  (a) => a is Paint && a.color.toARGB32() == _rowColor.toARGB32(),
);

void tileStyleTests() {
  group('backgroundColor', () {
    for (final platform in [
      DevicePlatform.android,
      DevicePlatform.iOS,
      DevicePlatform.macOS,
      DevicePlatform.windows,
      DevicePlatform.linux,
      DevicePlatform.web,
    ]) {
      testWidgets('paints the tile on ${platform.name}', (tester) async {
        await _pump(tester, platform, [
          SettingsTile.switchTile(
            title: const Text('Changed'),
            initialValue: true,
            onToggle: (_) {},
            backgroundColor: _rowColor,
          ),
        ]);

        expect(find.byType(SettingsTile), paints..something(_paintsRowColor));
      });

      testWidgets('is not painted when unset on ${platform.name}', (
        tester,
      ) async {
        await _pump(tester, platform, [
          SettingsTile(title: const Text('Unchanged')),
        ]);

        expect(
          find.byType(SettingsTile),
          isNot(paints..something(_paintsRowColor)),
        );
      });
    }
  });

  group('descriptionInlineIos', () {
    for (final platform in [DevicePlatform.iOS, DevicePlatform.macOS]) {
      testWidgets('moves the description into the row on ${platform.name}', (
        tester,
      ) async {
        await _pump(tester, platform, [
          SettingsTile(
            title: const Text('Dimming'),
            description: const Text('Applies at night'),
            descriptionInlineIos: true,
          ),
          SettingsTile(title: const Text('Next')),
        ]);

        final tile = platform == DevicePlatform.iOS
            ? tester
                  .widget<IOSSettingsTile>(find.byType(IOSSettingsTile).first)
                  .tile
            : tester
                  .widget<MacosSettingsTile>(
                    find.byType(MacosSettingsTile).first,
                  )
                  .tile;
        expect(tile.description, isNull);
        expect(tile.titleDescription, isNotNull);
        expect(find.text('Applies at night'), findsOneWidget);
      });

      testWidgets('keeps the footer by default on ${platform.name}', (
        tester,
      ) async {
        await _pump(tester, platform, [
          SettingsTile(
            title: const Text('Dimming'),
            description: const Text('Applies at night'),
          ),
        ]);

        expect(find.text('Applies at night'), findsOneWidget);
        final tile = SettingsTile(
          title: const Text('Dimming'),
          description: const Text('Applies at night'),
        );
        expect(tile.footerDescription, isNotNull);
      });
    }

    testWidgets('changes nothing on Android', (tester) async {
      await _pump(tester, DevicePlatform.android, [
        SettingsTile(
          title: const Text('Dimming'),
          description: const Text('Applies at night'),
          descriptionInlineIos: true,
        ),
      ]);

      final tile = tester
          .widget<AndroidSettingsTile>(find.byType(AndroidSettingsTile))
          .tile;
      expect(tile.description, isNotNull);
      expect(tile.titleDescription, isNull);
    });
  });
}

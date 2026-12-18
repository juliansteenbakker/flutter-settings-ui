import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:settings_ui/settings_ui.dart';
import 'package:settings_ui/src/tiles/platforms/ios_settings_tile.dart';

const _rowColor = Color(0xFFFFE0B2);

Widget _list(DevicePlatform platform, List<AbstractSettingsTile> tiles) =>
    MaterialApp(
      home: Scaffold(
        body: SettingsList(
          platform: platform,
          sections: [SettingsSection(tiles: tiles)],
        ),
      ),
    );

void tileStyleTests() {
  group('Tile backgroundColor', () {
    for (final platform in [DevicePlatform.android, DevicePlatform.web]) {
      testWidgets('colors the tile on ${platform.name}', (tester) async {
        await tester.pumpWidget(_list(platform, [
          SettingsTile(
            title: const Text('Changed'),
            backgroundColor: _rowColor,
          ),
        ]));

        final colors = tester
            .widgetList<Material>(find.ancestor(
              of: find.text('Changed'),
              matching: find.byType(Material),
            ))
            .map((m) => m.color);
        expect(colors, contains(_rowColor));
      });
    }

    testWidgets('colors the tile on iOS', (tester) async {
      await tester.pumpWidget(_list(DevicePlatform.iOS, [
        SettingsTile.switchTile(
          title: const Text('Changed'),
          initialValue: true,
          onToggle: (_) {},
          backgroundColor: _rowColor,
        ),
      ]));

      final colors = tester
          .widgetList<Container>(find.ancestor(
            of: find.text('Changed'),
            matching: find.byType(Container),
          ))
          .map((c) => c.color);
      expect(colors, contains(_rowColor));
    });
  });

  group('descriptionInlineIos', () {
    testWidgets('shows the description inside the iOS tile', (tester) async {
      await tester.pumpWidget(_list(DevicePlatform.iOS, [
        SettingsTile(
          title: const Text('Dimming'),
          description: const Text('Applies at night'),
          descriptionInlineIos: true,
        ),
        SettingsTile(title: const Text('Next')),
      ]));

      expect(
        find.descendant(
          of: find.byType(IOSSettingsTile).first,
          matching: find.text('Applies at night'),
        ),
        findsOneWidget,
      );
      final info = tester.widget<IOSSettingsTileAdditionalInfo>(
        find.byType(IOSSettingsTileAdditionalInfo).last,
      );
      expect(info.enableTopBorderRadius, isFalse);
    });

    testWidgets('keeps the description below the iOS tile by default',
        (tester) async {
      await tester.pumpWidget(_list(DevicePlatform.iOS, [
        SettingsTile(
          title: const Text('Dimming'),
          description: const Text('Applies at night'),
        ),
        SettingsTile(title: const Text('Next')),
      ]));

      final tile = tester.widget<IOSSettingsTile>(
        find.byType(IOSSettingsTile).first,
      );
      expect(tile.titleDescription, isNull);
      expect(tile.description, isNotNull);
      final info = tester.widget<IOSSettingsTileAdditionalInfo>(
        find.byType(IOSSettingsTileAdditionalInfo).last,
      );
      expect(info.enableTopBorderRadius, isTrue);
    });

    testWidgets('changes nothing on Android', (tester) async {
      await tester.pumpWidget(_list(DevicePlatform.android, [
        SettingsTile(
          title: const Text('Dimming'),
          description: const Text('Applies at night'),
          descriptionInlineIos: true,
        ),
      ]));

      expect(find.text('Applies at night'), findsOneWidget);
    });
  });
}

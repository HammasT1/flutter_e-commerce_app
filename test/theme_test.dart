import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_ecommerce_app/core/theme/app_palette.dart';
import 'package:flutter_ecommerce_app/core/theme/theme_cubit.dart';
import 'package:flutter_ecommerce_app/core/widgets/aurora_background.dart';

import 'helpers/pump_app.dart';
import 'helpers/test_fonts.dart';

Brightness currentBrightness(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(Scaffold).first)).brightness;

void main() {
  setUpAll(loadRealFonts);

  test('follows the phone setting until the user picks a mode', () async {
    final cubit = await createThemeCubit();
    expect(cubit.state, ThemeMode.system);
  });

  test('restores the saved mode on launch', () async {
    final cubit = await createThemeCubit({'theme_mode': 'dark'});
    expect(cubit.state, ThemeMode.dark);
  });

  testWidgets('toggle switches to dark mode and saves it', (tester) async {
    final cubit =
        await tester.runAsync(() => createThemeCubit({'theme_mode': 'light'}))
            as ThemeCubit;
    await pumpApp(tester, theme: cubit);
    expect(currentBrightness(tester), Brightness.light);

    await tester.tap(find.byTooltip('Dark mode'));
    // The theme fades over a few frames.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(currentBrightness(tester), Brightness.dark);
    expect(find.byTooltip('Light mode'), findsOneWidget);
    // The aurora backdrop behind every screen paints the page background.
    final backdrop = tester.widget<ColoredBox>(
      find
          .descendant(
            of: find.byType(AuroraBackground),
            matching: find.byType(ColoredBox),
          )
          .first,
    );
    expect(backdrop.color, AppPalette.dark.background);

    // A fresh cubit on the same storage, like the next app launch.
    final relaunched =
        await tester.runAsync(
              () => createThemeCubit({'theme_mode': cubit.state.name}),
            )
            as ThemeCubit;
    expect(relaunched.state, ThemeMode.dark);
    await settleTimers(tester);
  });
}

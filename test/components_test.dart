import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_button.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_date_dialog.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_dialog.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_select.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_text_field.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_toast.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';

Widget _app(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(body: Center(child: child)),
    );

/// Pumps a button that opens [dialog] and records what it closes with.
Future<List<Object?>> _openDialog(WidgetTester tester, Widget dialog) async {
  final results = <Object?>[];
  await tester.pumpWidget(_app(Builder(
    builder: (context) => TextButton(
      onPressed: () async => results.add(await showDialog<Object>(context: context, builder: (_) => dialog)),
      child: const Text('open'),
    ),
  )));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return results;
}

void main() {
  setUpAll(() {
    final sl = DependencyInjectionManager.sl;
    if (!sl.isRegistered<IAppColorScheme>()) {
      sl.registerSingleton<IAppColorScheme>(LightAppColorsScheme());
    }
  });

  group('AppButton', () {
    testWidgets('calls back when enabled', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_app(AppButton.filled(label: 'Go', onPressed: () => taps++)));
      await tester.tap(find.text('Go'));
      expect(taps, 1);
    });

    testWidgets('is dimmed and inert when disabled', (tester) async {
      await tester.pumpWidget(_app(const AppButton.outlined(label: 'Go', onPressed: null)));
      expect(tester.widget<Opacity>(find.ancestor(of: find.text('Go'), matching: find.byType(Opacity))).opacity, 0.3);
      expect(tester.widget<TextButton>(find.byType(TextButton)).onPressed, isNull);
    });

    testWidgets('shows progress and ignores taps while loading', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_app(AppButton.filled(label: 'Go', loading: true, onPressed: () => taps++)));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(AppButton), warnIfMissed: false);
      expect(taps, 0);
    });
  });

  group('AppTextField', () {
    testWidgets('clears its text with the clear button', (tester) async {
      final controller = TextEditingController(text: 'abc');
      await tester.pumpWidget(_app(SizedBox(width: 320, child: AppTextField(controller: controller, label: 'Name'))));
      await tester.tap(find.byTooltip('Delete'));
      await tester.pump();
      expect(controller.text, isEmpty);
      expect(find.byTooltip('Delete'), findsNothing);
    });

    testWidgets('shows the error in place of the caption', (tester) async {
      await tester.pumpWidget(_app(const SizedBox(
        width: 320,
        child: AppTextField(label: 'Name', caption: 'Hint', errorText: 'Wrong'),
      )));
      expect(find.text('Wrong'), findsOneWidget);
      expect(find.text('Hint'), findsNothing);
    });
  });

  group('AppSelect', () {
    testWidgets('picks from the menu and clears its error once valid', (tester) async {
      String? value;
      final form = GlobalKey<FormState>();
      await tester.pumpWidget(_app(StatefulBuilder(
        builder: (context, setState) => SizedBox(
          width: 320,
          child: Form(
            key: form,
            child: AppSelect<String>(
              label: 'Fruit',
              placeholder: 'Pick one',
              value: value,
              items: const [AppSelectItem('a', 'Apple'), AppSelectItem('b', 'Banana')],
              onChanged: (v) => setState(() => value = v),
              validator: (v) => v == null ? 'Required' : null,
            ),
          ),
        ),
      )));
      expect(form.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Required'), findsOneWidget);

      await tester.tap(find.text('Pick one'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Banana'));
      await tester.pumpAndSettle();
      expect(value, 'b');
      expect(find.text('Banana'), findsOneWidget);
      expect(find.text('Required'), findsNothing);
    });

    testWidgets('does not open when disabled', (tester) async {
      await tester.pumpWidget(_app(SizedBox(
        width: 320,
        child: AppSelect<String>(
          value: 'a',
          enabled: false,
          items: const [AppSelectItem('a', 'Apple'), AppSelectItem('b', 'Banana')],
          onChanged: (_) {},
        ),
      )));
      await tester.tap(find.text('Apple'));
      await tester.pumpAndSettle();
      expect(find.text('Banana'), findsNothing);
    });
  });

  testWidgets('AppToast shows a message and hides it', (tester) async {
    await tester.pumpWidget(_app(Builder(
      builder: (context) => TextButton(onPressed: () => AppToast.show(context, 'Saved'), child: const Text('go')),
    )));
    await tester.tap(find.text('go'));
    await tester.pump();
    expect(find.text('Saved'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Saved'), findsNothing);
  });

  group('AppDialog', () {
    testWidgets('confirm closes with true or false', (tester) async {
      final results = await _openDialog(tester, const AppDialog.confirm(title: 'Delete?', message: 'Sure?'));
      await tester.tap(find.text('Yes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(results, [true, false]);
    });

    testWidgets('the close button dismisses with null', (tester) async {
      final results = await _openDialog(tester, const AppDialog.message(title: 'Info', message: 'Done'));
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(results, [null]);
    });

    testWidgets('prompt validates and closes with the text', (tester) async {
      final results = await _openDialog(
        tester,
        AppDialog.prompt(title: 'Rename', validator: (v) => (v ?? '').isEmpty ? 'Required' : null),
      );
      await tester.tap(find.text('OK'));
      await tester.pump();
      expect(find.text('Required'), findsOneWidget);

      await tester.enterText(find.byType(TextField), ' Alpha ');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(results, ['Alpha']);
    });

    testWidgets('form submits only valid fields and blocks dismissal while submitting', (tester) async {
      var submits = 0;
      Widget form({bool submitting = false}) => _app(AppDialog.form(
            title: 'Project',
            submitting: submitting,
            onSubmit: () => submits++,
            fields: [AppTextField(validator: (v) => (v ?? '').isEmpty ? 'Required' : null)],
          ));
      await tester.pumpWidget(form());
      await tester.tap(find.text('OK'));
      await tester.pump();
      expect(submits, 0);

      await tester.enterText(find.byType(TextField), 'Alpha');
      await tester.tap(find.text('OK'));
      expect(submits, 1);

      await tester.pumpWidget(form(submitting: true));
      expect(find.byTooltip('Close'), findsNothing);
    });
  });

  group('AppDateDialog', () {
    testWidgets('single closes with the picked day', (tester) async {
      final results = await _openDialog(tester, AppDateDialog.single(initialDate: DateTime(2026, 5, 9)));
      await tester.tap(find.text('20'));
      await tester.pump();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(results, [DateTime(2026, 5, 20)]);
    });

    testWidgets('range needs both ends before OK', (tester) async {
      final results = await _openDialog(
        tester,
        AppDateDialog.range(initialRange: DateTimeRange(start: DateTime(2026, 5, 4), end: DateTime(2026, 5, 4))),
      );
      await tester.tap(find.text('10'));
      await tester.pump();
      expect(tester.widget<AppButton>(find.widgetWithText(AppButton, 'OK')).onPressed, isNull);
      await tester.tap(find.text('14'));
      await tester.pump();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(results, [DateTimeRange(start: DateTime(2026, 5, 10), end: DateTime(2026, 5, 14))]);
    });
  });
}

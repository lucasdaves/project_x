import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_x/core/presentation/shared_responsive_shell.dart';
import 'package:project_x/core/theme/app_theme.dart';
import 'package:project_x/core/theme/build_context_extensions.dart';
import 'package:project_x/l10n/app_localizations.dart';

void main() {
  group('SharedResponsiveShell navigation', () {
    testWidgets('wide landscape starts expanded and can collapse', (
      tester,
    ) async {
      _setViewport(tester, const Size(1280, 800));
      await tester.pumpWidget(_testApp(body: const Text('Body')));

      expect(find.byType(NavigationDrawer), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);

      await tester.tap(find.byTooltip('Recolher navegação'));
      await tester.pumpAndSettle();

      expect(find.byType(NavigationDrawer), findsNothing);
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(
        tester.widget<NavigationRail>(find.byType(NavigationRail)).labelType,
        NavigationRailLabelType.none,
      );
      expect(find.byTooltip('Expandir navegação'), findsOneWidget);
    });

    testWidgets('intermediate landscape defaults to the collapsed rail', (
      tester,
    ) async {
      _setViewport(tester, const Size(800, 600));
      await tester.pumpWidget(_testApp(body: const Text('Body')));

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationDrawer), findsNothing);
      expect(
        tester.widget<NavigationRail>(find.byType(NavigationRail)).extended,
        isFalse,
      );
    });

    testWidgets('single destination works in the collapsed landscape slot', (
      tester,
    ) async {
      _setViewport(tester, const Size(800, 600));
      var selectedIndex = -1;
      await tester.pumpWidget(
        _testApp(
          body: const Text('Body'),
          destinations: const [
            SharedShellDestination(label: 'Início', icon: Icons.home_outlined),
          ],
          onDestinationSelected: (index) => selectedIndex = index,
        ),
      );

      expect(find.byType(NavigationRail), findsNothing);
      expect(find.byTooltip('Início'), findsOneWidget);
      await tester.tap(find.byTooltip('Início'));
      expect(selectedIndex, 0);
    });

    testWidgets('portrait opens a modal drawer and handles Escape', (
      tester,
    ) async {
      _setViewport(tester, const Size(400, 800));
      await tester.pumpWidget(_testApp(body: const Text('Body')));

      expect(find.byType(NavigationRail), findsNothing);
      expect(find.byType(NavigationDrawer), findsNothing);
      final openButton = find.byTooltip('Abrir navegação');
      expect(openButton, findsOneWidget);
      expect(tester.getSemantics(openButton).tooltip, 'Abrir navegação');

      await tester.tap(openButton);
      await tester.pumpAndSettle();
      expect(find.text('Clientes'), findsOneWidget);
      expect(find.text('Projetos'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(find.text('Clientes'), findsNothing);
      expect(tester.binding.focusManager.primaryFocus, isNotNull);
    });

    testWidgets('portrait destination reports the configured selection', (
      tester,
    ) async {
      _setViewport(tester, const Size(400, 800));
      var selectedIndex = -1;
      await tester.pumpWidget(
        _testApp(
          body: const Text('Body'),
          onDestinationSelected: (index) => selectedIndex = index,
        ),
      );

      await tester.tap(find.byTooltip('Abrir navegação'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Projetos'));
      await tester.pumpAndSettle();

      expect(selectedIndex, 1);
      expect(find.text('Clientes'), findsNothing);
    });

    testWidgets('rapid orientation changes leave the drawer reusable', (
      tester,
    ) async {
      _setViewport(tester, const Size(400, 800));
      await tester.pumpWidget(_testApp(body: const Text('Body')));

      await tester.tap(find.byTooltip('Abrir navegação'));
      await tester.pumpAndSettle();
      expect(find.text('Clientes'), findsOneWidget);

      _setViewport(tester, const Size(1280, 800));
      await tester.pump();
      _setViewport(tester, const Size(400, 800));
      await tester.pumpAndSettle();

      expect(find.text('Clientes'), findsNothing);
      await tester.tap(find.byTooltip('Abrir navegação'));
      await tester.pumpAndSettle();
      expect(find.text('Clientes'), findsOneWidget);
    });
  });

  testWidgets('body state and system text scale survive resizing', (
    tester,
  ) async {
    _setViewport(tester, const Size(400, 800));
    await tester.pumpWidget(
      _testApp(
        mediaQueryBuilder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.8),
          ),
          child: child!,
        ),
        body: const _StatefulBodyProbe(),
      ),
    );

    await tester.enterText(
        find.byKey(const ValueKey('shell-body-input')), 'mantido');
    await tester.pump();
    expect(find.text('mantido').last, findsOneWidget);
    expect(
        tester.getSize(find.text('Escala do sistema')).height, greaterThan(24));

    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    expect(find.text('Projetos'), findsOneWidget);

    _setViewport(tester, const Size(1280, 800));
    await tester.pumpAndSettle();

    expect(find.text('mantido').last, findsOneWidget);
    expect(find.byType(NavigationDrawer), findsOneWidget);
    expect(find.byTooltip('Recolher navegação'), findsOneWidget);
    expect(
      tester
          .widget<Scaffold>(find.byType(Scaffold))
          .drawerEnableOpenDragGesture,
      isFalse,
    );
    expect(find.text('Projetos'), findsOneWidget);
  });
}

Widget _testApp({
  required Widget body,
  ValueChanged<int>? onDestinationSelected,
  TransitionBuilder? mediaQueryBuilder,
  List<SharedShellDestination>? destinations,
}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    locale: const Locale('pt', 'BR'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    builder: mediaQueryBuilder,
    home: SharedResponsiveShell(
      title: const Text('ProjectX'),
      selectedIndex: 0,
      destinations: destinations ??
          const [
            SharedShellDestination(
                label: 'Clientes', icon: Icons.people_outline),
            SharedShellDestination(
                label: 'Projetos', icon: Icons.folder_outlined),
          ],
      onDestinationSelected: onDestinationSelected ?? (_) {},
      body: body,
    ),
  );
}

void _setViewport(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
}

class _StatefulBodyProbe extends StatefulWidget {
  const _StatefulBodyProbe();

  @override
  State<_StatefulBodyProbe> createState() => _StatefulBodyProbeState();
}

class _StatefulBodyProbeState extends State<_StatefulBodyProbe> {
  String value = '';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          key: const ValueKey('shell-body-input'),
          onChanged: (nextValue) => setState(() => value = nextValue),
        ),
        Text(value),
        Text('Escala do sistema', style: context.textTheme.bodyLarge),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_x/utils/app_enum.dart';
import 'package:project_x/utils/app_responsive.dart';
import 'package:project_x/view/widgets/fields/widget_selectorfield.dart';

void main() {
  late TextEditingController controller;

  setUp(() {
    controller = TextEditingController(text: 'Option B');
    AppResponsive.instance.realDevice = DeviceSpec(
      ScreenOrientation.Landscape,
      720,
      1280,
    );
  });

  tearDown(() => controller.dispose());

  testWidgets('initializes from controller and updates on selection', (
    tester,
  ) async {
    var callbackCount = 0;
    Widget buildField() => MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 400,
                child: WidgetSelectorField(
                  model: WidgetSelectorFieldModel(
                    controller: controller,
                    options: const ['Option A', 'Option B'],
                    function: () => callbackCount++,
                  ),
                ),
              ),
            ),
          ),
        );

    await tester.pumpWidget(buildField());

    final dropdown = tester.widget<DropdownButtonFormField<String>>(
      find.byType(DropdownButtonFormField<String>),
    );
    expect(dropdown.initialValue, 'Option B');
    final fieldState = tester.state<FormFieldState<String>>(
      find.byType(DropdownButtonFormField<String>),
    );
    expect(fieldState.value, 'Option B');

    controller.text = 'Option A';
    await tester.pumpWidget(buildField());
    expect(fieldState.value, 'Option A');

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Option B').last);
    await tester.pumpAndSettle();

    expect(controller.text, 'Option B');
    expect(fieldState.value, 'Option B');
    expect(callbackCount, 1);
  });
}

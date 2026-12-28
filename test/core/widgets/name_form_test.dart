import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umdeutsch/core/widgets/form_input.dart';

void main() {
  testWidgets('reports the trimmed name as the learner types', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final reportedNames = <String>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FormInput(
            controller: controller,
            labelText: 'Your name',
            hintText: 'Your name',
            helperText: 'Just a name. No account needed.',
            onNameChanged: reportedNames.add,
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), '  Ada  ');

    expect(reportedNames, ['Ada']);
  });
}

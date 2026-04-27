import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polymarq_flutter_assessment/app/app.dart';
import 'package:polymarq_flutter_assessment/core/constant/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('boots the assessment shell', (tester) async {
    SharedPreferences.setMockInitialValues({
      'assessment.documents': '[]',
      'assessment.task_board': '[]',
    });
    final sharedPreferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sharedPreferences),
        ],
        child: const SwampAssessmentApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Smart waste operations console'), findsOneWidget);
    expect(find.text('Task board'), findsOneWidget);
    expect(find.text('Verification'), findsWidgets);
  });
}

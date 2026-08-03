import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ifiye_english/core/storage/local_storage_service.dart';
import 'package:ifiye_english/providers/app_provider.dart';
import 'package:ifiye_english/screens/home/home_screen.dart';
import 'package:ifiye_english/screens/lessons/lessons_screen.dart';
import 'package:ifiye_english/screens/levels/levels_screen.dart';
import 'package:ifiye_english/screens/profile/profile_screen.dart';
import 'package:ifiye_english/screens/shell/app_shell.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Home and Learn screens display real A1 Unit 1 content', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.create();
    final state = AppProvider(storage);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: Scaffold(body: HomeScreen())),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();

    expect(find.text('Alphabet and Basic Sounds'), findsOneWidget);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: Scaffold(body: LessonsScreen())),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();

    expect(find.text('Alphabet and Basic Sounds'), findsOneWidget);
    expect(find.text('The English Alphabet'), findsOneWidget);

    await state.recordUnitQuizScore('a1-u01', 70);
    await tester.pump();
    await tester.tap(find.text('Unit 2'));
    await tester.pump();

    expect(find.text('Greetings and Introductions'), findsOneWidget);
    expect(find.text('Basic Greetings'), findsOneWidget);

    await state.recordUnitQuizScore('a1-u02', 70);
    await tester.pump();
    await tester.tap(find.text('Unit 3'));
    await tester.pump();

    expect(find.text('Numbers and Personal Information'), findsOneWidget);
    expect(find.text('Numbers 0–20'), findsOneWidget);

    final unitFourChip = find.widgetWithText(ChoiceChip, 'Unit 4');
    expect(
      find.descendant(
        of: unitFourChip,
        matching: find.byIcon(Icons.lock_outline),
      ),
      findsOneWidget,
    );
    await state.recordUnitQuizScore('a1-u03', 70);
    await tester.pump();
    await tester.tap(unitFourChip);
    await tester.pump();

    expect(find.text('Family and People'), findsOneWidget);
    expect(find.text('Family Members'), findsOneWidget);

    final unitFiveChip = find.widgetWithText(ChoiceChip, 'Unit 5');
    expect(
      find.descendant(
        of: unitFiveChip,
        matching: find.byIcon(Icons.lock_outline),
      ),
      findsOneWidget,
    );
    expect(state.hasPassedUnit('a1-u04'), isFalse);

    await state.recordUnitQuizScore('a1-u04', 70);
    await tester.pump();
    await tester.ensureVisible(unitFiveChip);
    await tester.pump();
    await tester.tap(unitFiveChip);
    await tester.pump();

    expect(find.text('Daily Activities and Routines'), findsOneWidget);
    expect(find.text('Morning Activities'), findsOneWidget);

    final unitSixChip = find.widgetWithText(ChoiceChip, 'Unit 6');
    expect(
      find.descendant(
        of: unitSixChip,
        matching: find.byIcon(Icons.lock_outline),
      ),
      findsOneWidget,
    );
    expect(state.hasPassedUnit('a1-u05'), isFalse);

    await state.recordUnitQuizScore('a1-u05', 70);
    await tester.pump();
    await tester.ensureVisible(unitSixChip);
    await tester.pump();
    await tester.tap(unitSixChip);
    await tester.pump();

    expect(find.text('Time, Days and Months'), findsOneWidget);
    expect(find.text('Asking and Telling the Time'), findsOneWidget);

    final unitSevenChip = find.widgetWithText(ChoiceChip, 'Unit 7');
    expect(
      find.descendant(
        of: unitSevenChip,
        matching: find.byIcon(Icons.lock_outline),
      ),
      findsOneWidget,
    );
    expect(state.hasPassedUnit('a1-u06'), isFalse);

    await state.recordUnitQuizScore('a1-u06', 70);
    await tester.pump();
    await tester.ensureVisible(unitSevenChip);
    await tester.pump();
    await tester.tap(unitSevenChip);
    await tester.pump();

    expect(find.text('Food and Drinks'), findsOneWidget);
    expect(find.text('Common Foods'), findsOneWidget);

    final unitEightChip = find.widgetWithText(ChoiceChip, 'Unit 8');
    expect(
      find.descendant(
        of: unitEightChip,
        matching: find.byIcon(Icons.lock_outline),
      ),
      findsOneWidget,
    );
    expect(state.hasPassedUnit('a1-u07'), isFalse);

    await state.recordUnitQuizScore('a1-u07', 70);
    await tester.pump();
    await tester.ensureVisible(unitEightChip);
    await tester.pump();
    await tester.tap(unitEightChip);
    await tester.pump();

    expect(find.text('Home and Objects'), findsOneWidget);
    expect(find.text('Types of Homes'), findsOneWidget);

    final unitNineChip = find.widgetWithText(ChoiceChip, 'Unit 9');
    expect(
      find.descendant(
        of: unitNineChip,
        matching: find.byIcon(Icons.lock_outline),
      ),
      findsOneWidget,
    );
    expect(state.hasPassedUnit('a1-u08'), isFalse);

    await state.recordUnitQuizScore('a1-u08', 70);
    await tester.pump();
    await tester.ensureVisible(unitNineChip);
    await tester.pump();
    await tester.tap(unitNineChip);
    await tester.pump();

    expect(find.text('Places and Directions'), findsOneWidget);
    expect(find.text('Places in a Town or City'), findsOneWidget);

    final unitTenChip = find.widgetWithText(ChoiceChip, 'Unit 10');
    expect(
      find.descendant(
        of: unitTenChip,
        matching: find.byIcon(Icons.lock_outline),
      ),
      findsOneWidget,
    );
    expect(state.hasPassedUnit('a1-u09'), isFalse);

    await state.recordUnitQuizScore('a1-u09', 70);
    await tester.pump();
    await tester.ensureVisible(unitTenChip);
    await tester.pump();
    await tester.tap(unitTenChip);
    await tester.pump();

    expect(find.text('Basic Conversations'), findsOneWidget);
    expect(find.text('Starting a Conversation'), findsOneWidget);

    final finalReviewChip = find.widgetWithText(ChoiceChip, 'Final Review');
    expect(
      find.descendant(
        of: finalReviewChip,
        matching: find.byIcon(Icons.lock_outline),
      ),
      findsOneWidget,
    );
    expect(state.hasPassedUnit('a1-u10'), isFalse);

    await state.recordUnitQuizScore('a1-u10', 70);
    await tester.pump();
    await tester.ensureVisible(finalReviewChip);
    await tester.tap(finalReviewChip);
    await tester.pump();

    expect(find.text('A1 Final Review'), findsOneWidget);
    expect(find.text('Vocabulary Review'), findsOneWidget);

    final finalExamChip = find.widgetWithText(ChoiceChip, 'Final Exam');
    expect(
      find.descendant(
        of: finalExamChip,
        matching: find.byIcon(Icons.lock_outline),
      ),
      findsOneWidget,
    );

    await state.completeFinalReview(70);
    await tester.pump();
    expect(
      find.descendant(
        of: finalExamChip,
        matching: find.byIcon(Icons.lock_open_outlined),
      ),
      findsOneWidget,
    );

    await tester.ensureVisible(finalExamChip);
    await tester.tap(finalExamChip);
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();

    expect(find.text('A1 Final Level Exam'), findsWidgets);
    expect(find.text('80'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);
  });

  testWidgets('LevelsScreen navigation and empty level state tests', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.create();
    final state = AppProvider(storage);

    // Build the LevelsScreen wrapped with all necessary providers
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: Scaffold(body: LevelsScreen())),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();

    // Verify levels screen lists the levels
    expect(find.text('Heerarka CEFR'), findsOneWidget);
    expect(find.text('A1'), findsOneWidget);
    expect(find.text('A2'), findsOneWidget);
    expect(find.text('B1'), findsNothing);
    expect(find.text('B2'), findsNothing);
    expect(find.text('C1'), findsNothing);
    expect(find.text('C2'), findsNothing);
  });

  testWidgets('Home and Profile switch to A2 after passing A1', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.create();
    final state = AppProvider(storage);
    await state.finishLevelFinalExam('A1', 75, 75, const {});

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: Scaffold(body: HomeScreen())),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();

    expect(find.text('A2 • Elementary'), findsOneWidget);
    expect(find.text('Past Events and Experiences'), findsOneWidget);
    expect(find.textContaining('Casharrada A2 Unit 1'), findsOneWidget);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: ProfileScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('Heerka A2'), findsOneWidget);
    expect(find.text('A2 waa furanyahay'), findsOneWidget);
    expect(find.text('B1'), findsNothing);

    state.setNavIndex(2);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: AppShell()),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();

    expect(find.text('Past Events and Experiences'), findsOneWidget);
    expect(find.text('A1 – Beginner'), findsNothing);
  });
}

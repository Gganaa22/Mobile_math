import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:byatshan_math/exercise_page.dart';
import 'package:byatshan_math/result_view.dart';

void main() {
  testWidgets('Шалгахаас өмнө алгасахгүй, шалгасны дараа сонголт солигдохгүй', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExercisePage(
      lesson: {'id': 11, 'title': 'Нэмэх'},
      items: [
        {'question':'8 + 7 = ?', 'options':['13','14','15','16'], 'correct_index':2, 'explanation':'8 + 2 + 5 = 15'},
        {'question':'6 + 5 = ?', 'options':['10','11','12','13'], 'correct_index':1, 'explanation':'6 + 4 + 1 = 11'},
      ],
    )));
    FilledButton button(String text) => tester.widget<FilledButton>(find.widgetWithText(FilledButton, text));
    expect(button('Шалгах').onPressed, isNull);
    expect(button('Дараагийнх').onPressed, isNull);
    await tester.tap(find.text('14'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Шалгах'));
    await tester.tap(find.text('Шалгах'));
    await tester.pumpAndSettle();
    expect(find.text('✓ 15'), findsOneWidget);
    expect(button('Шалгах').onPressed, isNull);
    await tester.ensureVisible(find.text('Дараагийнх'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Дараагийнх'));
    await tester.pumpAndSettle();
    expect(find.text('6 + 5 = ?'), findsOneWidget);
    expect(button('Шалгах').onPressed, isNull);
  });
  testWidgets('Бүх хариулт зөв бол давтах товчгүй', (tester) async {
    await tester.pumpWidget(MaterialApp(home: ResultView(
      result: const {'total_questions':2,'correct_count':2,'score':20,'stars':3},
      restart: (review) {},
    )));
    expect(find.text('20/20 оноо'), findsOneWidget);
    expect(find.text('Алдсан бодлогоо давтах'), findsNothing);
  });
}

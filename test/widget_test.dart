
import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/main.dart';

void main() {
  testWidgets('Book Nook app builds successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const BookNookApp());

    expect(find.text('Book Nook'), findsOneWidget);
  });
}

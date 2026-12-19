import 'package:flutter_test/flutter_test.dart';
import 'package:tecnostore/main.dart';

void main() {
  testWidgets('La aplicación TecnoStore inicia correctamente',
      (WidgetTester tester) async {
    await tester.pumpWidget(const TecnoStoreApp());

    expect(find.text('TecnoStore'), findsWidgets);
  });
}
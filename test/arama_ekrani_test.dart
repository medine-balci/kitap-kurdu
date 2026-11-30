import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kitap_kurdu/screens/arama_ekrani.dart';

void main() {
  testWidgets('Arama ekrani baslangicta doğru açılır', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AramaEkrani()));

    expect(find.text('Kitap Ara'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Aramak için bir şeyler yaz.'), findsOneWidget);
  });

  testWidgets('Boş arama yapılırsa istek başlamaz', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AramaEkrani()));

    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.byIcon(Icons.search));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Aramak için bir şeyler yaz.'), findsOneWidget);
  });
}

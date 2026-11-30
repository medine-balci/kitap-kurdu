import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kitap_kurdu/providers/kitap_provider.dart';
import 'package:kitap_kurdu/screens/ilerleme_ekrani.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Kitap yokken ilerleme ekranı yönlendirme mesajı gösterir',
      (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => KitapProvider(),
        child: const MaterialApp(home: IlerlemeEkrani()),
      ),
    );
    expect(find.text('Okuma İlerlemesi'), findsOneWidget);
    expect(find.text('Önce kitaplığına bir kitap ekle.'), findsOneWidget);
  });
}
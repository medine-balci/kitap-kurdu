import 'package:flutter_test/flutter_test.dart';
import 'package:kitap_kurdu/models/isbn_ayiklayici.dart';

void main() {
  test('geçerli 13 haneli ISBN aynen döner', () {
    expect(isbnAyikla('9780140328721'), '9780140328721');
  });

  test('tire ve boşluklar temizlenir', () {
    expect(isbnAyikla('978-0-14-032872-1'), '9780140328721');
  });

  test('kontrol hanesi yanlışsa null döner', () {
    expect(isbnAyikla('9780140328722'), isNull);
  });

  test('kitap olmayan barkod ve boş değer null döner', () {
    expect(isbnAyikla('4006381333931'), isNull);
    expect(isbnAyikla(null), isNull);
    expect(isbnAyikla('abc'), isNull);
  });

  test('10 haneli ISBN kabul edilir', () {
    expect(isbnAyikla('0-306-40615-2'), '0306406152');
  });
}
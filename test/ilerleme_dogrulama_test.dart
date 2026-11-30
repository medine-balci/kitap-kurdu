import 'package:flutter_test/flutter_test.dart';
import 'package:kitap_kurdu/models/ilerleme_dogrulama.dart';

void main() {
  group('Sayfa numarası', () {
    test('boş bırakılamaz', () {
      expect(IlerlemeDogrulama.sayfa('', 160), isNotNull);
      expect(IlerlemeDogrulama.sayfa(' ', 160), isNotNull);
      expect(IlerlemeDogrulama.sayfa(null, 160), isNotNull);
    });

    test('sayı olmalı', () {
      expect(IlerlemeDogrulama.sayfa('abc', 160), isNotNull);
      expect(IlerlemeDogrulama.sayfa('12a', 160), isNotNull);
    });

    test('1den küçük olamaz', () {
      expect(IlerlemeDogrulama.sayfa('0', 160), isNotNull);
      expect(IlerlemeDogrulama.sayfa('-5', 160), isNotNull);
    });

    test('toplam sayfadan büyük olamaz', () {
      expect(IlerlemeDogrulama.sayfa('161', 160), isNotNull);
      expect(IlerlemeDogrulama.sayfa('1000', 160), isNotNull);
    });

    test('geçerli sayfa hata vermez', () {
      expect(IlerlemeDogrulama.sayfa('1', 160), isNull);
      expect(IlerlemeDogrulama.sayfa('104', 160), isNull);
      expect(IlerlemeDogrulama.sayfa('160', 160), isNull);
    });
  });

  group('Alıntı', () {
    test('boş bırakılabilir', () {
      expect(IlerlemeDogrulama.alinti(''), isNull);
      expect(IlerlemeDogrulama.alinti(null), isNull);
    });

    test('500 karakterden uzun olamaz', () {
      expect(IlerlemeDogrulama.alinti('a' * 500), isNull);
      expect(IlerlemeDogrulama.alinti('a' * 501), isNotNull);
    });
  });
}
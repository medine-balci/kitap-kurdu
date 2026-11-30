import 'package:flutter_test/flutter_test.dart';
import 'package:kitap_kurdu/models/kitap_dogrulama.dart';

void main() {
  group('Kitap adı', () {
    test('boş olunca hata verir', () {
      expect(KitapDogrulama.ad(''), isNotNull);
      expect(KitapDogrulama.ad('   '), isNotNull);
      expect(KitapDogrulama.ad(null), isNotNull);
    });

    test('dolu olunca hata vermez', () {
      expect(KitapDogrulama.ad('Simyacı'), isNull);
    });

    test('150 karakterden uzun olunca hata verir', () {
      expect(KitapDogrulama.ad('a' * 151), isNotNull);
    });
  });

  group('Yazar', () {
    test('boş olunca hata verir', () {
      expect(KitapDogrulama.yazar(''), isNotNull);
    });

    test('dolu olunca hata vermez', () {
      expect(KitapDogrulama.yazar('Paulo Coelho'), isNull);
    });
  });

  group('Sayfa sayısı', () {
    test('boş olunca hata verir', () {
      expect(KitapDogrulama.sayfaSayisi(''), isNotNull);
    });

    test('sayı olmayınca hata verir', () {
      expect(KitapDogrulama.sayfaSayisi('abc'), isNotNull);
      expect(KitapDogrulama.sayfaSayisi('12.5'), isNotNull);
    });

    test('sıfır ve negatif sayıda hata verir', () {
      expect(KitapDogrulama.sayfaSayisi('0'), isNotNull);
      expect(KitapDogrulama.sayfaSayisi('-5'), isNotNull);
    });

    test('10000 üstünde hata verir', () {
      expect(KitapDogrulama.sayfaSayisi('10001'), isNotNull);
    });

    test('geçerli sayıda hata vermez', () {
      expect(KitapDogrulama.sayfaSayisi('188'), isNull);
      expect(KitapDogrulama.sayfaSayisi('10000'), isNull);
    });
  });

  group('ISBN', () {
    test('boş bırakılabilir', () {
      expect(KitapDogrulama.isbn(''), isNull);
      expect(KitapDogrulama.isbn(null), isNull);
    });

    test('13 haneli ve tireli ISBN geçerlidir', () {
      expect(KitapDogrulama.isbn('9780140449136'), isNull);
      expect(KitapDogrulama.isbn('978-0-14-044913-6'), isNull);
    });

    test('10 haneli ISBN geçerlidir', () {
      expect(KitapDogrulama.isbn('0140449132'), isNull);
    });

    test('yanlış uzunlukta ya da harfli ISBN hata verir', () {
      expect(KitapDogrulama.isbn('12345'), isNotNull);
      expect(KitapDogrulama.isbn('abcdefghijklm'), isNotNull);
    });
  });
}
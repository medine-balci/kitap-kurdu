import 'package:flutter_test/flutter_test.dart';
import 'package:kitap_kurdu/models/ilerleme.dart';

void main() {
  group('ilerlemeOrani', () {
    test('yarısı okunan kitapta oran 0.5 olur', () {
      expect(ilerlemeOrani(100, 200), 0.5);
    });

    test('kaldığı sayfa 0 ise oran 0 olur', () {
      expect(ilerlemeOrani(0, 200), 0);
    });

    test('sayfa sayısı 0 ise oran 0 olur', () {
      expect(ilerlemeOrani(50, 0), 0);
    });

    test('kaldığı sayfa toplamı geçerse oran 1 ile sınırlanır', () {
      expect(ilerlemeOrani(250, 200), 1);
    });
  });

  group('ilerlemeYuzdesi', () {
    test('yarısı okunan kitapta yüzde 50 olur', () {
      expect(ilerlemeYuzdesi(100, 200), 50);
    });

    test('yüzde en yakın tam sayıya yuvarlanır', () {
      expect(ilerlemeYuzdesi(1, 3), 33);
      expect(ilerlemeYuzdesi(2, 3), 67);
    });

    test('kitap bitince yüzde 100 olur', () {
      expect(ilerlemeYuzdesi(200, 200), 100);
    });

    test('geçersiz değerlerde yüzde 0 olur', () {
      expect(ilerlemeYuzdesi(-5, 200), 0);
    });
  });
}
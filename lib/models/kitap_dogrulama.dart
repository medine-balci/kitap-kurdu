class KitapDogrulama {
  static String? ad(String? deger) {
    final metin = deger?.trim() ?? '';
    if (metin.isEmpty) return 'Kitap adı boş olamaz.';
    if (metin.length > 150) {
      return 'Kitap adı en fazla 150 karakter olabilir.';
    }
    return null;
  }

  static String? yazar(String? deger) {
    final metin = deger?.trim() ?? '';
    if (metin.isEmpty) return 'Yazar adı boş olamaz.';
    if (metin.length > 100) {
      return 'Yazar adı en fazla 100 karakter olabilir.';
    }
    return null;
  }

  static String? sayfaSayisi(String? deger) {
    final metin = deger?.trim() ?? '';
    if (metin.isEmpty) return 'Sayfa sayısı boş olamaz.';
    final sayi = int.tryParse(metin);
    if (sayi == null) return 'Sayfa sayısı bir sayı olmalı.';
    if (sayi < 1) return 'Sayfa sayısı en az 1 olmalı.';
    if (sayi > 10000) return 'Sayfa sayısı en fazla 10000 olabilir.';
    return null;
  }

  /// ISBN isteğe bağlıdır. Doluysa 10 ya da 13 haneli olmalıdır.
  static String? isbn(String? deger) {
    final metin = deger?.trim() ?? '';
    if (metin.isEmpty) return null;
    final temiz = metin.replaceAll('-', '').replaceAll(' ', '');
    final gecerli = RegExp(r'^(\d{13}|\d{9}[\dXx])$');
    if (!gecerli.hasMatch(temiz)) return 'ISBN 10 ya da 13 haneli olmalı.';
    return null;
  }
}
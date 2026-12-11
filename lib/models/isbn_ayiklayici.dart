/// Barkoddan okunan metinden temiz bir ISBN çıkarır.
/// Geçerli bir kitap barkodu değilse null döner.
String? isbnAyikla(String? ham) {
  if (ham == null) return null;
  final temiz = ham.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();

  if (RegExp(r'^\d{13}$').hasMatch(temiz)) {
    if (!temiz.startsWith('978') && !temiz.startsWith('979')) return null;
    return _kontrolHanesiDogru(temiz) ? temiz : null;
  }
  if (RegExp(r'^\d{9}[\dX]$').hasMatch(temiz)) return temiz;
  return null;
}

bool _kontrolHanesiDogru(String kod) {
  var toplam = 0;
  for (var i = 0; i < 12; i++) {
    final rakam = int.parse(kod[i]);
    toplam += i.isEven ? rakam : rakam * 3;
  }
  final kontrol = (10 - toplam % 10) % 10;
  return kontrol == int.parse(kod[12]);
}
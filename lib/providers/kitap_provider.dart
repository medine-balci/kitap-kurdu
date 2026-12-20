import 'package:flutter/foundation.dart';
import '../models/alinti.dart';
import '../models/ilerleme.dart';
import '../models/kitap.dart';
import '../models/okuma_kaydi.dart';
import '../models/raflar.dart';
import '../services/veritabani_servisi.dart';

/// Kitap listesini, seçili rafı ve okuma ilerlemesini tutar.
/// Ekranlar veriyi veritabanından değil, buradan alır.
class KitapProvider extends ChangeNotifier {
  final VeritabaniServisi _servis = VeritabaniServisi.instance;
  List<Kitap> _tumKitaplar = [];
  List<Alinti> _tumAlintilar = [];
  final Map<int, int> _sonSayfalar = {};
  String? _seciliRaf;
  bool _yukleniyor = false;
  String? _hata;

  String? get seciliRaf => _seciliRaf;
  bool get yukleniyor => _yukleniyor;
  String? get hata => _hata;

  /// Raf filtresinden bağımsız, tüm kitaplar.
  List<Kitap> get tumKitaplar => List.unmodifiable(_tumKitaplar);

  /// Tüm kitapların alıntıları (en yeni en üstte).
  List<Alinti> get tumAlintilar => List.unmodifiable(_tumAlintilar);

  List<Kitap> get kitaplar {
    if (_seciliRaf == null) return List.unmodifiable(_tumKitaplar);
    return _tumKitaplar.where((k) => k.raf == _seciliRaf).toList();
  }

  Kitap? kitapBul(int id) {
    for (final kitap in _tumKitaplar) {
      if (kitap.id == id) return kitap;
    }
    return null;
  }

        int sonSayfa(int kitapId) {
    final kitap = kitapBul(kitapId);
    if (kitap != null) {
      // Bitti rafındaki kitap tamamen okunmuş sayılır.
      if (kitap.raf == Raflar.bitti) return kitap.sayfaSayisi;
      // Okunacak rafındaki kitap henüz başlanmamış sayılır.
      if (kitap.raf == Raflar.okunacak) return 0;
      // Okunuyor rafında tüm sayfalar kayıtlıysa kitap yeniden başlamış sayılır.
      final kayitli = _sonSayfalar[kitapId] ?? 0;
      if (kayitli >= kitap.sayfaSayisi) return 0;
    }
    return _sonSayfalar[kitapId] ?? 0;
  }

  double ilerleme(Kitap kitap) {
    final id = kitap.id;
    if (id == null) return 0;
    return ilerlemeOrani(sonSayfa(id), kitap.sayfaSayisi);
  }

  Future<void> yukle() async {
    _yukleniyor = true;
    _hata = null;
    notifyListeners();
    try {
      _tumKitaplar = await _servis.kitaplariGetir();
      _sonSayfalar.clear();
      for (final kitap in _tumKitaplar) {
        final id = kitap.id;
        if (id == null) continue;
        final kayit = await _servis.sonOkumaKaydi(id);
        if (kayit != null) _sonSayfalar[id] = kayit.kaldigiSayfa;
      }
      _tumAlintilar = await _servis.alintilariGetir();
    } catch (e) {
      _hata = 'Kitaplar yüklenemedi: $e';
    }
    _yukleniyor = false;
    notifyListeners();
  }

  void rafSec(String? raf) {
    _seciliRaf = raf;
    notifyListeners();
  }

  Future<void> kitapEkle(Kitap kitap) async {
    await _servis.kitapEkle(kitap);
    await yukle();
  }

  Future<void> kitapSil(int id) async {
    await _servis.kitapSil(id);
    await yukle();
  }

  Future<void> rafDegistir(Kitap kitap, String yeniRaf) async {
    final guncel = Kitap(
      id: kitap.id,
      ad: kitap.ad,
      yazar: kitap.yazar,
      sayfaSayisi: kitap.sayfaSayisi,
      isbn: kitap.isbn,
      kapakUrl: kitap.kapakUrl,
      raf: yeniRaf,
      eklenmeTarihi: kitap.eklenmeTarihi,
    );
    await _servis.kitapGuncelle(guncel);
    await yukle();
  }

  /// Kaldığın sayfayı kaydeder. Son sayfaya geldiyse kitap "Bitti" rafına,
  /// okumaya başladıysa "Okunuyor" rafına geçer.
  Future<void> okumaKaydiEkle(Kitap kitap, int sayfa) async {
    final id = kitap.id;
    if (id == null) return;
    await _servis.okumaKaydiEkle(
      OkumaKaydi(
        kitapId: id,
        kaldigiSayfa: sayfa,
        tarih: DateTime.now().toIso8601String(),
      ),
    );
    String? yeniRaf;
    if (sayfa >= kitap.sayfaSayisi) {
      yeniRaf = Raflar.bitti;
    } else if (kitap.raf == Raflar.okunacak || kitap.raf == Raflar.bitti) {
      yeniRaf = Raflar.okunuyor;
    }
    if (yeniRaf != null && yeniRaf != kitap.raf) {
      await rafDegistir(kitap, yeniRaf);
    } else {
      await yukle();
    }
  }

  Future<void> alintiEkle(
    int kitapId,
    String metin,
    int sayfa, {
    String? fotoYolu,
  }) async {
    await _servis.alintiEkle(
      Alinti(
        kitapId: kitapId,
        metin: metin,
        fotoYolu: fotoYolu,
        sayfa: sayfa,
        tarih: DateTime.now().toIso8601String(),
      ),
    );
    await yukle();
  }

  Future<List<Alinti>> alintilariGetir(int kitapId) {
    return _servis.alintilariGetir(kitapId: kitapId);
  }
  
  Future<void> kitapGuncelle(Kitap kitap) async {
    await _servis.kitapGuncelle(kitap);
    await yukle();
  }
}
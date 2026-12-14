import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kitap.dart';
import '../models/kitap_dogrulama.dart';
import '../providers/kitap_provider.dart';
import '../services/kitap_api_servisi.dart';
import 'barkod_ekrani.dart';
import 'arama_detay_ekrani.dart';

class AramaEkrani extends StatefulWidget {
  const AramaEkrani({super.key});

  @override
  State<AramaEkrani> createState() => _AramaEkraniState();
}

class _AramaEkraniState extends State<AramaEkrani> {
  final KitapApiServisi _servis = KitapApiServisi();
  final TextEditingController _kutu = TextEditingController();

  List<Kitap> _sonuclar = [];
  bool _yukleniyor = false;
  bool _arandi = false;
  String? _hata;

  @override
  void dispose() {
    _kutu.dispose();
    super.dispose();
  }

  Future<void> _ara() async {
    final sorgu = _kutu.text.trim();
    if (sorgu.isEmpty) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _yukleniyor = true;
      _hata = null;
    });

    try {
      final sonuclar = await _servis.kitapAra(sorgu);
      if (!mounted) return;
      setState(() {
        _sonuclar = sonuclar;
        _arandi = true;
        _yukleniyor = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _hata = 'Arama yapılamadı. İnternet bağlantını kontrol et.';
        _yukleniyor = false;
      });
    }
  }
    Future<void> _barkodOku() async {
    final isbn = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const BarkodEkrani()),
    );
    if (isbn == null || !mounted) return;

    setState(() {
      _yukleniyor = true;
      _hata = null;
    });

    try {
      final kitap = await _servis.isbnIleBul(isbn);
      if (!mounted) return;
      setState(() => _yukleniyor = false);

      if (kitap == null) {
        _kutu.text = isbn;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bu ISBN ile kitap bulunamadı. Adıyla aramayı dene.'),
          ),
        );
        return;
      }

      final onay = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(kitap.ad),
          content: Text('${kitap.yazar}\nISBN: $isbn'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Kitaplığa ekle'),
            ),
          ],
        ),
      );
      if (onay == true) await _ekle(kitap);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _hata = 'Kitap getirilemedi. İnternet bağlantını kontrol et.';
        _yukleniyor = false;
      });
    }
  }
    Future<void> _detayAc(Kitap kitap) async {
    final ekle = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => AramaDetayEkrani(kitap: kitap)),
    );
    if (ekle != true || !mounted) return;
    await _ekle(kitap);
  }

  Future<void> _ekle(Kitap secilen) async {
    var sayfa = secilen.sayfaSayisi;

    if (sayfa < 1) {
      final girilen = await showDialog<int>(
        context: context,
        builder: (_) => const _SayfaSayisiDiyalogu(),
      );
      if (girilen == null) return;
      sayfa = girilen;
    }

    if (!mounted) return;

    final yeni = Kitap(
      ad: secilen.ad,
      yazar: secilen.yazar,
      sayfaSayisi: sayfa,
      isbn: secilen.isbn,
      kapakUrl: secilen.kapakUrl,
      eklenmeTarihi: secilen.eklenmeTarihi,
    );

    final mesaj = ScaffoldMessenger.of(context);
    try {
      await context.read<KitapProvider>().kitapEkle(yeni);
      mesaj.showSnackBar(
        SnackBar(content: Text('"${yeni.ad}" kitaplığa eklendi.')),
      );
    } catch (e) {
      mesaj.showSnackBar(
        const SnackBar(content: Text('Kitap eklenemedi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kitap Ara')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _kutu,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _ara(),
              decoration: InputDecoration(
                hintText: 'Kitap adı, yazar ya da ISBN',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _ara,
                ),
              ),
            ),
          ),
                    Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              child: ListTile(
                leading: const Icon(Icons.qr_code_scanner),
                title: const Text('Barkod okut'),
                subtitle: const Text('Kitabın barkodunu kameraya göster'),
                onTap: _barkodOku,
              ),
            ),
          ),
          Expanded(child: _icerik()),
        ],
      ),
    );
  }

  Widget _icerik() {
    if (_yukleniyor) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_hata != null) {
      return Center(child: Text(_hata!));
    }
    if (!_arandi) {
      return const Center(child: Text('Aramak için bir şeyler yaz.'));
    }
    if (_sonuclar.isEmpty) {
      return const Center(child: Text('Sonuç bulunamadı.'));
    }
    return ListView.builder(
      itemCount: _sonuclar.length,
      itemBuilder: (context, index) {
        final kitap = _sonuclar[index];
        return ListTile(
                    onTap: () => _detayAc(kitap),
          leading: _kapak(kitap.kapakUrl),
          title: Text(kitap.ad, maxLines: 2, overflow: TextOverflow.ellipsis),
          subtitle: Text(
            kitap.sayfaSayisi > 0
                ? '${kitap.yazar} · ${kitap.sayfaSayisi} sayfa'
                : kitap.yazar,
          ),
          trailing: IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Kitaplığa ekle',
            onPressed: () => _ekle(kitap),
          ),
        );
      },
    );
  }

  Widget _kapak(String? url) {
    const yerTutucu = SizedBox(
      width: 40,
      height: 56,
      child: Icon(Icons.menu_book),
    );
    if (url == null) return yerTutucu;
    return Image.network(
      url,
      width: 40,
      height: 56,
      fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => yerTutucu,
    );
  }
}

class _SayfaSayisiDiyalogu extends StatefulWidget {
  const _SayfaSayisiDiyalogu();

  @override
  State<_SayfaSayisiDiyalogu> createState() => _SayfaSayisiDiyologuState();
}

class _SayfaSayisiDiyologuState extends State<_SayfaSayisiDiyalogu> {
  final _formAnahtari = GlobalKey<FormState>();
  final _kutu = TextEditingController();

  @override
  void dispose() {
    _kutu.dispose();
    super.dispose();
  }

  void _onayla() {
    if (_formAnahtari.currentState!.validate()) {
      Navigator.of(context).pop(int.parse(_kutu.text.trim()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Sayfa sayısı'),
      content: Form(
        key: _formAnahtari,
        child: TextFormField(
          controller: _kutu,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Bu kitabın sayfa sayısı',
          ),
          validator: KitapDogrulama.sayfaSayisi,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Vazgeç'),
        ),
        FilledButton(onPressed: _onayla, child: const Text('Ekle')),
      ],
    );
  }
}

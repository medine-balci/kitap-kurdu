import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/ilerleme.dart';
import '../models/ilerleme_dogrulama.dart';
import '../models/kitap.dart';
import '../providers/kitap_provider.dart';
import '../services/foto_servisi.dart';
import '../widgets/kapak_resmi.dart';

/// 5) Okuma İlerlemesi: kitap seç, kaldığın sayfayı kaydet, istersen alıntı ekle.
class IlerlemeEkrani extends StatefulWidget {
  const IlerlemeEkrani({super.key});

  @override
  State<IlerlemeEkrani> createState() => _IlerlemeEkraniState();
}

class _IlerlemeEkraniState extends State<IlerlemeEkrani> {
  final _formAnahtari = GlobalKey<FormState>();
  final _sayfaKutusu = TextEditingController();
  final _alintiKutusu = TextEditingController();
  int? _seciliKitapId;
  final _fotoServisi = FotoServisi();
  String? _fotoYolu;

  @override
  void dispose() {
    _sayfaKutusu.dispose();
    _alintiKutusu.dispose();
    super.dispose();
  }

  /// Alıntıya sayfa fotoğrafı ekler: önce kamera mı galeri mi diye sorar.
  Future<void> _fotoEkle() async {
    final kaynak = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Fotoğraf çek'),
              onTap: () => Navigator.of(context).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galeriden seç'),
              onTap: () => Navigator.of(context).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (kaynak == null) return;

    try {
      final yol = await _fotoServisi.fotoAl(kaynak);
      if (yol == null || !mounted) return;
      setState(() => _fotoYolu = yol);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fotoğraf alınamadı.')),
      );
    }
  }

  Future<void> _kaydet(Kitap kitap) async {
    final id = kitap.id;
    if (id == null) return;
    if (!_formAnahtari.currentState!.validate()) return;

    final provider = context.read<KitapProvider>();
    final mesaj = ScaffoldMessenger.of(context);
    final sayfa = int.parse(_sayfaKutusu.text.trim());
    final alinti = _alintiKutusu.text.trim();
    final foto = _fotoYolu;

    try {
      await provider.okumaKaydiEkle(kitap, sayfa);
      // Metin ya da fotoğraf varsa alıntı kaydedilir.
      if (alinti.isNotEmpty || foto != null) {
        await provider.alintiEkle(id, alinti, sayfa, fotoYolu: foto);
      }
      if (!mounted) return;
      _formAnahtari.currentState?.reset();
      setState(() => _fotoYolu = null);
      mesaj.showSnackBar(
        const SnackBar(content: Text('İlerleme kaydedildi.')),
      );
    } catch (e) {
      mesaj.showSnackBar(
        const SnackBar(content: Text('Kaydedilemedi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KitapProvider>();
    final kitaplar = provider.tumKitaplar.where((k) => k.id != null).toList();

    if (kitaplar.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Okuma İlerlemesi')),
        body: const Center(child: Text('Önce kitaplığına bir kitap ekle.')),
      );
    }

    final kitap = provider.kitapBul(_seciliKitapId ?? -1) ?? kitaplar.first;
    final id = kitap.id!;
    final sonSayfa = provider.sonSayfa(id);
    final yuzde = ilerlemeYuzdesi(sonSayfa, kitap.sayfaSayisi);
    final stil = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Okuma İlerlemesi')),
      body: Form(
        key: _formAnahtari,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Kitap seç', style: stil.titleMedium),
            DropdownButton<int>(
              isExpanded: true,
              value: id,
              items: [
                for (final k in kitaplar)
                  DropdownMenuItem<int>(
                    value: k.id,
                    child: Text(k.ad, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (yeni) {
                if (yeni == null) return;
                setState(() {
                  _seciliKitapId = yeni;
                  _fotoYolu = null;
                });
                _formAnahtari.currentState?.reset();
              },
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    KapakResmi(
                      url: kitap.kapakUrl,
                      genislik: 60,
                      yukseklik: 84,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(kitap.ad, style: stil.titleMedium),
                          const SizedBox(height: 4),
                          Text(kitap.yazar),
                          const SizedBox(height: 4),
                          Text('Toplam ${kitap.sayfaSayisi} sayfa'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Şu an kaçıncı sayfadasın?', style: stil.titleMedium),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _sayfaKutusu,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        suffixText: '/ ${kitap.sayfaSayisi}',
                      ),
                      validator: (deger) =>
                          IlerlemeDogrulama.sayfa(deger, kitap.sayfaSayisi),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      sonSayfa > 0
                          ? 'Son kaydedilen: $sonSayfa. sayfa'
                          : 'Henüz kayıt yok.',
                    ),
                    const SizedBox(height: 8),
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: provider.ilerleme(kitap)),
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeOut,
                      builder: (context, deger, _) =>
                          LinearProgressIndicator(value: deger),
                    ),
                    const SizedBox(height: 4),
                    Text('%$yuzde tamamlandı'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kitaptan beğendiğin bir sözü yaz',
                      style: stil.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _alintiKutusu,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'İsteğe bağlı',
                      ),
                      validator: IlerlemeDogrulama.alinti,
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _fotoEkle,
                      icon: const Icon(Icons.add_a_photo),
                      label: Text(
                        _fotoYolu == null
                            ? 'Sayfa fotoğrafı ekle'
                            : 'Fotoğrafı değiştir',
                      ),
                    ),
                    if (_fotoYolu != null) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(_fotoYolu!),
                          width: double.infinity,
                          height: 140,
                          fit: BoxFit.cover,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => setState(() => _fotoYolu = null),
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Fotoğrafı kaldır'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => _kaydet(kitap),
              child: const Text('Kaydet'),
            ),
          ],
        ),
      ),
    );
  }
}
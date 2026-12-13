import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kitap.dart';
import '../models/kitap_dogrulama.dart';
import '../models/raflar.dart';
import '../providers/kitap_provider.dart';

/// Kitap ekleme formu. [duzenlenecek] verilirse aynı form
/// o kitabı düzenlemek için açılır.
class KitapFormuEkrani extends StatefulWidget {
  const KitapFormuEkrani({super.key, this.duzenlenecek});

  final Kitap? duzenlenecek;

  @override
  State<KitapFormuEkrani> createState() => _KitapFormuEkraniState();
}

class _KitapFormuEkraniState extends State<KitapFormuEkrani> {
  final _formAnahtari = GlobalKey<FormState>();
  final _adDenetleyici = TextEditingController();
  final _yazarDenetleyici = TextEditingController();
  final _sayfaDenetleyici = TextEditingController();
  final _isbnDenetleyici = TextEditingController();

  String _raf = Raflar.okunacak;
  bool _kaydediliyor = false;

  bool get _duzenleme => widget.duzenlenecek != null;

  @override
  void initState() {
    super.initState();
    final kitap = widget.duzenlenecek;
    if (kitap != null) {
      _adDenetleyici.text = kitap.ad;
      _yazarDenetleyici.text = kitap.yazar;
      _sayfaDenetleyici.text = kitap.sayfaSayisi.toString();
      _isbnDenetleyici.text = kitap.isbn ?? '';
      _raf = kitap.raf;
    }
  }

  @override
  void dispose() {
    _adDenetleyici.dispose();
    _yazarDenetleyici.dispose();
    _sayfaDenetleyici.dispose();
    _isbnDenetleyici.dispose();
    super.dispose();
  }

  Future<void> _kaydet() async {
    if (!_formAnahtari.currentState!.validate()) return;

    final provider = context.read<KitapProvider>();
    final mesajci = ScaffoldMessenger.of(context);
    final gezgin = Navigator.of(context);
    final eski = widget.duzenlenecek;

    setState(() => _kaydediliyor = true);
    try {
      final isbn = _isbnDenetleyici.text.trim();
      final kitap = Kitap(
        id: eski?.id,
        ad: _adDenetleyici.text.trim(),
        yazar: _yazarDenetleyici.text.trim(),
        sayfaSayisi: int.parse(_sayfaDenetleyici.text.trim()),
        isbn: isbn.isEmpty ? null : isbn,
        kapakUrl: eski?.kapakUrl,
        raf: _raf,
        eklenmeTarihi:
            eski?.eklenmeTarihi ?? DateTime.now().toIso8601String(),
      );

      if (eski == null) {
        await provider.kitapEkle(kitap);
      } else {
        await provider.kitapGuncelle(kitap);
      }

      gezgin.pop();
      mesajci.showSnackBar(
        SnackBar(
          content: Text(
            eski == null ? 'Kitap kitaplığa eklendi.' : 'Kitap güncellendi.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _kaydediliyor = false);
      mesajci.showSnackBar(
        SnackBar(content: Text('Kitap kaydedilemedi: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_duzenleme ? 'Kitabı Düzenle' : 'Kitap Ekle'),
      ),
      body: Form(
        key: _formAnahtari,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _adDenetleyici,
              decoration: const InputDecoration(
                labelText: 'Kitap adı *',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
              validator: KitapDogrulama.ad,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _yazarDenetleyici,
              decoration: const InputDecoration(
                labelText: 'Yazar *',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
              validator: KitapDogrulama.yazar,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _sayfaDenetleyici,
              decoration: const InputDecoration(
                labelText: 'Toplam sayfa sayısı *',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              validator: KitapDogrulama.sayfaSayisi,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _isbnDenetleyici,
              decoration: const InputDecoration(
                labelText: 'ISBN (isteğe bağlı)',
                border: OutlineInputBorder(),
              ),
              validator: KitapDogrulama.isbn,
            ),
            const SizedBox(height: 24),
            Text(
              'Okuma durumu',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final raf in Raflar.tumu)
                  ChoiceChip(
                    label: Text(Raflar.etiket(raf)),
                    selected: _raf == raf,
                    onSelected: (_) => setState(() => _raf = raf),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _kaydediliyor ? null : _kaydet,
              child: _kaydediliyor
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_duzenleme ? 'Değişiklikleri kaydet' : 'Kitabı kaydet'),
            ),
          ],
        ),
      ),
    );
  }
}
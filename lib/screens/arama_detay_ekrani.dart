import 'package:flutter/material.dart';

import '../models/kitap.dart';
import '../widgets/kapak_resmi.dart';

/// Arama sonucundaki bir kitabın bilgilerini gösterir.
/// "Kitaplığa ekle"ye basılırsa true döndürerek kapanır.
class AramaDetayEkrani extends StatelessWidget {
  const AramaDetayEkrani({super.key, required this.kitap});

  final Kitap kitap;

  @override
  Widget build(BuildContext context) {
    final isbn = kitap.isbn;
    return Scaffold(
      appBar: AppBar(title: const Text('Kitap Bilgisi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: KapakResmi(
              url: kitap.kapakUrl,
              genislik: 140,
              yukseklik: 200,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            kitap.ad,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Yazar'),
            subtitle: Text(kitap.yazar),
          ),
          ListTile(
            leading: const Icon(Icons.menu_book_outlined),
            title: const Text('Sayfa sayısı'),
            subtitle: Text(
              kitap.sayfaSayisi > 0
                  ? '${kitap.sayfaSayisi}'
                  : 'Bilinmiyor (eklerken sorulur)',
            ),
          ),
          if (isbn != null && isbn.isNotEmpty)
            ListTile(
              leading: const Icon(Icons.qr_code_2),
              title: const Text('ISBN'),
              subtitle: Text(isbn),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).pop(true),
            icon: const Icon(Icons.add),
            label: const Text('Kitaplığa ekle'),
          ),
        ],
      ),
    );
  }
}
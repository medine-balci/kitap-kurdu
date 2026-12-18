import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/raflar.dart';
import '../providers/kitap_provider.dart';
import '../widgets/alinti_foto.dart';
import '../widgets/kitap_karti.dart';
import 'kitap_detay_ekrani.dart';

/// 06 Alıntılarım ve Raflar: iki bölüm, üstteki düğmeyle değişir.
class AlintilarEkrani extends StatefulWidget {
  const AlintilarEkrani({super.key});

  @override
  State<AlintilarEkrani> createState() => _AlintilarEkraniState();
}

class _AlintilarEkraniState extends State<AlintilarEkrani> {
  int _sekme = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Alıntılar ve Raflar')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment<int>(value: 0, label: Text('Alıntılarım')),
                ButtonSegment<int>(value: 1, label: Text('Raflar')),
              ],
              selected: {_sekme},
              onSelectionChanged: (secim) {
                setState(() => _sekme = secim.first);
              },
            ),
          ),
          Expanded(
            child: _sekme == 0 ? const _AlintiListesi() : const _RafListesi(),
          ),
        ],
      ),
    );
  }
}

class _AlintiListesi extends StatelessWidget {
  const _AlintiListesi();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KitapProvider>();
    final alintilar = provider.tumAlintilar;
    final tema = Theme.of(context);

    if (alintilar.isEmpty) {
      return const Center(child: Text('Henüz alıntı yok.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: alintilar.length,
      itemBuilder: (context, index) {
        final alinti = alintilar[index];
        final kitap = provider.kitapBul(alinti.kitapId);
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kitap?.ad ?? 'Bilinmeyen kitap',
                  style: tema.textTheme.titleSmall?.copyWith(
                    color: tema.colorScheme.primary,
                  ),
                ),
                // Alıntı yalnızca fotoğraftan oluşuyorsa metin boş olabilir.
                if (alinti.metin.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text('“${alinti.metin}”', style: tema.textTheme.titleMedium),
                ],
                if (alinti.fotoYolu != null) ...[
                  const SizedBox(height: 8),
                  AlintiFoto(yol: alinti.fotoYolu!, boyut: 120),
                ],
                const SizedBox(height: 4),
                Text(
                  kitap == null
                      ? 'Sayfa ${alinti.sayfa}'
                      : '${kitap.yazar} • Sayfa ${alinti.sayfa}',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RafListesi extends StatelessWidget {
  const _RafListesi();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KitapProvider>();
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        for (final raf in Raflar.tumu)
          Card(
            child: ListTile(
              title: Text(Raflar.etiket(raf)),
              subtitle: Text(
                '${provider.tumKitaplar.where((k) => k.raf == raf).length} kitap',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => _RafKitaplariEkrani(raf: raf),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _RafKitaplariEkrani extends StatelessWidget {
  const _RafKitaplariEkrani({required this.raf});
  final String raf;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KitapProvider>();
    final kitaplar = provider.tumKitaplar.where((k) => k.raf == raf).toList();
    return Scaffold(
      appBar: AppBar(title: Text(Raflar.etiket(raf))),
      body: kitaplar.isEmpty
          ? const Center(child: Text('Bu rafta kitap yok.'))
          : ListView.builder(
              itemCount: kitaplar.length,
              itemBuilder: (context, index) {
                final kitap = kitaplar[index];
                return KitapKarti(
                  kitap: kitap,
                  ilerleme: provider.ilerleme(kitap),
                  onTap: () {
                    final id = kitap.id;
                    if (id == null) return;
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => KitapDetayEkrani(kitapId: id),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
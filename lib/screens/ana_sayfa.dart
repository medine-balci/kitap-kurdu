import 'package:flutter/material.dart';
import 'alintilar_ekrani.dart';
import 'arama_ekrani.dart';
import 'ilerleme_ekrani.dart';
import 'kitaplik_ekrani.dart';

class AnaSayfa extends StatefulWidget {
  const AnaSayfa({super.key});

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> {
  int _seciliSekme = 0;

  final List<Widget> _sayfalar = const [
    KitaplikEkrani(),
    AramaEkrani(),
    IlerlemeEkrani(),
    AlintilarEkrani(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _seciliSekme, children: _sayfalar),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _seciliSekme,
        onDestinationSelected: (index) {
          setState(() => _seciliSekme = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view),
            label: 'Kitaplığım',
          ),
          NavigationDestination(icon: Icon(Icons.search), label: 'Ara'),
          NavigationDestination(
            icon: Icon(Icons.schedule),
            label: 'İlerleme',
          ),
          NavigationDestination(
            icon: Icon(Icons.format_quote),
            label: 'Alıntılar',
          ),
        ],
      ),
    );
  }
}
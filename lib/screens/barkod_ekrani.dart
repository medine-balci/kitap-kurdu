import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../models/isbn_ayiklayici.dart';

/// Kamerayla kitap barkodu okur. Geçerli bir ISBN bulunca
/// ekranı kapatır ve ISBN'i geri döndürür.
class BarkodEkrani extends StatefulWidget {
  const BarkodEkrani({super.key});

  @override
  State<BarkodEkrani> createState() => _BarkodEkraniState();
}

class _BarkodEkraniState extends State<BarkodEkrani> {
  final MobileScannerController _kontrol = MobileScannerController(
    formats: const [BarcodeFormat.ean13],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _bulundu = false;
  String? _uyari;

  @override
  void dispose() {
    _kontrol.dispose();
    super.dispose();
  }

  void _okundu(BarcodeCapture yakalama) {
    if (_bulundu) return;
    for (final barkod in yakalama.barcodes) {
      final isbn = isbnAyikla(barkod.rawValue);
      if (isbn != null) {
        _bulundu = true;
        Navigator.of(context).pop(isbn);
        return;
      }
    }
    setState(() => _uyari = 'Bu bir kitap barkodu değil, tekrar dene.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Barkod Okut')),
      body: Stack(
        children: [
          MobileScanner(
            controller: _kontrol,
            onDetect: _okundu,
            errorBuilder: (context, hata) {
              final izinYok =
                  hata.errorCode == MobileScannerErrorCode.permissionDenied;
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    izinYok
                        ? 'Kamera izni verilmedi. Telefon ayarlarından izin ver ya da ISBN\'yi elle yaz.'
                        : 'Kamera açılamadı. ISBN\'yi elle yazabilirsin.',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            },
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              color: Colors.black54,
              padding: const EdgeInsets.all(16),
              child: Text(
                _uyari ?? 'Kitabın arkasındaki barkodu kameraya göster.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
import 'dart:io';

import 'package:flutter/material.dart';

/// Alıntının sayfa fotoğrafını küçük resim olarak gösterir.
/// Dokununca pencerede büyür, iki parmakla yakınlaştırılabilir.
class AlintiFoto extends StatelessWidget {
  const AlintiFoto({super.key, required this.yol, this.boyut = 56});

  /// Fotoğrafın telefondaki dosya yolu (Alinti.fotoYolu).
  final String yol;
  final double boyut;

  void _buyut(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        child: InteractiveViewer(
          child: Image.file(
            File(yol),
            errorBuilder: (context, error, stackTrace) => const Padding(
              padding: EdgeInsets.all(24),
              child: Text('Fotoğraf açılamadı.'),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _buyut(context),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          File(yol),
          width: boyut,
          height: boyut,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => SizedBox(
            width: boyut,
            height: boyut,
            child: const Icon(Icons.broken_image),
          ),
        ),
      ),
    );
  }
}
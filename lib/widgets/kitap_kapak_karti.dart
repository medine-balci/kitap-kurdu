import 'package:flutter/material.dart';

import '../models/kitap.dart';
import 'kapak_resmi.dart';

/// Tablet (geniş ekran) ızgarası için dikey kitap kartı:
/// üstte büyük kapak, altta ad, yazar ve ilerleme çubuğu.
class KitapKapakKarti extends StatelessWidget {
  const KitapKapakKarti({
    super.key,
    required this.kitap,
    required this.ilerleme,
    required this.onTap,
  });

  final Kitap kitap;
  final double ilerleme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final yuzde = (ilerleme * 100).round();
    final tema = Theme.of(context).textTheme;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                // Kapak, kartta kalan boşluğun tamamını kaplar.
                child: LayoutBuilder(
                  builder: (context, kisit) => KapakResmi(
                    url: kitap.kapakUrl,
                    genislik: kisit.maxWidth,
                    yukseklik: kisit.maxHeight,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                kitap.ad,
                style: tema.titleSmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                kitap.yazar,
                style: tema.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: ilerleme),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOut,
                builder: (context, deger, _) =>
                    LinearProgressIndicator(value: deger),
              ),
              const SizedBox(height: 4),
              Text('%$yuzde', style: tema.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
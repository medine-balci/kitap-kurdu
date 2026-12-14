import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Alıntı için fotoğraf seçer ya da çeker, uygulamanın kendi
/// klasörüne kopyalar ve dosya yolunu döndürür. İptal edilirse null.
class FotoServisi {
  final ImagePicker _secici = ImagePicker();

  Future<String?> fotoAl(ImageSource kaynak) async {
    final secilen = await _secici.pickImage(
      source: kaynak,
      maxWidth: 1600,
      imageQuality: 80,
    );
    if (secilen == null) return null;

    // Seçilen dosya geçici klasörde durur, silinebilir. Kalıcı klasöre kopyalıyoruz.
    final klasor = await getApplicationDocumentsDirectory();
    final ad = 'alinti_${DateTime.now().millisecondsSinceEpoch}'
        '${p.extension(secilen.path)}';
    final hedef = p.join(klasor.path, ad);
    await File(secilen.path).copy(hedef);
    return hedef;
  }
}
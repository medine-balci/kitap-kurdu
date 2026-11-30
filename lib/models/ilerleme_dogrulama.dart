class IlerlemeDogrulama {
   static String? sayfa(String? deger, int toplamSayfa) {
     final metin = deger?.trim() ?? '';
      if (metin.isEmpty) return 'Sayfa numarası boş olamaz.';
       final sayi = int.tryParse(metin);
         if (sayi == null) return 'Sayfa numarası bir sayı olmalı.';
          if (sayi < 1) return 'Sayfa numarası en az 1 olmalı.';
           if (sayi > toplamSayfa) {
             return 'Kitap $toplamSayfa sayfa, daha büyük bir sayı giremezsin.';
           }
             return null;
   }
    static String? alinti(String? deger) {  
        final metin = deger?.trim() ?? '';    
        if (metin.length > 500) return 'Alıntı en fazla 500 karakter olabilir.';   
         return null;  
    }
}
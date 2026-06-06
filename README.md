# 📱 como - Notch Lottie Animator

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-%230175C2.svg?style=for-the-badge&logo=Dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android" />
  <img src="https://img.shields.io/badge/License-MIT-green.svg?style=for-the-badge" alt="License" />
</p>

como, Android cihazlardaki ekran çentiğinin (notch) etrafına dinamik Lottie animasyonları yerleştiren modern bir Flutter uygulamasıdır. Arka planda çalışan sistem servisi ve üstte gösterim (overlay) izni kullanarak, cihaz çentiğini özelleştirilebilir animasyonlarla canlandırır. Lottie entegrasyonuyla şık ve interaktif bir arayüz sunar.

---

## ✨ Özellikler

- **Çentik Üstü Overlay Servisi:** Uygulamadan çıksanız bile ekran çentiğinizin etrafında sürekli veya tetiklenen animasyonlar gösterilir.
- **Karakter Galerisi:** Cihazınızda ön tanımlı olarak gelen 18+ farklı Lottie animasyonu arasından dilediğinizi seçin.
- **Dinamik Önizleme:** Animasyonları seçmeden önce galeri arayüzünde canlı olarak izleyin.
- **Modern Arayüz Tasarımı:** Koyu tema (Dark Mode) desteği, neon renk geçişleri, cam efekti (glassmorphism) ve pürüzsüz geçişlerle donatılmış premium kontrol paneli.
- **Gelişmiş Servis Kontrolü:** Tek dokunuşla arka plan servisini başlatıp durdurabilme.
- **Güvenli İzin Yönetimi:** Sistem ayarlarıyla entegre "Diğer uygulamaların üzerinde göster" (System Alert Window) izin kontrolü.

---

## 🛠️ Kullanılan Teknolojiler

- **Core:** Flutter (Dart) & Native Android Kotlin
- **Animasyon Kütüphanesi:** [Lottie Flutter](https://pub.dev/packages/lottie) (`^3.3.3`)
- **İletişim:** MethodChannel (Flutter <=> Native Android entegrasyonu)
- **Tasarım:** Material 3, Özel Degrade ve Kart Tasarımları

---

## 🚀 Başlangıç & Kurulum

Bu projeyi yerel bilgisayarınızda çalıştırmak veya geliştirmek için aşağıdaki adımları izleyebilirsiniz.

### Gereksinimler
- Flutter SDK (v3.9.2 veya üzeri)
- Android SDK & Android Cihaz (Overlay özelliği için fiziksel bir Android cihaz önerilir)

### Kurulum Adımları

1. Projeyi bilgisayarınıza klonlayın:
   ```bash
   git clone https://github.com/mhmtalismnci/Como.git
   cd Como
   ```

2. Gerekli paketleri indirin:
   ```bash
   flutter pub get
   ```

3. Uygulamayı çalıştırın:
   ```bash
   flutter run
   ```

---

## 📸 Ekran Görüntüleri

| Arayüz Kontrol Paneli | Karakter Galerisi |
| --- | --- |
| *Modern degrade arka planı, aktif/pasif servis göstergesi ve kolay başlatma/durdurma butonları.* | *Çentiğiniz için özenle seçilmiş birbirinden eğlenceli Lottie animasyon kartları.* |

---

## 📝 Lisans

Bu proje **MIT** lisansı ile lisanslanmıştır.

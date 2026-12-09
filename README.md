# Ritim 🔥

**Flutter & Bloc ile yazılmış, animasyon odaklı bir alışkanlık takip uygulaması.**
Android, iOS ve web'de tek kod tabanıyla çalışır.

[![CI](https://github.com/MehmetKucukOfficial/ritim/actions/workflows/ci.yml/badge.svg)](https://github.com/MehmetKucukOfficial/ritim/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.27%2B-02569B?logo=flutter)
![State](https://img.shields.io/badge/state-Bloc-8A2BE2)
![License](https://img.shields.io/badge/license-MIT-green)

> 🌐 **Canlı demo:** https://mehmetkucukofficial.github.io/ritim/
>
> <!-- Ekran görüntülerini / GIF'i docs/ klasörüne koyup buraya ekle -->

---

## Özellikler

- **Günlük takip:** Tek dokunuşla bugünü tamamla; düğme renkle dolar, onay işareti yaylanarak belirir.
- **Günün özeti:** Animasyonla dolan ilerleme halkası ve duruma göre değişen başlık.
- **Seriler:** Güncel ve en uzun seri hesabı. Bugün henüz işaretlenmediyse seri bozulmuş sayılmaz.
- **Isı haritası:** Son 16 haftayı GitHub katkı grafiği tarzında gösterir; geçmiş günler dokunarak düzeltilebilir.
- **Detay sayfası:** Hero geçişi, sıfırdan sayan istatistik kartları, son 30 günlük başarı oranı.
- **Ekle / düzenle / sil:** Canlı önizlemeli form, emoji ve renk seçimi, silme onayı.
- **Kalıcılık:** Veriler cihazda `shared_preferences` ile JSON olarak saklanır.
- **Erişilebilirlik ve tema:** Ekran okuyucu etiketleri, açık/koyu tema, Türkçe yerelleştirme.

## Mimari

```
lib/
├── core/        # tema, tarih yardımcıları
├── domain/      # Habit modeli + HabitStats (saf, test edilebilir iş mantığı)
├── data/        # HabitRepository arayüzü + SharedPreferences uygulaması
├── bloc/        # HabitsBloc, sealed event'ler, state
└── ui/          # home · editor · detail · ortak widget'lar
```

```
UI ──event──▶ HabitsBloc ──▶ HabitRepository ──▶ SharedPreferences
 ▲                │
 └────state───────┘
```

Öne çıkan kararlar:

- **Tek kuyruk, sıralı işleme:** Tüm olaylar `sealed class HabitsEvent` altında toplanır ve
  `bloc_concurrency`'nin `sequential()` dönüştürücüsüyle sırayla işlenir. Böylece "yükle" bitmeden gelen
  bir "ekle" olayı, yüklenen listeyle yarışıp kaybolmaz. Dart 3 `switch` ifadesi olayların hepsinin
  ele alındığını derleme zamanında garanti eder.
- **İyimser güncelleme:** Arayüz anında güncellenir, ardından diske yazılır; yazma hatası `addError` ile raporlanır.
- **Enjekte edilen saat:** `HabitsBloc`'a `clock` verilebilir; testlerde "bugün" sabitlenir.
- **Takvim günü anahtarları:** Günler `yyyy-MM-dd` olarak saklanır ve `DateTime(y, m, d + n)` ile ilerletilir.
  Böylece saat dilimi ve yaz saati geçişleri seri hesabını bozmaz.
- **Bağımlılığın tersine çevrilmesi:** Bloc somut depolamayı değil `HabitRepository` arayüzünü bilir.

## Testler

| Katman  | Dosya                           | Kapsam                                                |
|---------|---------------------------------|-------------------------------------------------------|
| Domain  | `test/habit_stats_test.dart`    | seri, ay sınırı, yaz saati, 30 günlük oran            |
| Model   | `test/habit_test.dart`          | JSON gidiş-dönüş, değiştirilemezlik                   |
| Bloc    | `test/habits_bloc_test.dart`    | yükleme, hata, ekleme, düzenleme, silme, gelecek gün  |
| Widget  | `test/widget_test.dart`         | uçtan uca ekleme → tamamlama, detay → silme akışı     |

```bash
flutter test
```

## Çalıştırma

Depo yalnızca Dart kaynak kodunu içerir. Platform klasörlerini bir kez oluşturman yeterli:

```bash
git clone https://github.com/MehmetKucukOfficial/ritim.git
cd ritim
flutter create . --org com.mehmetkucuk --project-name ritim --platforms=android,ios,web
flutter pub get
flutter run
```

> `flutter create .` mevcut `lib/`, `test/`, `pubspec.yaml` ve README dosyalarına dokunmaz; yalnızca eksik
> platform klasörlerini ekler. Oluşan `android/`, `ios/`, `web/` klasörlerini commit'leyebilirsin.

## Yol haritası

- [ ] Haftanın belirli günlerinde yapılan alışkanlıklar (ör. Pzt-Çar-Cum)
- [ ] Yerel bildirimle hatırlatıcı
- [ ] Ana ekran widget'ı
- [ ] Bulut yedekleme

## Lisans

[MIT](LICENSE) © 2026 Mehmet Küçük

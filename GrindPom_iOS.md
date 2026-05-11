# 🔥 GrindPom — iOS Flutter Rehberi

> Flutter ile yapılmış, iOS 14+ destekli gamified pomodoro uygulaması.  
> Zen Modu • App Kilitleme • XP Sistemi • 30 Karakter • 5 Mini Oyun

---

## 📁 Proje Yapısı

```
grindpom_ios/
├── ios/
│   ├── Runner/
│   │   ├── Info.plist
│   │   └── AppDelegate.swift          ← Flutter standard, değiştirilmez
│   └── Podfile
├── lib/
│   ├── main.dart
│   ├── models/
│   │   ├── character.dart
│   │   └── game_state.dart
│   ├── screens/
│   │   ├── splash_screen.dart         ← Logo animasyonu (resme göre)
│   │   ├── gender_screen.dart         ← Cinsiyet seçimi
│   │   ├── home_screen.dart           ← Ana pomodoro ekranı
│   │   ├── zen_screen.dart            ← Zen modu (tam ekran kilit)
│   │   ├── characters_screen.dart     ← 30 karakter galerisi
│   │   └── games/
│   │       ├── games_menu.dart        ← Oyun seçim ekranı
│   │       ├── word_match_game.dart   ← Kelime eşleştirme
│   │       ├── memory_game.dart       ← Hafıza kartları
│   │       ├── math_blitz_game.dart   ← Hızlı matematik
│   │       ├── bubble_pop_game.dart   ← Balon patlatma
│   │       └── word_chain_game.dart   ← Kelime zinciri
│   ├── services/
│   │   ├── xp_service.dart
│   │   ├── storage_service.dart       ← Tüm veri localStorage (UserDefaults)
│   │   ├── notification_service.dart  ← Sadece pomodoro bildirimleri
│   │   └── focus_service.dart         ← iOS Focus Mode yönetimi
│   └── widgets/
│       ├── timer_ring.dart
│       ├── xp_bar.dart
│       └── game_timer_bar.dart
└── pubspec.yaml
```

---

## 📦 pubspec.yaml

```yaml
name: grindpom
description: GrindPom - Gamified Pomodoro for iOS
version: 1.0.0+1

environment:
  sdk: ">=3.0.0 <4.0.0"
  flutter: ">=3.16.0"

dependencies:
  flutter:
    sdk: flutter

  # Storage — sadece UserDefaults (localStorage), veritabanı yok
  shared_preferences: ^2.2.2

  # Bildirimler
  flutter_local_notifications: ^17.0.0

  # UI & Animasyon
  google_fonts: ^6.1.0
  flutter_animate: ^4.5.0
  lottie: ^3.1.0
  percent_indicator: ^4.2.3

  # Ses
  audioplayers: ^6.0.0

  # Ekran uyanık tut (Zen modu için)
  wakelock_plus: ^1.2.1

  # iOS Focus / Bildirim izinleri
  permission_handler: ^11.3.0

flutter:
  uses-material-design: true
  assets:
    - assets/sounds/
    - assets/animations/
    - assets/images/
    - assets/characters/male/
    - assets/characters/female/
  fonts:
    - family: BebasNeue
      fonts:
        - asset: assets/fonts/BebasNeue-Regular.ttf
```

---

## ⚙️ iOS Yapılandırması

### ios/Podfile

```ruby
platform :ios, '14.0'    # ← Minimum iOS 14

# CocoaPods ayarları
ENV['COCOAPODS_DISABLE_STATS'] = 'true'

project 'Runner', {
  'Debug'   => :debug,
  'Profile' => :release,
  'Release' => :release,
}

def flutter_root
  generated_xcode_build_settings_path = File.expand_path(
    File.join('..', 'Flutter', 'Generated.xcconfig'), __FILE__)
  unless File.exist?(generated_xcode_build_settings_path)
    raise "#{generated_xcode_build_settings_path} must exist."
  end
  File.foreach(generated_xcode_build_settings_path) do |line|
    matches = line.match(/FLUTTER_ROOT\=(.*)/)
    return matches[1].strip if matches
  end
  raise "FLUTTER_ROOT not found"
end

require File.expand_path(
  File.join('packages', 'flutter_tools', 'bin', 'podhelper'),
  flutter_root)

flutter_ios_podfile_setup

target 'Runner' do
  use_frameworks!
  use_modular_headers!
  flutter_install_all_ios_pods File.dirname(File.realpath(__FILE__))
end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '14.0'
    end
  end
end
```

---

### ios/Runner/Info.plist — Gerekli İzinler

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>

  <!-- Bildirim izni (sadece pomodoro bildirimleri) -->
  <key>NSUserNotificationUsageDescription</key>
  <string>Pomodoro bittiğinde seni bilgilendirmek için</string>

  <!-- Uygulama adı -->
  <key>CFBundleDisplayName</key>
  <string>GrindPom</string>

  <!-- Minimum iOS versiyonu -->
  <key>MinimumOSVersion</key>
  <string>14.0</string>

  <!-- Ekranın kilitlenmesini engelle (Zen modu) -->
  <key>UIRequiresFullScreen</key>
  <true/>

  <!-- Arka plan görevleri -->
  <key>UIBackgroundModes</key>
  <array>
    <string>audio</string>
    <string>fetch</string>
  </array>

  <!--
    iOS'ta Android gibi başka uygulamaları programatik olarak
    kilitleyemeyiz. Bunun yerine iOS Focus Mode API kullanıyoruz.
    Aşağıdaki entitlement Xcode'da ayarlanır (açıklama aşağıda).
  -->

</dict>
</plist>
```

---

## 🍎 iOS'ta Uygulama Kilitleme — Nasıl Çalışır?

> iOS, Android'deki gibi başka uygulamaları doğrudan engellemeye izin **vermez.**  
> Bunun yerine Apple'ın resmi **Focus Mode (Odak Modu) API**'sini kullanıyoruz.

### Yaklaşım: iOS Focus Mode Entegrasyonu

```
Kullanıcı "Kilitle" butonuna basar
        ↓
Uygulama iOS Kısayollar (Shortcuts) uygulamasına yönlendirir
        ↓
Önceden ayarlanmış "Ders Modu" Focus aktif olur
        ↓
Bu Focus; sadece Telefon ve Mesajlar'dan bildirim alır
        ↓
Diğer tüm uygulama bildirimleri engellenir
```

**Kullanıcının bir kerelik yapması gereken kurulum:**
1. iPhone Ayarlar → Odak → "Ders Modu" adında yeni odak oluştur
2. İzin verilen uygulamalar: **Yalnızca Telefon + Mesajlar**
3. GrindPom ile bağla (Kısayollar uygulaması üzerinden)

---

### focus_service.dart

```dart
// lib/services/focus_service.dart
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FocusService {
  static const _lockedKey = 'focus_locked';
  static const _penaltyKey = 'penalty';

  // iOS Shortcuts URL scheme ile Focus Mode aç
  Future<void> enableStudyFocus() async {
    const url = 'shortcuts://run-shortcut?name=DersModu';
    try {
      await SystemChannels.platform.invokeMethod(
        'SystemNavigator.routeInformationUpdated',
        {'location': url},
      );
    } catch (_) {}

    final p = await SharedPreferences.getInstance();
    await p.setBool(_lockedKey, true);
    await p.setBool(_penaltyKey, false);   // Kilitledi → ceza yok
  }

  // Focus Mode kapat
  Future<void> disableStudyFocus() async {
    const url = 'shortcuts://run-shortcut?name=DersModu-Kapat';
    try {
      await SystemChannels.platform.invokeMethod(
        'SystemNavigator.routeInformationUpdated',
        {'location': url},
      );
    } catch (_) {}

    final p = await SharedPreferences.getInstance();
    await p.setBool(_lockedKey, false);
    await p.setBool(_penaltyKey, true);    // Açtı → XP cezası
  }

  Future<bool> isLocked() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_lockedKey) ?? false;
  }

  Future<bool> hasPenalty() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_penaltyKey) ?? false;
  }
}
```

---

## 💾 Storage Service — Sadece UserDefaults (localStorage)

```dart
// lib/services/storage_service.dart
// Veritabanı yok — her şey shared_preferences (UserDefaults) içinde

import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class StorageService {
  static StorageService? _instance;
  static StorageService get i => _instance ??= StorageService._();
  StorageService._();

  late SharedPreferences _p;

  Future<void> init() async {
    _p = await SharedPreferences.getInstance();
  }

  // ── XP & Level ─────────────────────────────────────────────────
  int  get xp          => _p.getInt('xp') ?? 0;
  int  get pomodoros   => _p.getInt('pomodoros') ?? 0;
  bool get penalty     => _p.getBool('penalty') ?? false;
  bool get focusLocked => _p.getBool('focus_locked') ?? false;

  Future<void> setXP(int v)        => _p.setInt('xp', v);
  Future<void> setPomodoros(int v) => _p.setInt('pomodoros', v);
  Future<void> setPenalty(bool v)  => _p.setBool('penalty', v);

  // ── Cinsiyet ───────────────────────────────────────────────────
  String? get gender => _p.getString('gender');
  Future<void> setGender(String v) => _p.setString('gender', v);

  // ── Oyun Levelleri (her oyun için ayrı key) ────────────────────
  int getGameLevel(String gameId) => _p.getInt('game_level_$gameId') ?? 1;
  int getGameXP(String gameId)    => _p.getInt('game_xp_$gameId') ?? 0;

  Future<void> saveGameProgress(String gameId, int level, int xp) async {
    await _p.setInt('game_level_$gameId', level);
    await _p.setInt('game_xp_$gameId', xp);
  }

  // ── Oyun kilit durumu (sadece pomodoro sonrası açık) ───────────
  bool get gamesUnlocked => _p.getBool('games_unlocked') ?? false;
  Future<void> setGamesUnlocked(bool v) => _p.setBool('games_unlocked', v);

  // ── Açık karakterler (id listesi JSON) ────────────────────────
  List<int> get unlockedCharacters {
    final s = _p.getString('unlocked_chars') ?? '[1,16]';
    return List<int>.from(jsonDecode(s));
  }

  Future<void> unlockCharacter(int id) async {
    final list = unlockedCharacters;
    if (!list.contains(id)) {
      list.add(id);
      await _p.setString('unlocked_chars', jsonEncode(list));
    }
  }

  // ── Seçili karakter ───────────────────────────────────────────
  int get selectedCharId => _p.getInt('selected_char') ?? 1;
  Future<void> setSelectedChar(int id) => _p.setInt('selected_char', id);
}
```

---

## 🎬 Splash Ekranı — lib/screens/splash_screen.dart

```dart
// Verilen görsele göre: siyah zemin, ortada turuncu ışıklı kronometre
// logosu, altında GRINDPOM yazısı, en altta "Grind. Level Up. Repeat."

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'gender_screen.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashState();
}

class _SplashState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 2800));
    if (!mounted) return;
    final p = await SharedPreferences.getInstance();
    final gender = p.getString('gender');
    Navigator.pushReplacement(context, MaterialPageRoute(
      builder: (_) => gender == null
          ? const GenderScreen()
          : const HomeScreen(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [

          // Turuncu parlayan kronometre logosu
          Container(
            width: 110, height: 110,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFFF6B35),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF6B35).withOpacity(0.55),
                  blurRadius: 48, spreadRadius: 12),
              ],
            ),
            child: const Icon(Icons.timer_rounded,
              size: 58, color: Colors.white),
          )
          .animate()
          .scale(begin: const Offset(0.6, 0.6), duration: 700.ms,
                 curve: Curves.elasticOut)
          .fadeIn(duration: 500.ms),

          const SizedBox(height: 32),

          // GRINDPOM
          Text('GRINDPOM',
            style: GoogleFonts.bebasNeue(
              fontSize: 52,
              color: Colors.white,
              letterSpacing: 8,
            ),
          )
          .animate(delay: 400.ms)
          .fadeIn(duration: 600.ms)
          .slideY(begin: 0.3, end: 0),

          const SizedBox(height: 10),

          // Slogan
          Text('Grind. Level Up. Repeat.',
            style: TextStyle(
              color: const Color(0xFFFF6B35),
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.5,
            ),
          )
          .animate(delay: 700.ms)
          .fadeIn(duration: 600.ms),

        ]),
      ),
    );
  }
}
```

---

## 🧘 Zen Modu — lib/screens/zen_screen.dart

```dart
// Üstteki buton ile açılır.
// Ekran kilitlenir, tam ekran olur, sadece süre görünür.
// Geri dönmek için ekrana uzun bas.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:google_fonts/google_fonts.dart';

class ZenScreen extends StatefulWidget {
  final int remainingSeconds;
  final bool isBreak;
  final VoidCallback onExit;

  const ZenScreen({
    super.key,
    required this.remainingSeconds,
    required this.isBreak,
    required this.onExit,
  });

  @override
  State<ZenScreen> createState() => _ZenScreenState();
}

class _ZenScreenState extends State<ZenScreen> {
  late int _seconds;

  @override
  void initState() {
    super.initState();
    _seconds = widget.remainingSeconds;
    // Tam ekran + ekranı uyanık tut
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    WakelockPlus.enable();
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    WakelockPlus.disable();
    super.dispose();
  }

  String get _timeStr {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: widget.onExit,     // Uzun basınca çık
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [

            // Durum etiketi
            Text(
              widget.isBreak ? '☕  MOLA' : '🧘  ZEN MODU',
              style: const TextStyle(
                color: Colors.white38,
                fontSize: 13,
                letterSpacing: 3,
              ),
            ),

            const SizedBox(height: 24),

            // Büyük saat
            Text(_timeStr,
              style: GoogleFonts.spaceMono(
                fontSize: 80,
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
              ),
            ),

            const SizedBox(height: 40),

            const Text(
              'Çıkmak için uzun bas',
              style: TextStyle(color: Colors.white24, fontSize: 12),
            ),

          ]),
        ),
      ),
    );
  }
}
```

**Home ekranı alt buton düzeni — görsele göre:**

```dart
// ── Ana ekranın alt kısmı ──────────────────────────────────────
// Düzen (yukarıdan aşağıya):
//   1. Play/Pause + Reset + Skip kontrolleri (ortada)
//   2. 3 yuvarlak ikon butonu yan yana (oyunlar | zen | karakterler)
//   3. Tam genişlik turuncu "Uygulamaları Kilitle" butonu

// ── 3 ikon buton satırı ────────────────────────────────────────
Widget _buildBottomIcons() {
  return Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [

      // 🎮 Oyunlar
      _iconRoundBtn(
        icon: Icons.sports_esports_rounded,
        onTap: () {
          if (!StorageService.i.gamesUnlocked) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: const Text('🔒 Önce 25 dk pomodoro tamamla!'),
              backgroundColor: Colors.red.shade900,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            ));
            return;
          }
          Navigator.push(context,
            MaterialPageRoute(builder: (_) => const GamesMenu()));
        },
        locked: !StorageService.i.gamesUnlocked,
      ),

      const SizedBox(width: 24),

      // 🌙 Zen Modu
      _iconRoundBtn(
        icon: Icons.dark_mode_rounded,
        onTap: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => ZenScreen(
            remainingSeconds: _seconds,
            isBreak: _isBreak,
            onExit: () => Navigator.pop(context),
          ),
        )),
      ),

      const SizedBox(width: 24),

      // 👥 Karakterler
      _iconRoundBtn(
        icon: Icons.groups_rounded,
        onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const CharactersScreen())),
      ),

    ],
  );
}

// Yuvarlak koyu arka planlı ikon butonu (görseldeki stil)
Widget _iconRoundBtn({
  required IconData icon,
  required VoidCallback onTap,
  bool locked = false,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      width: 60, height: 60,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF1E1E2E),
        border: Border.all(color: Colors.white10),
      ),
      child: Stack(alignment: Alignment.center, children: [
        Icon(icon, color: Colors.white70, size: 26),
        if (locked)
          Positioned(
            right: 8, bottom: 8,
            child: Container(
              width: 14, height: 14,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFFF6B35),
              ),
              child: const Icon(Icons.lock_rounded,
                size: 9, color: Colors.white),
            ),
          ),
      ]),
    ),
  );
}

// ── Tam genişlik kilit butonu (görseldeki turuncu buton) ────────
Widget _buildLockButton() {
  return SizedBox(
    width: double.infinity,
    child: ElevatedButton.icon(
      onPressed: _toggleLock,
      icon: Icon(
        _locked ? Icons.lock_open_rounded : Icons.lock_rounded,
        size: 20,
      ),
      label: Text(
        _locked ? 'Kilidi Aç  (XP Cezası Başlar!)' : 'Uygulamaları Kilitle',
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: _locked
            ? Colors.red.shade900
            : const Color(0xFFFF6B35),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        elevation: _locked ? 0 : 4,
        shadowColor: const Color(0xFFFF6B35).withOpacity(.4),
      ),
    ),
  );
}

// ── build() içindeki tam alt bölüm ─────────────────────────────
// Column'un sonuna ekle:
//
// const Spacer(),
// _buildBottomIcons(),
// const SizedBox(height: 20),
// _buildLockButton(),
// const SizedBox(height: 32),
```

---

## 🎮 Oyun Sistemi

### Kurallar
- Oyunlar **sadece 25 dk pomodoro tamamlandıktan sonra** açılır
- **Toplam 5 dakikalık tek bir sayaç** `GamesMenu` açıldığında başlar
- Kullanıcı oyunlar arasında geçiş yapsa bile sayaç **durmaz**, devam eder
- 5 dakika dolunca hangi oyunda olursa olsun otomatik ana ekrana döner
- Bir sonraki 5 dk hak ancak **yeni bir 25 dk pomodoro** tamamlandıktan sonra açılır
- Her oyunun **kendi level sistemi** var → UserDefaults'a kaydedilir

### games_menu.dart

```dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/storage_service.dart';
import 'games/word_match_game.dart';
import 'games/memory_game.dart';
import 'games/math_blitz_game.dart';
import 'games/bubble_pop_game.dart';
import 'games/word_chain_game.dart';

class GamesMenu extends StatefulWidget {
  const GamesMenu({super.key});
  @override
  State<GamesMenu> createState() => _GamesMenuState();
}

class _GamesMenuState extends State<GamesMenu> {
  // ── Tek global sayaç: 5 dakika, GamesMenu açılınca başlar ──────
  static const _totalSec = 5 * 60;
  int _remaining = _totalSec;
  Timer? _timer;

  static const _games = [
    {'id': 'word_match',  'name': 'Kelime Eşleştirme', 'emoji': '🔤',
     'desc': 'Zıt anlamlıları eşleştir'},
    {'id': 'memory',      'name': 'Hafıza Kartları',    'emoji': '🃏',
     'desc': 'Kartları ezberle ve eşleştir'},
    {'id': 'math_blitz',  'name': 'Matematik Blitz',    'emoji': '🔢',
     'desc': 'Hızlı aritmetik soruları çöz'},
    {'id': 'bubble_pop',  'name': 'Balon Patlatma',     'emoji': '🫧',
     'desc': 'Sıralı sayıları patlat'},
    {'id': 'word_chain',  'name': 'Kelime Zinciri',     'emoji': '🔗',
     'desc': 'Son harfle yeni kelime türet'},
  ];

  @override
  void initState() {
    super.initState();
    _startGlobalTimer();
  }

  void _startGlobalTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remaining <= 0) {
        _timer?.cancel();
        _onTimeUp();
      } else {
        setState(() => _remaining--);
      }
    });
  }

  // 5 dk doldu → oyun hakkı sıfırla, ana ekrana dön
  void _onTimeUp() {
    StorageService.i.setGamesUnlocked(false);   // Bir sonraki pomodoroya kadar kilitli
    if (!mounted) return;
    Navigator.popUntil(context, (r) => r.isFirst);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _timeStr {
    final m = (_remaining ~/ 60).toString().padLeft(2, '0');
    final s = (_remaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  // Oyun ekranına geçerken kalan süreyi ilet — sayaç durmaz
  void _openGame(BuildContext ctx, String id) {
    final screen = _screenFor(id, _remaining);
    Navigator.push(ctx, MaterialPageRoute(builder: (_) => screen)).then((_) {
      // Oyundan döndüğünde sayaç zaten GamesMenu'da çalışmaya devam ediyordu
      if (_remaining <= 0) _onTimeUp();
    });
  }

  Widget _screenFor(String id, int remainingSec) {
    switch (id) {
      case 'word_match':  return WordMatchGame(remainingSeconds: remainingSec);
      case 'memory':      return MemoryGame(remainingSeconds: remainingSec);
      case 'math_blitz':  return MathBlitzGame(remainingSeconds: remainingSec);
      case 'bubble_pop':  return BubblePopGame(remainingSeconds: remainingSec);
      case 'word_chain':  return WordChainGame(remainingSeconds: remainingSec);
      default:            return WordMatchGame(remainingSeconds: remainingSec);
    }
  }

  Widget _buildTimerHeader() {
    final pct = _remaining / _totalSec;
    final color = pct > 0.4
        ? Colors.greenAccent
        : pct > 0.15
            ? Colors.orange
            : Colors.redAccent;
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(.5)),
      ),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('🎮 Oyun Süresi',
            style: TextStyle(color: Colors.white70,
              fontWeight: FontWeight.bold, fontSize: 14)),
          Text(_timeStr,
            style: TextStyle(color: color, fontSize: 20,
              fontWeight: FontWeight.bold,
              fontFamily: 'SpaceMono')),
        ]),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: pct,
          backgroundColor: Colors.white12,
          color: color,
          minHeight: 6,
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 6),
        Text('Süre dolunca ana ekrana dönülür — oyunlar arasında sayaç durmaz',
          style: const TextStyle(color: Colors.white38, fontSize: 11),
          textAlign: TextAlign.center),
      ]),
    );
  }

  Widget _buildGameCard(BuildContext ctx, Map game) {
    final level = StorageService.i.getGameLevel(game['id']!);
    return GestureDetector(
      onTap: () => _openGame(ctx, game['id']!),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2E),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFFF6B35).withOpacity(.3)),
        ),
        child: Row(children: [
          Text(game['emoji']!, style: const TextStyle(fontSize: 36)),
          const SizedBox(width: 16),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(game['name']!, style: const TextStyle(
                color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 3),
              Text(game['desc']!, style: const TextStyle(
                color: Colors.white54, fontSize: 12)),
            ],
          )),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFFF6B35).withOpacity(.15),
              borderRadius: BorderRadius.circular(12)),
            child: Text('Lv.$level', style: const TextStyle(
              color: Color(0xFFFF6B35), fontWeight: FontWeight.bold)),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext ctx) => Scaffold(
    backgroundColor: const Color(0xFF0A0A0F),
    appBar: AppBar(
      backgroundColor: Colors.transparent,
      title: Text('Oyunlar', style: GoogleFonts.bebasNeue(
        fontSize: 26, color: const Color(0xFFFF6B35), letterSpacing: 2)),
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildTimerHeader(),
        ..._games.map((g) => _buildGameCard(ctx, g)),
      ],
    ),
  );
}
```

---

### Oyun Base Widget — Kalan Süre Göstergesi

```dart
// lib/widgets/game_timer_bar.dart
// Sayacı BAŞLATMAZ — sadece GamesMenu'dan gelen kalan süreyi gösterir.
// Asıl sayaç GamesMenu'dadır, oyunlar arasında durmaz.

import 'package:flutter/material.dart';

class GameTimerBar extends StatelessWidget {
  final int remainingSeconds;   // GamesMenu'dan iletilen kalan süre
  const GameTimerBar({super.key, required this.remainingSeconds});

  static const _total = 5 * 60;

  @override
  Widget build(BuildContext ctx) {
    final pct = remainingSeconds / _total;
    final color = pct > 0.4
        ? Colors.greenAccent
        : pct > 0.15
            ? Colors.orange
            : Colors.redAccent;
    final m = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (remainingSeconds % 60).toString().padLeft(2, '0');
    return Column(children: [
      LinearProgressIndicator(
        value: pct.clamp(0.0, 1.0),
        backgroundColor: const Color(0xFF1E1E2E),
        color: color,
        minHeight: 6,
        borderRadius: BorderRadius.circular(4),
      ),
      const SizedBox(height: 4),
      Text('$m:$s kaldı',
        style: TextStyle(color: color, fontSize: 11,
          fontWeight: FontWeight.bold)),
    ]);
  }
}
```

---

### Oyun 1 — Kelime Eşleştirme (word_match_game.dart)

```dart
import 'dart:math';
import 'package:flutter/material.dart';
import '../../services/storage_service.dart';
import '../../widgets/game_timer_bar.dart';

class WordMatchGame extends StatefulWidget {
  final int remainingSeconds;   // GamesMenu'dan gelir
  const WordMatchGame({super.key, required this.remainingSeconds});
  @override
  State<WordMatchGame> createState() => _WordMatchState();
}

class _WordMatchState extends State<WordMatchGame> {
  static const _id = 'word_match';
  static const _pairs = [
    ['Büyük', 'Küçük'], ['Hızlı', 'Yavaş'], ['Mutlu', 'Üzgün'],
    ['Açık', 'Kapalı'], ['Sıcak', 'Soğuk'], ['Eski', 'Yeni'],
    ['Güzel', 'Çirkin'], ['Güçlü', 'Zayıf'], ['Dolu', 'Boş'],
    ['Uzun', 'Kısa'], ['Yukarı', 'Aşağı'], ['İleri', 'Geri'],
  ];

  int _score = 0;
  int _level = 1;
  String? _selected;
  late List<String> _cards;

  @override
  void initState() {
    super.initState();
    _level = StorageService.i.getGameLevel(_id);
    _buildRound();
  }

  void _buildRound() {
    final r = Random();
    final picked = (_pairs..shuffle(r)).take(3 + _level.clamp(0, 3)).toList();
    _cards = picked.expand((p) => p).toList()..shuffle(r);
    setState(() => _selected = null);
  }

  void _onTap(String word) {
    if (_selected == null) {
      setState(() => _selected = word);
      return;
    }
    final match = _pairs.any((p) =>
      (p[0] == _selected && p[1] == word) ||
      (p[1] == _selected && p[0] == word));

    if (match) {
      _score += 10;
      if (_score >= _level * 50) {
        _level++;
        StorageService.i.saveGameProgress(_id, _level, _score);
      }
      _buildRound();
    } else {
      setState(() => _selected = null);
    }
  }

  @override
  Widget build(BuildContext ctx) => Scaffold(
    backgroundColor: const Color(0xFF0A0A0F),
    appBar: AppBar(
      backgroundColor: Colors.transparent,
      title: Text('Kelime Eşleştirme  Lv.$_level',
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      actions: [Padding(
        padding: const EdgeInsets.only(right: 16),
        child: Center(child: Text('$_score puan',
          style: const TextStyle(color: Color(0xFFFF6B35),
            fontWeight: FontWeight.bold))),
      )],
    ),
    body: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        // Sadece gösterim — sayaç GamesMenu'da çalışıyor
        GameTimerBar(remainingSeconds: widget.remainingSeconds),
        const SizedBox(height: 12),
        const Text('Zıt anlamlıları eşleştir',
          style: TextStyle(color: Colors.white54, fontSize: 13)),
        const SizedBox(height: 20),
        Expanded(child: GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 12, crossAxisSpacing: 12,
          children: _cards.map((w) {
            final sel = w == _selected;
            return GestureDetector(
              onTap: () => _onTap(w),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: sel
                    ? const Color(0xFFFF6B35).withOpacity(.25)
                    : const Color(0xFF1E1E2E),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: sel ? const Color(0xFFFF6B35) : Colors.white12)),
                child: Center(child: Text(w,
                  style: TextStyle(
                    color: sel ? const Color(0xFFFF6B35) : Colors.white,
                    fontSize: 16, fontWeight: FontWeight.bold))),
              ),
            );
          }).toList(),
        )),
      ]),
    ),
  );
}
```

---

### Oyun 2 — Hafıza Kartları (memory_game.dart)

```dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../services/storage_service.dart';
import '../../widgets/game_timer_bar.dart';

class MemoryGame extends StatefulWidget {
  final int remainingSeconds;
  const MemoryGame({super.key, required this.remainingSeconds});
  @override
  State<MemoryGame> createState() => _MemoryState();
}

class _MemoryState extends State<MemoryGame> {
  static const _id = 'memory';
  static const _emojis = ['🍎','🚀','🌙','⚡','🎯','🔥','💎','🌊','🎵','🦋'];

  late List<String> _cards;
  List<int> _flipped = [];
  List<int> _matched = [];
  bool _checking     = false;
  int _score = 0, _level = 1;

  @override
  void initState() {
    super.initState();
    _level = StorageService.i.getGameLevel(_id);
    _buildDeck();
  }

  void _buildDeck() {
    final count = 4 + (_level * 2).clamp(0, 6);
    final picked = _emojis.take(count).toList();
    _cards = [...picked, ...picked]..shuffle(Random());
    setState(() { _flipped = []; _matched = []; });
  }

  void _flip(int i) {
    if (_checking || _flipped.contains(i) || _matched.contains(i)) return;
    setState(() => _flipped.add(i));
    if (_flipped.length == 2) {
      _checking = true;
      Future.delayed(const Duration(milliseconds: 700), () {
        if (_cards[_flipped[0]] == _cards[_flipped[1]]) {
          _matched.addAll(_flipped);
          _score += 20;
          if (_matched.length == _cards.length) {
            _level++;
            StorageService.i.saveGameProgress(_id, _level, _score);
            _buildDeck();
          }
        }
        setState(() { _flipped = []; _checking = false; });
      });
    }
  }

  @override
  Widget build(BuildContext ctx) => Scaffold(
    backgroundColor: const Color(0xFF0A0A0F),
    appBar: AppBar(backgroundColor: Colors.transparent,
      title: Text('Hafıza Kartları  Lv.$_level',
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    ),
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        GameTimerBar(remainingSeconds: widget.remainingSeconds),
        const SizedBox(height: 16),
        Expanded(child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4, mainAxisSpacing: 10, crossAxisSpacing: 10),
          itemCount: _cards.length,
          itemBuilder: (_, i) {
            final show = _flipped.contains(i) || _matched.contains(i);
            return GestureDetector(
              onTap: () => _flip(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  color: _matched.contains(i)
                    ? Colors.green.shade900
                    : show ? const Color(0xFF2E2E4E) : const Color(0xFFFF6B35),
                  borderRadius: BorderRadius.circular(12)),
                child: Center(child: Text(
                  show ? _cards[i] : '?',
                  style: TextStyle(fontSize: show ? 28 : 22,
                    color: show ? null : Colors.white))),
              ),
            );
          },
        )),
      ]),
    ),
  );
}
```

---

### Oyun 3 — Matematik Blitz (math_blitz_game.dart)

```dart
import 'dart:math';
import 'package:flutter/material.dart';
import '../../services/storage_service.dart';
import '../../widgets/game_timer_bar.dart';

class MathBlitzGame extends StatefulWidget {
  final int remainingSeconds;
  const MathBlitzGame({super.key, required this.remainingSeconds});
  @override
  State<MathBlitzGame> createState() => _MathBlitzState();
}

class _MathBlitzState extends State<MathBlitzGame> {
  static const _id = 'math_blitz';
  final _rng = Random();
  int _a = 0, _b = 0, _correct = 0;
  late List<int> _options;
  int _score = 0, _level = 1;
  String _op = '+';

  @override
  void initState() {
    super.initState();
    _level = StorageService.i.getGameLevel(_id);
    _next();
  }

  void _next() {
    _op = _level < 3 ? '+' : ['+', '-', '×'][_rng.nextInt(3)];
    _a = _rng.nextInt(10 * _level) + 1;
    _b = _rng.nextInt(10) + 1;
    _correct = _op == '+' ? _a + _b : _op == '-' ? _a - _b : _a * _b;
    final wrong = List.generate(3, (_) {
      int v;
      do { v = _correct + _rng.nextInt(11) - 5; } while (v == _correct);
      return v;
    });
    _options = [...wrong, _correct]..shuffle(_rng);
    setState(() {});
  }

  void _answer(int v) {
    if (v == _correct) {
      _score += 10 * _level;
      if (_score >= _level * 80) {
        _level++;
        StorageService.i.saveGameProgress(_id, _level, _score);
      }
    } else {
      _score = (_score - 5).clamp(0, 9999);
    }
    _next();
  }

  @override
  Widget build(BuildContext ctx) => Scaffold(
    backgroundColor: const Color(0xFF0A0A0F),
    appBar: AppBar(backgroundColor: Colors.transparent,
      title: Text('Matematik Blitz  Lv.$_level',
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    ),
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(children: [
        GameTimerBar(remainingSeconds: widget.remainingSeconds),
        const Spacer(),
        Text('$_a $_op $_b = ?',
          style: const TextStyle(color: Colors.white,
            fontSize: 52, fontWeight: FontWeight.bold)),
        const SizedBox(height: 48),
        GridView.count(
          shrinkWrap: true,
          crossAxisCount: 2,
          mainAxisSpacing: 14, crossAxisSpacing: 14,
          children: _options.map((v) => GestureDetector(
            onTap: () => _answer(v),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2E),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white12)),
              child: Center(child: Text('$v',
                style: const TextStyle(color: Colors.white,
                  fontSize: 28, fontWeight: FontWeight.bold))),
            ),
          )).toList(),
        ),
        const Spacer(),
        Text('$_score puan',
          style: const TextStyle(color: Color(0xFFFF6B35),
            fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
      ]),
    ),
  );
}
```

---

### Oyun 4 — Balon Patlatma (bubble_pop_game.dart)

```dart
import 'dart:math';
import 'package:flutter/material.dart';
import '../../services/storage_service.dart';
import '../../widgets/game_timer_bar.dart';

class BubblePopGame extends StatefulWidget {
  final int remainingSeconds;
  const BubblePopGame({super.key, required this.remainingSeconds});
  @override
  State<BubblePopGame> createState() => _BubbleState();
}

class _BubbleState extends State<BubblePopGame> {
  static const _id = 'bubble_pop';
  final _rng = Random();
  late List<int> _numbers;
  int _next = 1, _score = 0, _level = 1;

  @override
  void initState() {
    super.initState();
    _level = StorageService.i.getGameLevel(_id);
    _build();
  }

  void _build() {
    final count = 9 + _level * 3;
    _numbers = List.generate(count, (i) => i + 1)..shuffle(_rng);
    setState(() => _next = 1);
  }

  void _pop(int n) {
    if (n != _next) return;
    _score += 5;
    _next++;
    if (_numbers.where((x) => x >= _next).isEmpty) {
      _level++;
      StorageService.i.saveGameProgress(_id, _level, _score);
      _build();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext ctx) => Scaffold(
    backgroundColor: const Color(0xFF0A0A0F),
    appBar: AppBar(backgroundColor: Colors.transparent,
      title: Text('Balon Patlatma  Lv.$_level',
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    ),
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        GameTimerBar(remainingSeconds: widget.remainingSeconds),
        const SizedBox(height: 8),
        Text('Sıradaki: $_next',
          style: const TextStyle(color: Color(0xFFFF6B35),
            fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Expanded(child: GridView.count(
          crossAxisCount: 4,
          mainAxisSpacing: 10, crossAxisSpacing: 10,
          children: _numbers.map((n) {
            final popped = n < _next;
            return GestureDetector(
              onTap: () => _pop(n),
              child: AnimatedOpacity(
                opacity: popped ? 0 : 1,
                duration: const Duration(milliseconds: 200),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF4A90D9 + (n * 777777) % 0x444444),
                    boxShadow: [BoxShadow(
                      color: Colors.blue.withOpacity(.3), blurRadius: 8)]),
                  child: Center(child: Text('$n',
                    style: const TextStyle(color: Colors.white,
                      fontWeight: FontWeight.bold, fontSize: 16))),
                ),
              ),
            );
          }).toList(),
        )),
      ]),
    ),
  );
}
```

---

### Oyun 5 — Kelime Zinciri (word_chain_game.dart)

```dart
import 'package:flutter/material.dart';
import '../../services/storage_service.dart';
import '../../widgets/game_timer_bar.dart';

class WordChainGame extends StatefulWidget {
  final int remainingSeconds;
  const WordChainGame({super.key, required this.remainingSeconds});
  @override
  State<WordChainGame> createState() => _WordChainState();
}

class _WordChainState extends State<WordChainGame> {
  static const _id = 'word_chain';
  static const _pool = [
    'araba','at','top','nar','ev','ağaç','çiçek','kalem','masa','kedi',
    'it','taş','çay','yol','dal','limon','nehir','resim','sis','kağıt',
    'toprak','renk','kule','elma','dilek','kapı','arı','ot','ip','ada',
  ];

  final _ctrl  = TextEditingController();
  final _used  = <String>[];
  String _current = 'araba';
  int _score = 0, _level = 1;
  String? _error;

  @override
  void initState() {
    super.initState();
    _level = StorageService.i.getGameLevel(_id);
  }

  void _submit() {
    final word = _ctrl.text.trim().toLowerCase();
    _ctrl.clear();
    if (word.isEmpty) return;

    final lastChar = _current[_current.length - 1];
    if (word[0] != lastChar) {
      setState(() => _error = '❌ Kelime "$lastChar" ile başlamalı!');
      return;
    }
    if (_used.contains(word)) {
      setState(() => _error = '❌ Bu kelime zaten kullanıldı!');
      return;
    }
    if (!_pool.contains(word)) {
      setState(() => _error = '❌ Kelimeyi tanımıyorum!');
      return;
    }

    _used.add(word);
    _score += 15;
    if (_score >= _level * 60) {
      _level++;
      StorageService.i.saveGameProgress(_id, _level, _score);
    }
    setState(() { _current = word; _error = null; });
  }

  @override
  Widget build(BuildContext ctx) => Scaffold(
    backgroundColor: const Color(0xFF0A0A0F),
    appBar: AppBar(backgroundColor: Colors.transparent,
      title: Text('Kelime Zinciri  Lv.$_level',
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    ),
    body: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        GameTimerBar(remainingSeconds: widget.remainingSeconds),
        const SizedBox(height: 20),
        Text('Mevcut: $_current',
          style: const TextStyle(color: Color(0xFFFF6B35),
            fontSize: 26, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text('"${_current[_current.length-1]}" harfi ile başlayan kelime gir',
          style: const TextStyle(color: Colors.white54, fontSize: 13)),
        const SizedBox(height: 24),
        TextField(
          controller: _ctrl, autofocus: true,
          style: const TextStyle(color: Colors.white, fontSize: 18),
          decoration: InputDecoration(
            hintText: 'Kelime yaz...',
            hintStyle: const TextStyle(color: Colors.white38),
            filled: true, fillColor: const Color(0xFF1E1E2E),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none),
            suffixIcon: IconButton(
              icon: const Icon(Icons.send_rounded, color: Color(0xFFFF6B35)),
              onPressed: _submit),
          ),
          onSubmitted: (_) => _submit(),
        ),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(_error!, style: const TextStyle(color: Colors.redAccent)),
        ],
        const SizedBox(height: 20),
        Text('$_score puan  •  ${_used.length} kelime',
          style: const TextStyle(color: Colors.white54)),
        const SizedBox(height: 16),
        Expanded(child: ListView(
          reverse: true,
          children: _used.reversed.map((w) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Text('✅ $w',
              style: const TextStyle(color: Colors.white60)),
          )).toList(),
        )),
      ]),
    ),
  );
}
```

---

## 🚀 Kurulum

```bash
# 1. Proje oluştur
flutter create grindpom --org com.grindpom --platforms ios
cd grindpom

# 2. pubspec.yaml'ı yapıştır
flutter pub get

# 3. iOS bağımlılıkları
cd ios && pod install && cd ..

# 4. Simülatörde çalıştır
flutter run -d iPhone

# 5. Release build
flutter build ios --release
```

---

## 📊 Oyun Level Sistemi

| Oyun | Level Atlama Koşulu | Zorluk Artışı |
|------|---------------------|---------------|
| Kelime Eşleştirme | Level × 50 puan | Daha fazla kart çifti |
| Hafıza Kartları | Tüm kartları eşleştir | Kart sayısı artar |
| Matematik Blitz | Level × 80 puan | Büyük sayılar, çarpma |
| Balon Patlatma | Tüm balonları sırayla | Balon sayısı artar |
| Kelime Zinciri | Level × 60 puan | — |

Tüm levellar **UserDefaults'a** kaydedilir, veritabanı kullanılmaz.

---

## 🔒 iOS Uygulama Kilitleme Özeti

| Özellik | Android | iOS |
|---------|---------|-----|
| Diğer uygulamaları engelle | ✅ Accessibility Service | ⚠️ Apple izin vermez |
| Çözüm | Doğrudan engel | Focus Mode (Odak Modu) |
| Bildirim filtresi | Tam kontrol | Sadece Telefon + Mesaj |
| Kurulum | Otomatik | Tek seferlik kullanıcı ayarı |

---

*GrindPom iOS — Grind. Level Up. Repeat. 🔥*

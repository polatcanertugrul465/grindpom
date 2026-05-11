import 'dart:async';
import 'package:flutter/material.dart';



import '../services/storage_service.dart';
import '../services/focus_service.dart';
import '../services/xp_service.dart';
import '../services/notification_service.dart';

import '../widgets/timer_ring.dart';
import '../widgets/xp_bar.dart';

import 'zen_screen.dart';
import 'characters_screen.dart';
import 'games/games_menu.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const int _pomodoroDuration = 25 * 60;
  static const int _breakDuration = 5 * 60;

  int _seconds = _pomodoroDuration;
  bool _isBreak = false;
  bool _isRunning = false;
  bool _locked = false;
  
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _checkLockStatus();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _checkLockStatus() async {
    final locked = await FocusService().isLocked();
    setState(() => _locked = locked);
  }

  void _startTimer() {
    if (_isRunning) return;
    
    // Uygulama kilitli değilse pomodoro başlatılamaz uyarı
    if (!_isBreak && !_locked) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Lütfen önce Odak Modunu aktif etmek için uygulamaları kilitle!'),
          backgroundColor: Colors.red.shade900,
        ),
      );
      return;
    }

    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (_seconds > 0) {
        setState(() => _seconds--);
      } else {
        _timer?.cancel();
        setState(() => _isRunning = false);
        await _onSessionComplete();
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _seconds = _isBreak ? _breakDuration : _pomodoroDuration;
    });
  }

  void _skipSession() async {
    _timer?.cancel();
    setState(() => _isRunning = false);
    await _onSessionComplete();
  }

  Future<void> _onSessionComplete() async {
    if (!_isBreak) {
      // Pomodoro bitti
      await StorageService.i.setGamesUnlocked(true);
      await StorageService.i.setPomodoros(StorageService.i.pomodoros + 1);
      await XPService.i.addXP(250); // Her başarılı pomodoro 250 XP
      await NotificationService.i.showPomodoroComplete();
      
      setState(() {
        _isBreak = true;
        _seconds = _breakDuration;
      });
    } else {
      // Mola bitti
      await StorageService.i.setGamesUnlocked(false);
      await NotificationService.i.showBreakComplete();
      
      setState(() {
        _isBreak = false;
        _seconds = _pomodoroDuration;
      });
    }
  }

  Future<void> _toggleLock() async {
    final focus = FocusService();
    if (_locked) {
      // Kilidi aç
      await focus.disableStudyFocus();
      await XPService.i.applyPenalty();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kilit Açıldı! -50 XP Ceza Alındı.')),
      );
    } else {
      // Kilitle
      await focus.enableStudyFocus();
    }
    await _checkLockStatus();
  }

  @override
  Widget build(BuildContext context) {
    final totalXP = StorageService.i.xp;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              // Üst Menü / XP Bar
              XPBar(totalXP: totalXP),
              
              const SizedBox(height: 32),
              
              // Timer
              TimerRing(
                remainingSeconds: _seconds,
                totalSeconds: _isBreak ? _breakDuration : _pomodoroDuration,
                isBreak: _isBreak,
                isRunning: _isRunning,
              ),

              const SizedBox(height: 48),

              // Kontroller
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: _resetTimer,
                    icon: const Icon(Icons.refresh_rounded),
                    color: Colors.white54,
                    iconSize: 32,
                  ),
                  const SizedBox(width: 24),
                  GestureDetector(
                    onTap: _isRunning ? _pauseTimer : _startTimer,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFFF6B35),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF6B35).withValues(alpha: 0.4),
                            blurRadius: 16,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: Icon(
                        _isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  IconButton(
                    onPressed: _skipSession,
                    icon: const Icon(Icons.skip_next_rounded),
                    color: Colors.white54,
                    iconSize: 32,
                  ),
                ],
              ),

              const Spacer(),
              
              _buildBottomIcons(),
              
              const SizedBox(height: 20),
              
              _buildLockButton(),
              
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // ── Ana ekranın alt kısmı ──────────────────────────────────────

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
          shadowColor: const Color(0xFFFF6B35).withValues(alpha: .4),
        ),
      ),
    );
  }
}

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

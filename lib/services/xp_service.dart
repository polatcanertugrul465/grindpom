import 'storage_service.dart';

class XPService {
  static XPService? _instance;
  static XPService get i => _instance ??= XPService._();
  XPService._();

  // Her level için gereken base XP
  // Formül: level * 100
  int getLevel(int xp) {
    int level = 1;
    int requiredXP = 100;
    int currentXp = xp;

    while (currentXp >= requiredXP) {
      currentXp -= requiredXP;
      level++;
      requiredXP = level * 100;
    }
    return level;
  }

  // Şu anki level içindeki ilerlemeyi hesaplar
  int getCurrentLevelXP(int xp) {
    int level = 1;
    int requiredXP = 100;
    int currentXp = xp;

    while (currentXp >= requiredXP) {
      currentXp -= requiredXP;
      level++;
      requiredXP = level * 100;
    }
    return currentXp;
  }

  int getRequiredXPForNextLevel(int xp) {
    int level = getLevel(xp);
    return level * 100;
  }

  Future<void> addXP(int amount) async {
    final current = StorageService.i.xp;
    final penalty = StorageService.i.penalty;
    
    // Eğer ceza varsa %50 daha az XP alır
    int finalAmount = penalty ? (amount / 2).floor() : amount;
    
    await StorageService.i.setXP(current + finalAmount);
  }

  // Ceza ile XP düşürme
  Future<void> applyPenalty() async {
    final current = StorageService.i.xp;
    int newXP = current - 50;
    if (newXP < 0) newXP = 0;
    await StorageService.i.setXP(newXP);
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/storage_service.dart';

class CharactersScreen extends StatefulWidget {
  const CharactersScreen({super.key});

  @override
  State<CharactersScreen> createState() => _CharactersScreenState();
}

class _CharactersScreenState extends State<CharactersScreen> {
  late List<int> _unlockedChars;
  late int _selectedChar;

  @override
  void initState() {
    super.initState();
    _unlockedChars = StorageService.i.unlockedCharacters;
    _selectedChar = StorageService.i.selectedCharId;
  }

  void _selectCharacter(int id) async {
    if (!_unlockedChars.contains(id)) return;
    await StorageService.i.setSelectedChar(id);
    setState(() {
      _selectedChar = id;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          'Karakterler',
          style: GoogleFonts.bebasNeue(
            fontSize: 28,
            color: const Color(0xFFFF6B35),
            letterSpacing: 2,
          ),
        ),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.8,
        ),
        itemCount: 30,
        itemBuilder: (context, index) {
          final id = index + 1;
          final isUnlocked = _unlockedChars.contains(id);
          final isSelected = id == _selectedChar;

          return GestureDetector(
            onTap: () => _selectCharacter(id),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2E),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? const Color(0xFFFF6B35) : Colors.white10,
                  width: isSelected ? 3 : 1,
                ),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Icon(
                      Icons.person_rounded,
                      size: 48,
                      color: isUnlocked ? Colors.white70 : Colors.white24,
                    ),
                  ),
                  if (!isUnlocked)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Center(
                          child: Icon(Icons.lock_rounded, color: Colors.white54),
                        ),
                      ),
                    ),
                  if (isSelected)
                    const Positioned(
                      top: 8,
                      right: 8,
                      child: Icon(
                        Icons.check_circle_rounded,
                        color: Color(0xFFFF6B35),
                        size: 20,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

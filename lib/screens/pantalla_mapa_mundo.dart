import 'package:flutter/material.dart';

/// Level data model
class LevelData {
  final String id;
  final String name;
  final int worldIndex;
  final int levelIndex;
  final bool isUnlocked;
  final int stars;
  final double? bestTime;

  LevelData({
    required this.id,
    required this.name,
    required this.worldIndex,
    required this.levelIndex,
    this.isUnlocked = false,
    this.stars = 0,
    this.bestTime,
  });
}

/// World map screen showing all levels
class WorldMapScreen extends StatefulWidget {
  const WorldMapScreen({super.key});

  @override
  State<WorldMapScreen> createState() => _WorldMapScreenState();
}

class _WorldMapScreenState extends State<WorldMapScreen> {
  int _selectedWorld = 0;
  bool _isNavigating = false;

  // World data
  final List<Map<String, dynamic>> _worlds = [
    {'name': 'Bosque de Sierras', 'color': Colors.green, 'icon': Icons.forest},
    {'name': 'Fábrica Ardiente', 'color': Colors.orange, 'icon': Icons.factory},
    {
      'name': 'Ruinas Olvidadas',
      'color': Colors.purple,
      'icon': Icons.account_balance,
    },
  ];

  // Mock level data - replace with real data from Hive/Supabase
  List<LevelData> _getLevelsForWorld(int worldIndex) {
    return List.generate(15, (index) {
      return LevelData(
        id: 'world${worldIndex + 1}_level${index + 1}',
        name: 'Level ${index + 1}',
        worldIndex: worldIndex,
        levelIndex: index,
        isUnlocked: index == 0 || index < 3, // First 3 levels unlocked for demo
        stars: index < 2 ? (3 - index) : 0,
        bestTime: index < 2 ? 30.5 + (index * 10) : null,
      );
    });
  }

  void _playLevel(LevelData level) {
    if (_isNavigating) return;

    if (!level.isUnlocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Complete previous levels to unlock!')),
      );
      return;
    }

    setState(() => _isNavigating = true);
    Navigator.of(context).pushNamed('/game', arguments: level.id).then((_) {
      if (mounted) {
        setState(() => _isNavigating = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final levels = _getLevelsForWorld(_selectedWorld);

    return Scaffold(
      appBar: AppBar(
        title: const Text('World Map'),
        actions: [
          IconButton(
            icon: const Icon(Icons.leaderboard),
            onPressed: () => Navigator.of(context).pushNamed('/leaderboard'),
          ),
          IconButton(
            icon: const Icon(Icons.shopping_bag),
            onPressed: () => Navigator.of(context).pushNamed('/store'),
          ),
        ],
      ),
      body: Column(
        children: [
          // World selector
          Container(
            height: 120,
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _worlds.length,
              itemBuilder: (context, index) {
                return _buildWorldTab(index);
              },
            ),
          ),

          // Level grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 1,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: levels.length,
              itemBuilder: (context, index) {
                return _buildLevelCard(levels[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorldTab(int index) {
    final world = _worlds[index];
    final isSelected = _selectedWorld == index;

    return GestureDetector(
      onTap: () => setState(() => _selectedWorld = index),
      child: Container(
        width: 100,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? world['color'] : Colors.grey[300],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.white : Colors.grey[400]!,
            width: isSelected ? 3 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: world['color'].withValues(alpha: 0.5),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              world['icon'],
              size: 40,
              color: isSelected ? Colors.white : Colors.grey[600],
            ),
            const SizedBox(height: 8),
            Text(
              world['name'],
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.white : Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelCard(LevelData level) {
    return InkWell(
      onTap: () => _playLevel(level),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: level.isUnlocked
              ? _worlds[level.worldIndex]['color']
              : Colors.grey[300],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: level.isUnlocked ? Colors.white : Colors.grey[400]!,
            width: 2,
          ),
        ),
        child: Stack(
          children: [
            // Lock icon for locked levels
            if (!level.isUnlocked)
              Center(
                child: Icon(Icons.lock, size: 40, color: Colors.grey[600]),
              ),

            // Level info for unlocked levels
            if (level.isUnlocked) ...[
              // Loading indicator
              if (_isNavigating)
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                ),

              // Level number
              Positioned(
                top: 8,
                left: 8,
                child: Text(
                  '${level.levelIndex + 1}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),

              // Stars
              if (level.stars > 0)
                Positioned(
                  bottom: 8,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (index) {
                      return Icon(
                        index < level.stars ? Icons.star : Icons.star_border,
                        size: 16,
                        color: Colors.yellow,
                      );
                    }),
                  ),
                ),

              // Best time
              if (level.bestTime != null)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '${level.bestTime!.toStringAsFixed(1)}s',
                      style: const TextStyle(fontSize: 10, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

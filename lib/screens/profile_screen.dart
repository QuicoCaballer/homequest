import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_providers.dart';
import '../services/gamification_service.dart';

/// Pantalla de perfil del usuario que muestra:
/// - Nivel y progreso
/// - Puntos totales
/// - Racha de días
/// - Badges desbloqueados
/// - Misiones diarias
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Obtener datos del estado global
    final progress = ref.watch(userProgressProvider);
    final stats = ref.watch(statsProvider);
    final missions = GamificationService.getDailyMissionsStatus();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ==========================================
          // SECCIÓN 1: Card de Nivel y Progreso
          // ==========================================
          _LevelCard(progress: progress, stats: stats),

          const SizedBox(height: 16),

          // ==========================================
          // SECCIÓN 2: Card de Racha de días
          // ==========================================
          _StreakCard(streak: progress.currentStreak),

          const SizedBox(height: 16),

          // ==========================================
          // SECCIÓN 3: Estadísticas Rápidas
          // ==========================================
          Row(
            children: [
              Expanded(
                child: _StatBox(
                  icon: Icons.hotel,
                  label: 'Habitaciones',
                  value: '${stats['totalRooms']}',
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatBox(
                  icon: Icons.inventory_2,
                  label: 'Objetos',
                  value: '${stats['totalItems']}',
                  color: Colors.orange,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // ==========================================
          // SECCIÓN 4: Badges/Logros Desbloqueados
          // ==========================================
          Text(
            '🏆 Logros Desbloqueados (${progress.unlockedBadges.length}/${GamificationService.badges.length})',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          _BadgesGrid(unlockedBadges: progress.unlockedBadges),

          const SizedBox(height: 24),

          // ==========================================
          // SECCIÓN 5: Misiones Diarias
          // ==========================================
          Text(
            '📋 Misiones del Día',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          
          // Mostrar todas las misiones con su estado
          ...missions.entries.map((entry) {
            final mission = entry.value;
            return _MissionCard(
              title: mission['title'],
              description: mission['description'],
              points: mission['points'],
              completed: mission['completed'],
              icon: mission['icon'],
            );
          }).toList(),
        ],
      ),
    );
  }
}

// ==========================================
// WIDGET: Card de Nivel con barra de progreso
// ==========================================
class _LevelCard extends StatelessWidget {
  final dynamic progress;
  final Map<String, dynamic> stats;

  const _LevelCard({
    required this.progress,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Título con emoji
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  '⭐',
                  style: TextStyle(fontSize: 32),
                ),
                const SizedBox(width: 8),
                Text(
                  stats['levelName'],
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Nivel actual
            Text(
              'Nivel ${stats['currentLevel']}',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[700],
              ),
            ),

            const SizedBox(height: 16),

            // Puntos totales
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '💎 ${stats['totalPoints']} puntos',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Barra de progreso al siguiente nivel
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Progreso al nivel ${stats['currentLevel'] + 1}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    Text(
                      '${(stats['levelProgress'] * 100).toInt()}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Barra de progreso visual
                LinearProgressIndicator(
                  value: stats['levelProgress'],
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// WIDGET: Card de Racha de días consecutivos
// ==========================================
class _StreakCard extends StatelessWidget {
  final int streak;

  const _StreakCard({required this.streak});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      color: streak > 0 ? Colors.orange[50] : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Icono de fuego
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: streak > 0 ? Colors.orange : Colors.grey[300],
                shape: BoxShape.circle,
              ),
              child: Text(
                '🔥',
                style: TextStyle(
                  fontSize: 28,
                  color: streak > 0 ? Colors.white : Colors.grey[600],
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Información de la racha
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    streak > 0 ? 'Racha Activa' : 'Sin Racha',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    streak > 0
                        ? '$streak ${streak == 1 ? "día" : "días"} consecutivos completando misiones'
                        : 'Completa todas las misiones diarias para iniciar una racha',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),

            // Número grande de la racha
            if (streak > 0)
              Text(
                '$streak',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange[700],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// WIDGET: Caja de estadística individual
// ==========================================
class _StatBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatBox({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// WIDGET: Grid de Badges/Logros
// ==========================================
class _BadgesGrid extends StatelessWidget {
  final List<String> unlockedBadges;

  const _BadgesGrid({required this.unlockedBadges});

  @override
  Widget build(BuildContext context) {
    // Obtener todos los badges disponibles
    final allBadges = GamificationService.badges;

    return GridView.builder(
      shrinkWrap: true, // No expandirse infinitamente
      physics: const NeverScrollableScrollPhysics(), // No hacer scroll independiente
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3, // 3 columnas
        childAspectRatio: 0.85,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: allBadges.length,
      itemBuilder: (context, index) {
        final badgeKey = allBadges.keys.elementAt(index);
        final badge = allBadges[badgeKey]!;
        final isUnlocked = unlockedBadges.contains(badgeKey);

        return Card(
          elevation: isUnlocked ? 2 : 0,
          color: isUnlocked ? null : Colors.grey[200],
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Emoji del badge
                Text(
                  badge['icon'],
                  style: TextStyle(
                    fontSize: 32,
                    // Si no está desbloqueado, mostrarlo en gris
                    color: isUnlocked ? null : Colors.grey[400],
                  ),
                ),
                const SizedBox(height: 4),
                // Nombre del badge
                Text(
                  badge['name'],
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isUnlocked ? null : Colors.grey[500],
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                // Descripción
                Text(
                  badge['description'],
                  style: TextStyle(
                    fontSize: 9,
                    color: isUnlocked ? Colors.grey[600] : Colors.grey[400],
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ==========================================
// WIDGET: Card de Misión Diaria
// ==========================================
class _MissionCard extends StatelessWidget {
  final String title;
  final String description;
  final int points;
  final bool completed;
  final String icon;

  const _MissionCard({
    required this.title,
    required this.description,
    required this.points,
    required this.completed,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 8),
      // Cambiar color si está completada
      color: completed ? Colors.green[50] : null,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Checkbox o icono de completado
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: completed
                    ? Colors.green
                    : Theme.of(context).colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: completed
                    ? const Icon(Icons.check, color: Colors.white)
                    : Text(
                        icon,
                        style: const TextStyle(fontSize: 20),
                      ),
              ),
            ),
            const SizedBox(width: 12),

            // Información de la misión
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      // Tachar texto si está completada
                      decoration: completed
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  // Mostrar nota sobre rachas
                  if (completed)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '✓ Completa todas para mantener tu racha',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.green[700],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/cefr_content_repository.dart';
import '../../models/content/content_models.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common_widgets.dart';
import '../lessons/lessons_screen.dart';

class LevelsScreen extends StatefulWidget {
  const LevelsScreen({this.repository, super.key});

  final CefrContentRepository? repository;

  @override
  State<LevelsScreen> createState() => _LevelsScreenState();
}

class _LevelsScreenState extends State<LevelsScreen> {
  late Future<List<CourseLevel>> _levels;

  @override
  void initState() {
    super.initState();
    _levels = _loadLevels();
  }

  Future<List<CourseLevel>> _loadLevels() =>
      (widget.repository ?? CefrContentRepository()).loadLevels();

  void _retry() {
    setState(() {
      _levels = _loadLevels();
    });
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: FutureBuilder<List<CourseLevel>>(
      future: _levels,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          debugPrint('LevelsScreen error: ${snapshot.error}');
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Heerarka CEFR lama furin. Hubi app-ka kadibna mar kale isku day.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, height: 1.5),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _retry,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Mar kale isku day'),
                  ),
                ],
              ),
            ),
          );
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const EmptyState(
            icon: Icons.upcoming_outlined,
            message: 'Weli wax heer CEFR ah lama diyaarin.',
          );
        }
        return _LevelsList(levels: snapshot.data!);
      },
    ),
  );
}

class _LevelsList extends StatelessWidget {
  const _LevelsList({required this.levels});
  final List<CourseLevel> levels;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppProvider>();
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          'Heerarka CEFR',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        const Text(
          'V1 wuxuu ka kooban yahay A1 iyo A2. Heerarka B iyo C waxay furmi doonaan V2.',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 14),
        ...levels.map((level) {
          final isFutureVersion =
              level.id.startsWith('B') || level.id.startsWith('C');
          final unlocked = !isFutureVersion && state.isLevelUnlocked(level.id);
          final levelCompleted = state.courseProgress.hasPassedFinalExam(
            level.id,
          );
          final progress = levelCompleted
              ? 1.0
              : level.id == 'A1'
              ? (state.courseProgress.completedLessonIds.length / 120).clamp(
                  0.0,
                  1.0,
                )
              : 0.0;
          return AppCard(
            onTap: unlocked
                ? () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LessonsScreen(
                          showBack: true,
                          level: level.id == 'A1' ? null : level,
                        ),
                      ),
                    );
                  }
                : () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isFutureVersion
                            ? '${level.id} waa xiran yahay. Waxaa la fasixi doonaa marka Ifiye English V2 soo baxo.'
                            : 'Marka hore gudub ${level.requiredPreviousLevelId}.',
                      ),
                    ),
                  ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 27,
                  backgroundColor: unlocked
                      ? Theme.of(context).colorScheme.primaryContainer
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: Text(
                    level.id,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        level.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        level.descriptionSomali,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      if (level.id == 'A1' || level.id == 'A2') ...[
                        LinearProgressIndicator(
                          value: progress,
                          minHeight: 5,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        const SizedBox(height: 5),
                      ],
                      Text(
                        isFutureVersion
                            ? 'V2 • Xiran'
                            : '${level.unitFiles.length} units • ${unlocked ? '${(progress * 100).round()}%' : 'Xiran'}',
                        style: TextStyle(
                          color: unlocked
                              ? Theme.of(context).colorScheme.primary
                              : Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(unlocked ? Icons.chevron_right : Icons.lock_outline),
              ],
            ),
          );
        }),
      ],
    );
  }
}

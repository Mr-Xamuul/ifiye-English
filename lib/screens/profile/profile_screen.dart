import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppProvider>();
    final levelId = s.currentLevelId;
    final levelCompleted = s.courseProgress.hasPassedFinalExam(levelId);
    final completedAtLevel = s.courseProgress.completedLessonIds
        .where((id) => id.startsWith('${levelId.toLowerCase()}-'))
        .length;
    final levelBestScore = s.courseProgress.finalExamScores[levelId] ?? 0;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Center(
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 42,
                  child: Icon(Icons.person, size: 45),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Arday',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
                ),
                Text(
                  'Heerka $levelId${levelCompleted ? ' • La dhammeeyey' : ''}',
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.menu_book),
                  title: const Text('Casharro la dhammaystiray'),
                  trailing: Text('$completedAtLevel'),
                ),
                ListTile(
                  leading: const Icon(Icons.bookmark),
                  title: const Text('Waxyaabo la keydiyay'),
                  trailing: Text('${s.savedItems.length}'),
                ),
                ListTile(
                  leading: const Icon(Icons.emoji_events),
                  title: const Text('Imtixaanka ugu fiican'),
                  trailing: Text('$levelBestScore%'),
                ),
                ListTile(
                  leading: const Icon(Icons.route_outlined),
                  title: const Text('Progression-ka A1 → A2'),
                  subtitle: Text(
                    s.isLevelUnlocked('A2')
                        ? 'A2 waa furanyahay'
                        : 'Gudub A1 Final Exam si A2 u furmo',
                  ),
                  trailing: Icon(
                    s.isLevelUnlocked('A2')
                        ? Icons.lock_open_outlined
                        : Icons.lock_outline,
                  ),
                ),
              ],
            ),
          ),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.schedule),
                  title: const Text('Hadafka maalinlaha'),
                  subtitle: Text('${s.dailyGoal} daqiiqo'),
                  trailing: DropdownButton<int>(
                    value: s.dailyGoal,
                    items: [5, 10, 15, 20]
                        .map(
                          (v) => DropdownMenuItem(value: v, child: Text('$v')),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) s.updateDailyGoal(v);
                    },
                  ),
                ),
                const ListTile(
                  leading: Icon(Icons.language),
                  title: Text('Luqadda'),
                  trailing: Text('Af-Soomaali'),
                ),
              ],
            ),
          ),
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.business),
                  title: Text('About Garaad Tech'),
                  subtitle: Text(
                    'ifiye English V1 • English ku baro Af-Soomaali',
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.restart_alt, color: Colors.red),
                  title: const Text(
                    'Dib u bilow horumarka',
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () => _confirmReset(context, s),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext c, AppProvider s) async {
    final ok = await showDialog<bool>(
      context: c,
      builder: (_) => AlertDialog(
        title: const Text('Dib u bilow?'),
        content: const Text(
          'Casharrada, saved items iyo natiijooyinka imtixaanka waa la tirtirayaa.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Maya'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Haa, tirtir'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await s.resetProgress();
      if (c.mounted) {
        ScaffoldMessenger.of(c).showSnackBar(
          const SnackBar(content: Text('Horumarka dib ayaa loo bilaabay.')),
        );
      }
    }
  }
}

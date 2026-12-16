import 'profiles.dart';
import 'package:flutter/material.dart';
import 'achievement_page.dart';
import 'lesson_page.dart';
import 'design.dart';

class GradePage extends StatefulWidget {
  final String ner;
  const GradePage({super.key, required this.ner});
  @override
  State<GradePage> createState() => _GradePageState();
}

class _GradePageState extends State<GradePage> {
  int? total;
  int? lastGrade;
  @override
  void initState() {
    super.initState();
    loadStars();
  }

  // Нэг хичээлийн хамгийн сайн дүнг л авна. Давталтын одыг нэмж тоолохгүй.
  Future<void> loadStars() async {
    try {
      final rows = await studentHistory();
      final Map<int, int> best = {};
      for (final row in rows) {
        if (row['is_review'] == true) continue;
        int id = row['topic_id'];
        int stars = row['stars'];
        if (stars > (best[id] ?? 0)) best[id] = stars;
      }
      int sum = 0;
      for (int n in best.values) {
        sum += n;
      }
      if (!mounted) return;
      setState(() {
        total = sum;
        lastGrade = rows.isEmpty ? null : rows.first['topics']['grade'];
      });
    } catch (e) {
      // Түүх ирээгүй үед зохиомол оноо харуулахгүй.
      if (mounted)
        setState(() {
          total = null;
          lastGrade = null;
        });
    }
  }

  Future<void> openGrade(int grade) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => LessonPage(angi: grade)),
    );
    if (mounted) await loadStars();
  }

  @override
  Widget build(BuildContext context) {
    const sedev = [
      'Нэмэх, хасах, зүй тогтол',
      'Үржүүлэх, хуваах, нэмэх, хасах',
      'Бутархай, хэмжигдэхүүн',
      'Аравтын бутархай, тэгшитгэл',
      'Процент, арифметик дундаж',
    ];
    const temdeg = ['+', '×', '½', '=', '%'];
    const bg = [mint, cream, lilac, Color(0xFFE2F0FC), Color(0xFFFCE6EF)];
    const fg = [
      Color(0xFF006A60),
      Color(0xFF874700),
      purple,
      Color(0xFF315C83),
      Color(0xFF903956),
    ];
    return page(
      context,
      'Бяцхан математик',
      ListView(
        padding: const EdgeInsets.fromLTRB(20, 17, 20, 16),
        children: [
          Text('Ангиа сонгоорой', style: bold(30)),
          const SizedBox(height: 5),
          Text(
            '${widget.ner}, өөрийн ангийн бодлогоос эхлээрэй.',
            style: const TextStyle(fontSize: 15, color: ink),
          ),
          const SizedBox(height: 18),
          for (int i = 0; i < sedev.length; i++)
            Card(
              clipBehavior: Clip.antiAlias,
              color: Colors.white,
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: lastGrade == i + 1 ? teal : line),
              ),
              child: InkWell(
                onTap: () => openGrade(i + 1),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      box(
                        SizedBox(
                          width: 27,
                          height: 27,
                          child: Center(
                            child: Text(temdeg[i], style: bold(22, fg[i])),
                          ),
                        ),
                        color: bg[i],
                        pad: 10,
                        radius: 15,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${i + 1}-р анги', style: bold(19)),
                            const SizedBox(height: 2),
                            Text(
                              sedev[i],
                              style: const TextStyle(color: ink, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 5),
                      box(
                        Icon(Icons.chevron_right, color: fg[i], size: 18),
                        color: lastGrade == i + 1 ? teal : bg[i],
                        pad: 7,
                        radius: 10,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ink,
              padding: const EdgeInsets.all(12),
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AchievementPage(name: widget.ner),
              ),
            ),
            child: Row(
              children: [
                badge(
                  Icons.emoji_events,
                  bg: gold,
                  fg: const Color(0xFF784200),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('Миний амжилт', style: bold(17, Colors.white)),
                ),
                const Icon(Icons.arrow_forward, color: Colors.white),
              ],
            ),
          ),
        ],
      ),
      stars: total,
    );
  }
}

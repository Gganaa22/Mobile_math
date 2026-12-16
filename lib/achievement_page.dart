import 'profiles.dart';
import 'design.dart';
import 'package:flutter/material.dart';
import 'database.dart';

class AchievementPage extends StatefulWidget {
  const AchievementPage({super.key, this.name});
  final String? name;
  @override
  State<AchievementPage> createState() => _AchievementPageState();
}

class _AchievementPageState extends State<AchievementPage> {
  late Future<List<RowData>> data = studentHistory();
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<RowData>>(
      future: data,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return page(
            context,
            'Миний амжилт',
            Center(
              child: TextButton(
                onPressed: () => setState(() => data = studentHistory()),
                child: Text('${errorText(snapshot.error!)} Дахин оролдох'),
              ),
            ),
          );
        }
        if (!snapshot.hasData)
          return page(
            context,
            'Миний амжилт',
            const Center(child: CircularProgressIndicator()),
          );
        final rows = snapshot.data!;

        // Нэг хичээлийг олон удаа бодсон ч ганц удаа тоолно.
        final Map<int, int> best = {};
        final Map<int, int> done = {};
        for (final row in rows) {
          if (row['is_review'] == true) continue;
          int id = row['topic_id'];
          int grade = row['topics']['grade'];
          int stars = row['stars'];
          if (!best.containsKey(id)) done[grade] = (done[grade] ?? 0) + 1;
          if (stars > (best[id] ?? -1)) best[id] = stars;
        }
        int sum = 0;
        for (int stars in best.values) {
          sum += stars;
        }
        return page(
          context,
          'Бяцхан математик',
          ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('Миний амжилт', style: bold(31)),
              if (widget.name != null) Text(widget.name!, style: bold(16)),
              const SizedBox(height: 5),
              const Text('Хичээж сурсан бүхэн чинь энд байна.'),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  stat(
                    sum,
                    'Нийт од',
                    Icons.star,
                    cream,
                    const Color(0xFF844A00),
                  ),
                  const SizedBox(width: 10),
                  stat(
                    best.length,
                    'Дууссан хичээл',
                    Icons.book_rounded,
                    lilac,
                    purple,
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Text('Ангийн ахиц', style: bold(22)),
              for (int grade = 1; grade <= 5; grade++)
                if (done.containsKey(grade))
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: box(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text('$grade-р анги', style: bold(16)),
                              ),
                              Text('${done[grade]! * 50}%', style: bold(15)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          bar(done[grade]! / 2),
                          const SizedBox(height: 6),
                          Text(
                            '2 хичээлээс ${done[grade]} дууссан',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
              const SizedBox(height: 22),
              Text('Дасгалын түүх', style: bold(22)),
              if (rows.isEmpty) const Text('Одоогоор дасгал ажиллаагүй байна.'),
              for (final row in rows) attemptCard(row),
            ],
          ),
        );
      },
    );
  }

  Widget stat(int count, String label, IconData icon, Color bg, Color fg) {
    return Expanded(
      child: box(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text('$count', style: bold(30, fg))),
                badge(icon, bg: Colors.white, fg: fg),
              ],
            ),
            const SizedBox(height: 10),
            Text(label, style: bold(14, fg)),
          ],
        ),
        color: bg,
      ),
    );
  }

  Widget attemptCard(RowData row) {
    int maxScore = row['total_questions'] * 10;
    int score = row['score'];
    bool review = row['is_review'];
    String date = DateTime.parse(
      row['completed_at'],
    ).toLocal().toString().split(' ').first;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: box(
        Column(
          children: [
            Row(
              children: [
                badge(
                  review ? Icons.refresh : Icons.calculate_outlined,
                  bg: review ? lilac : mint,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(row['topics']['title'], style: bold(15)),
                      Text(
                        '${row["topics"]["grade"]}-р анги · $date${review ? " · Давталт" : ""}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                box(
                  Text('$score/$maxScore', style: bold(13)),
                  color: mint,
                  pad: 7,
                  radius: 10,
                ),
              ],
            ),
            const SizedBox(height: 10),
            bar(score / maxScore, height: 5),
          ],
        ),
        pad: 12,
      ),
    );
  }
}

import 'profiles.dart';
import 'design.dart';
import 'package:flutter/material.dart';
import 'database.dart';
import 'exercise_page.dart';

class LessonPage extends StatefulWidget {
  final int angi;
  const LessonPage({super.key, required this.angi});
  @override
  State<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends State<LessonPage> {
  List<RowData> lessons = [];
  final Map<int, int> scores = {};
  final Map<int, int> bestStars = {};
  bool busy = true;
  String? error;

  @override
  void initState() {
    super.initState();
    load();
  }

  int byId(RowData a, RowData b) {
    int first = a['id'];
    int second = b['id'];
    return first.compareTo(second);
  }

  Future<void> load() async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      lessons = List.of(await topics(widget.angi));
      lessons.sort(byId);
      final rows = await studentHistory();
      scores.clear();
      bestStars.clear();
      // Үндсэн дасгал бүрийн хамгийн сайн оноог харуулна.
      for (final row in rows) {
        if (row['is_review'] == true) continue;
        int id = row['topic_id'];
        int score = row['score'];
        if (score > (scores[id] ?? -1)) {
          scores[id] = score;
          bestStars[id] = row['stars'];
        }
      }
      if (lessons.isEmpty) error = 'Энэ ангийн сэдэв олдсонгүй.';
    } catch (e) {
      error = errorText(e);
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> start(RowData lesson) async {
    setState(() => busy = true);
    try {
      // SQL save_attempt бодлогуудыг ID өсөх дарааллаар шалгадаг.
      final items = List<RowData>.of(await questions(lesson['id']));
      items.sort(byId);
      if (!mounted) return;
      if (items.isEmpty) {
        setState(() {
          busy = false;
          error = 'Бодлого олдсонгүй.';
        });
        return;
      }
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ExercisePage(lesson: lesson, items: items),
        ),
      );
      if (mounted) await load();
    } catch (e) {
      if (mounted)
        setState(() {
          busy = false;
          error = errorText(e);
        });
    }
  }

  Widget lessonCard(RowData lesson) {
    int id = lesson['id'];
    bool first = id.isOdd;
    const hints = {
      11: 'Нэмэх, хасах дасгал',
      12: 'Дараагийн тоог олоорой',
      21: 'Зуут, аравт, нэгжээ ялгаарай',
      22: 'Хүрдээ давтаарай',
      31: 'Хүртвэрүүдийг нэмэх, хасах',
      32: 'Хэмжээг өөр нэгжээр бичээрэй',
      41: 'Аравтын цэгийг тааруулаарай',
      42: 'Үл мэдэгдэх тоог олоорой',
      51: 'Тооны хэсгийг олоорой',
      52: 'Нийлбэрийг тоонд нь хуваагаарай',
    };
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: box(
        Column(
          children: [
            Row(
              children: [
                badge(
                  first ? Icons.calculate_outlined : Icons.grid_view_rounded,
                  bg: first ? mint : lilac,
                  fg: first ? ink : purple,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(lesson['title'], style: bold(16)),
                      Text(
                        hints[id] ?? '',
                        style: const TextStyle(fontSize: 13, color: ink),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 14,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    starsRow(bestStars[id] ?? 0),
                    const SizedBox(width: 6),
                    Text('${scores[id] ?? 0}/50', style: bold(14)),
                  ],
                ),
                FilledButton.icon(
                  onPressed: () => start(lesson),
                  style: FilledButton.styleFrom(
                    backgroundColor: teal,
                    foregroundColor: ink,
                    minimumSize: const Size(114, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  icon: const Icon(Icons.play_arrow, size: 17),
                  label: Text(
                    scores.containsKey(id) ? 'Дахин бодох' : 'Эхлэх',
                    style: bold(14),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int done = lessons.where((l) => scores.containsKey(l['id'])).length;
    double progress = lessons.isEmpty ? 0.0 : done / lessons.length;
    int total = 0;
    for (int n in bestStars.values) {
      total += n;
    }
    return page(
      context,
      'Хичээл сонгох',
      ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('${widget.angi}-р анги', style: bold(32)),
          const SizedBox(height: 14),
          if (busy)
            const LinearProgressIndicator()
          else if (error != null) ...[
            Text(error!),
            TextButton(onPressed: load, child: const Text('Дахин оролдох')),
          ] else ...[
            box(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      badge(Icons.bar_chart),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Миний ахиц', style: bold(16, Colors.white)),
                            Text(
                              '${lessons.length} хичээлээс $done дууссан',
                              style: const TextStyle(color: mint, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${(progress * 100).round()}%',
                        style: bold(21, Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  bar(progress, track: const Color(0xFF41655F)),
                  const SizedBox(height: 10),
                  const Text(
                    'Хичээл бүрд од цуглуулаарай.',
                    style: TextStyle(color: mint, fontSize: 13),
                  ),
                ],
              ),
              color: ink,
              pad: 17,
              radius: 22,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: Text('Хичээлүүд', style: bold(22))),
                Text('${lessons.length} хичээл', style: bold(13)),
              ],
            ),
            for (final lesson in lessons) lessonCard(lesson),
            const SizedBox(height: 14),
            box(
              Row(
                children: [
                  badge(Icons.star, bg: gold),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Бодлогоо бодоод улам олон од аваарай!',
                      style: bold(13, const Color(0xFF734100)),
                    ),
                  ),
                ],
              ),
              color: cream,
              pad: 10,
            ),
          ],
        ],
      ),
      stars: busy ? null : total,
    );
  }
}

import 'package:flutter/material.dart';
import 'database.dart';
import 'design.dart';

class ResultView extends StatelessWidget {
  final RowData result;
  final void Function(bool) restart;
  const ResultView({super.key, required this.result, required this.restart});

  // Цомын чимэглэлийг нэмэлт зураггүйгээр зурна.
  Widget trophy() {
    return box(
      SizedBox(
        height: 174,
        child: Stack(
          alignment: Alignment.center,
          children: [
            for (int i = 0; i < 13; i++)
              Positioned(
                left: 12 + i * 21.0,
                top: 4,
                bottom: 4,
                child: Container(width: 1, color: const Color(0x28CB8A28)),
              ),
            for (int i = 0; i < 8; i++)
              Positioned(
                top: 12 + i * 21.0,
                left: 6,
                right: 6,
                child: Container(height: 1, color: const Color(0x28CB8A28)),
              ),
            const CircleAvatar(radius: 70, backgroundColor: Color(0xFFFFE3AF)),
            const Icon(
              Icons.emoji_events_rounded,
              size: 148,
              color: Color(0xFFE59322),
            ),
            const Positioned(
              top: 44,
              child: Icon(Icons.star_rounded, size: 48, color: Colors.white),
            ),
            const Positioned(
              top: 20,
              left: 25,
              child: Icon(Icons.star_rounded, size: 30, color: gold),
            ),
            const Positioned(
              top: 16,
              right: 26,
              child: Icon(Icons.star_rounded, size: 38, color: gold),
            ),
            const Positioned(
              bottom: 36,
              right: 36,
              child: Icon(Icons.auto_awesome, color: teal),
            ),
            const Positioned(
              bottom: 48,
              left: 28,
              child: Icon(Icons.add, color: teal),
            ),
          ],
        ),
      ),
      color: cream,
      radius: 24,
    );
  }

  @override
  Widget build(BuildContext context) {
    final int total = result['total_questions'];
    final int correct = result['correct_count'];
    final int stars = result['stars'];
    return page(
      context,
      'Үр дүн',
      ListView(
        padding: const EdgeInsets.all(22),
        children: [
          trophy(),
          const SizedBox(height: 20),
          Text('Сайн байна!', style: bold(34), textAlign: TextAlign.center),
          const Text(
            'Дасгалаа амжилттай дуусгалаа.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Center(child: starsRow(stars, size: 32)),
          const SizedBox(height: 14),
          box(
            Row(
              children: [
                badge(Icons.star, bg: cream, fg: const Color(0xFF884F00)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${result["score"]}/${total * 10} оноо',
                          style: bold(23),
                        ),
                      ),
                      const Text('Авсан оноо', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                Container(
                  height: 44,
                  width: 1,
                  color: line,
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$total бодлогоос',
                        style: const TextStyle(fontSize: 13),
                      ),
                      Text(
                        '$correct зөв',
                        style: bold(20, const Color(0xFF006A60)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            pad: 17,
          ),
          const SizedBox(height: 18),
          if (correct < total) ...[
            action(
              'Алдсан бодлогоо давтах',
              Icons.arrow_forward,
              () => restart(true),
            ),
            const SizedBox(height: 10),
          ],
          action(
            'Дахин ажиллах',
            Icons.refresh,
            () => restart(false),
            bg: Colors.white,
          ),
          const SizedBox(height: 10),
          action(
            'Нүүр хуудас',
            Icons.home_rounded,
            () => Navigator.popUntil(context, (r) => r.isFirst),
            bg: mint,
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Хичээл сонгох'),
          ),
        ],
      ),
    );
  }
}

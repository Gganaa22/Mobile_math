import 'profiles.dart';
import 'design.dart';
import 'package:flutter/material.dart';
import 'database.dart';
import 'result_view.dart';

class ExercisePage extends StatefulWidget {
  final RowData lesson;
  final List<RowData> items;
  const ExercisePage({super.key, required this.lesson, required this.items});
  @override
  State<ExercisePage> createState() => _ExercisePageState();
}

class _ExercisePageState extends State<ExercisePage> {
  late List<RowData> items;
  int index = 0;
  int? selected;
  bool checked = false;
  bool saving = false;
  List<int> choices = [];
  List<RowData> wrong = [];
  String? previous;
  RowData? result;
  String? error;
  String? savedId;

  @override
  void initState() {
    super.initState();
    items = widget.items;
  }

  void check() {
    if (selected == null || checked) return;
    setState(() {
      checked = true;
      choices.add(selected!);
      if (selected != items[index]['correct_index']) wrong.add(items[index]);
    });
  }

  Future<void> next() async {
    if (!checked || saving) return;
    if (index < items.length - 1) {
      setState(() {
        index++;
        selected = null;
        checked = false;
      });
      return;
    }
    // Сүүлийн бодлого дуусмагц дүнг нэг удаа хадгална.
    setState(() {
      saving = true;
      error = null;
    });
    try {
      savedId ??= await saveStudentAttempt(
        widget.lesson['id'],
        choices,
        previous,
      );
      result = await db.from('attempts').select().eq('id', savedId!).single();
    } catch (e) {
      error = errorText(e);
    }
    if (mounted) setState(() => saving = false);
  }

  void restart(bool review) {
    setState(() {
      previous = review ? savedId : null;
      items = review ? wrong : widget.items;
      wrong = [];
      choices = [];
      savedId = null;
      result = null;
      index = 0;
      selected = null;
      checked = false;
    });
  }

  static const pink = Color(0xFFFCE6ED);
  Widget answer(int i) {
    final q = items[index];
    Color color = Colors.white;
    Color edge = line;
    String mark = '';
    if (i == selected) {
      color = mint;
      edge = teal;
    }
    if (checked && i == q['correct_index']) {
      color = mint;
      edge = teal;
      mark = '✓ ';
    } else if (checked && i == selected) {
      color = pink;
      edge = const Color(0xFFC05268);
      mark = '✕ ';
    }
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.all(10),
            minimumSize: const Size(0, 60),
            foregroundColor: ink,
            side: BorderSide(color: edge, width: 2),
            backgroundColor: color,
            disabledBackgroundColor: color,
            disabledForegroundColor: const Color(0xFF123B35),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          onPressed: checked ? null : () => setState(() => selected = i),
          child: Text(
            '$mark${q["options"][i]}',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (result != null) {
      return ResultView(result: result!, restart: restart);
    }
    final q = items[index];
    bool correct = selected == q['correct_index'];
    Color feedback = checked && !correct
        ? const Color(0xFF852944)
        : const Color(0xFF00665D);
    bool last = index == items.length - 1;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, value) async {
        if (didPop || saving) return;
        final leave = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('Дасгалаас гарах уу?'),
            content: const Text('Дуусаагүй дасгалын оноо хадгалагдахгүй.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: const Text('Үргэлжлүүлэх'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(c, true),
                child: const Text('Гарах'),
              ),
            ],
          ),
        );
        if (context.mounted && leave == true) Navigator.pop(context);
      },
      child: page(
        context,
        previous == null ? 'Дасгал' : 'Алдсан бодлого',
        // Богино цонхонд хоёр товчийг хамт гүйлгэнэ. Ердийн үед доор тогтмол байна.
        LayoutBuilder(
          builder: (context, space) {
            bool small =
                space.maxHeight < 380 ||
                MediaQuery.textScalerOf(context).scale(16) > 25;
            final buttons = Padding(
              padding: const EdgeInsets.fromLTRB(18, 5, 18, 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  action(
                    'Шалгах',
                    Icons.check,
                    checked || selected == null ? null : check,
                  ),
                  const SizedBox(height: 10),
                  action(
                    saving
                        ? 'Хадгалж байна…'
                        : last
                        ? 'Үр дүн харах'
                        : 'Дараагийнх',
                    Icons.arrow_forward,
                    !checked || saving ? null : next,
                  ),
                ],
              ),
            );
            final content = Padding(
              padding: const EdgeInsets.fromLTRB(18, 9, 18, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text('Бодлогын явц', style: bold(15))),
                      Text('${index + 1}/${items.length}', style: bold(15)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (int i = 0; i < items.length; i++)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: bar(i <= index ? 1 : 0),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  box(
                    Column(
                      children: [
                        box(
                          Text(
                            widget.lesson['title'],
                            textAlign: TextAlign.center,
                            style: bold(13, mint),
                          ),
                          color: const Color(0xFF29534C),
                          pad: 8,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          q['question'],
                          textAlign: TextAlign.center,
                          style: bold(
                            q['question'].length > 16
                                ? 25
                                : q['question'].length > 10
                                ? 32
                                : 44,
                            Colors.white,
                          ),
                        ),
                      ],
                    ),
                    color: ink,
                    pad: 16,
                    radius: 23,
                  ),
                  const SizedBox(height: 11),
                  Text('Зөв хариуг сонгоорой', style: bold(15)),
                  const SizedBox(height: 4),
                  Row(children: [answer(0), answer(1)]),
                  Row(children: [answer(2), answer(3)]),
                  const SizedBox(height: 8),
                  box(
                    Row(
                      children: [
                        Icon(
                          !checked
                              ? Icons.info_outline
                              : correct
                              ? Icons.check
                              : Icons.close,
                          size: 19,
                          color: feedback,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            !checked
                                ? (selected == null
                                      ? 'Хариултаа сонгоорой'
                                      : 'Хариултаа шалгаарай')
                                : correct
                                ? 'Зөв байна!'
                                : 'Энэ удаа буруу байна',
                            style: bold(14, feedback),
                          ),
                        ),
                      ],
                    ),
                    color: checked && !correct ? pink : mint,
                    pad: 8,
                    radius: 13,
                  ),
                  const SizedBox(height: 9),
                  box(
                    Row(
                      children: [
                        badge(Icons.lightbulb_outline, bg: gold),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Тайлбар',
                                style: bold(14, const Color(0xFF784700)),
                              ),
                              Text(
                                checked
                                    ? q['explanation']
                                    : 'Шалгасны дараа бодолтын тайлбарыг харна.',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF704000),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    color: cream,
                    pad: 10,
                  ),
                  if (error != null)
                    Text(error!, style: const TextStyle(color: Colors.red)),
                ],
              ),
            );
            if (small) return ListView(children: [content, buttons]);
            return Column(
              children: [
                Expanded(child: SingleChildScrollView(child: content)),
                buttons,
              ],
            );
          },
        ),
      ),
    );
  }
}

import 'profiles.dart';
import 'package:flutter/material.dart';
import 'database.dart';
import 'design.dart';
import 'grade_page.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});
  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  final name = TextEditingController();
  List<RowData> students = [];
  final Map<String, int> grades = {};
  String? message;
  bool busy = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> loadProfile() async {
    try {
      students = await profiles();
      grades.clear();
      if (students.isNotEmpty) {
        // Нүүрний карт бүрд тухайн хүүхдийн сүүлд дуусгасан ангийг харуулна.
        final rows = await db
            .from('attempts')
            .select('student_id,topics(grade)')
            .order('completed_at', ascending: false);
        for (final row in rows) {
          grades[row['student_id']] ??= row['topics']['grade'];
        }
      }
    } catch (e) {
      message = errorText(e);
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> ehleh(String input) async {
    if (busy) return;
    final value = input.trim();
    if (value.isEmpty) {
      setState(() => message = 'Нэрээ оруулна уу');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      message = null;
    });
    try {
      final student = await openStudent(value);
      if (!mounted) return;
      selectedStudent = student['id'];
      name.clear();
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => GradePage(ner: student['nickname']),
        ),
      );
      selectedStudent = null;
      if (mounted) await loadProfile();
    } catch (e) {
      message = errorText(e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: line),
    );
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: 390,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(23, 20, 23, 26),
              children: [
                Row(
                  children: [
                    box(
                      const Icon(Icons.add, color: ink, size: 22),
                      color: teal,
                      pad: 7,
                      radius: 12,
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text('Бяцхан математик', style: bold(20))),
                  ],
                ),
                const SizedBox(height: 13),
                illustration(),
                const SizedBox(height: 16),
                Text(
                  'Сайн байна уу?',
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 34,
                    letterSpacing: -1,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Хамтдаа тоо бодож сурцгаая!',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF526C65),
                  ),
                ),
                const SizedBox(height: 21),
                Text('Чамайг хэн гэдэг вэ?', style: bold(14)),
                const SizedBox(height: 9),
                // Хуучин профайл байгаа ч талбар үргэлж харагдана.
                TextField(
                  controller: name,
                  enabled: !busy,
                  maxLength: 40,
                  textInputAction: TextInputAction.done,
                  onSubmitted: ehleh,
                  onChanged: (_) {
                    if (message != null) setState(() => message = null);
                  },
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: 'Нэрээ оруулна уу',
                    hintStyle: const TextStyle(
                      color: Color(0xFF526C65),
                      fontSize: 15,
                    ),
                    prefixIcon: const Icon(
                      Icons.person,
                      size: 20,
                      color: Color(0xFF526C65),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: border,
                    enabledBorder: border,
                    disabledBorder: border,
                    focusedBorder: border.copyWith(
                      borderSide: const BorderSide(color: teal, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                action(
                  busy ? 'Түр хүлээнэ үү…' : 'Эхлэх',
                  Icons.arrow_forward,
                  busy ? null : () => ehleh(name.text),
                ),
                // Figma дээрх улаан тайлбарыг зөвхөн алдаа гарвал үзүүлнэ.
                Padding(
                  padding: const EdgeInsets.only(top: 5, bottom: 15),
                  child: Text(
                    message ?? '',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFFAD354C),
                    ),
                  ),
                ),
                if (students.isNotEmpty) ...[
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          'Өмнө нь тоглож байсан уу?',
                          style: bold(14, const Color(0xFF526C65)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(child: Divider(color: line)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  for (final student in students)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Material(
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: const BorderSide(color: line),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: busy ? null : () => ehleh(student['nickname']),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                badge(Icons.school, bg: lilac, fg: purple),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        student['nickname'],
                                        style: bold(16),
                                      ),
                                      Text(
                                        grades[student['id']] == null
                                            ? 'Үргэлжлүүлэх'
                                            : '${grades[student["id"]]}-р анги',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFF526C65),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right,
                                  color: Color(0xFF006A60),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Доорх хэсэг зөвхөн нүүрний чимэглэл. Зураг татах шаардлагагүй.
  Widget illustration() {
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: AspectRatio(
          aspectRatio: 340 / 230,
          child: FittedBox(
            fit: BoxFit.contain,
            child: Container(
              width: 340,
              height: 230,
              color: const Color(0xFFD9F5EB),
              child: Stack(
                children: [
                  for (int i = 1; i < 15; i++)
                    Positioned(
                      left: i * 24.0,
                      top: 0,
                      bottom: 0,
                      child: Container(
                        width: 0.8,
                        color: const Color(0x10009077),
                      ),
                    ),
                  for (int i = 1; i < 10; i++)
                    Positioned(
                      top: i * 23.0,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 0.8,
                        color: const Color(0x10009077),
                      ),
                    ),
                  Positioned(
                    left: 37,
                    top: 184,
                    child: Container(
                      width: 268,
                      height: 26,
                      decoration: const BoxDecoration(
                        shape: BoxShape.rectangle,
                        color: Color(0xFFB8E7D9),
                        borderRadius: BorderRadius.all(
                          Radius.elliptical(134, 13),
                        ),
                      ),
                    ),
                  ),
                  sparkle(24, 18, 23, const Color(0xFFAFA0DA)),
                  sparkle(151, 16, 19, gold),
                  sparkle(268, 18, 23, const Color(0xFFAFA0DA)),
                  sparkle(307, 160, 18, gold),
                  const Positioned(
                    left: 24,
                    top: 168,
                    child: CircleAvatar(
                      radius: 3,
                      backgroundColor: Color(0xFFAFA0DA),
                    ),
                  ),
                  const Positioned(
                    left: 301,
                    top: 55,
                    child: CircleAvatar(radius: 3, backgroundColor: gold),
                  ),
                  arm(17, 114),
                  arm(283, 100, flip: true),
                  character(43, 50, -0.17, teal, false),
                  arm(150, 114),
                  character(174, 64, 0.19, gold, true),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget sparkle(double x, double y, double size, Color color) {
    return Positioned(
      left: x,
      top: y,
      child: Text(
        '✦',
        style: TextStyle(fontSize: size, color: color),
      ),
    );
  }

  Widget arm(double x, double y, {bool flip = false}) {
    return Positioned(
      left: x,
      top: y,
      child: Transform.flip(
        flipX: flip,
        child: ClipRect(
          child: Align(
            alignment: Alignment.bottomLeft,
            heightFactor: 0.5,
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                border: Border.all(width: 11, color: const Color(0xFFFFFDF3)),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget character(
    double x,
    double y,
    double angle,
    Color color,
    bool multiply,
  ) {
    return Positioned(
      left: x,
      top: y,
      child: Transform.rotate(
        angle: angle,
        child: Container(
          width: 126,
          height: 140,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Column(
            children: [
              const SizedBox(height: 17),
              Transform.rotate(
                angle: multiply ? 0.785 : 0,
                child: Stack(
                  alignment: Alignment.center,
                  children: [stroke(54, 13), stroke(13, 54)],
                ),
              ),
              const SizedBox(height: 17),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircleAvatar(radius: 3.2, backgroundColor: ink),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(6, 10, 6, 0),
                    child: ClipRect(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        heightFactor: 0.5,
                        child: Container(
                          width: 15,
                          height: 15,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: ink, width: 2.5),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const CircleAvatar(radius: 3.2, backgroundColor: ink),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget stroke(double w, double h) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF3),
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}

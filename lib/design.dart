import 'package:flutter/material.dart';

// Дөрвөн дэлгэцэд нийтлэг өнгө, товч, карт.
const ink = Color(0xFF123B35);
const teal = Color(0xFF00B4A0);
const mint = Color(0xFFDEF6EF);
const line = Color(0xFFD8E9E3);
const cream = Color(0xFFFFF0D8);
const gold = Color(0xFFFFAD42);
const purple = Color(0xFF614396);
const lilac = Color(0xFFEDE7FC);

TextStyle bold(double size, [Color color = ink]) =>
    TextStyle(fontSize: size, fontWeight: FontWeight.w800, color: color);

Widget box(
  Widget child, {
  Color color = Colors.white,
  double pad = 14,
  double radius = 18,
}) {
  return Container(
    padding: EdgeInsets.all(pad),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: color == Colors.white ? Border.all(color: line) : null,
    ),
    child: child,
  );
}

Widget bar(double value, {Color track = line, double height = 8}) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(10),
    child: LinearProgressIndicator(
      value: value,
      minHeight: height,
      color: teal,
      backgroundColor: track,
    ),
  );
}

Widget badge(IconData icon, {Color bg = mint, Color fg = ink}) =>
    box(Icon(icon, color: fg, size: 21), color: bg, pad: 10, radius: 13);

Widget starsRow(int stars, {double size = 18}) => Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    for (int i = 0; i < 3; i++)
      Icon(Icons.star_rounded, size: size, color: i < stars ? gold : line),
  ],
);

Widget action(
  String label,
  IconData icon,
  VoidCallback? press, {
  Color bg = teal,
}) {
  return FilledButton(
    onPressed: press,
    style: FilledButton.styleFrom(
      backgroundColor: bg,
      foregroundColor: ink,
      disabledBackgroundColor: const Color(0xFFE5F1ED),
      disabledForegroundColor: const Color(0xFF567169),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      side: bg == Colors.white
          ? const BorderSide(color: line)
          : BorderSide.none,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 8),
        Icon(icon, size: 19),
      ],
    ),
  );
}

// Гар утас болон Chrome дээр адилхан өргөнтэй харагдах хүрээ.
Widget page(BuildContext context, String title, Widget body, {int? stars}) {
  return Scaffold(
    body: SafeArea(
      child: Center(
        child: SizedBox(
          width: 390,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Буцах',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(Icons.arrow_back, color: ink, size: 21),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(title, style: bold(17))),
                    if (stars != null)
                      box(
                        Text('★  $stars', style: bold(14)),
                        color: mint,
                        pad: 8,
                      ),
                  ],
                ),
              ),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'database.dart';
import 'welcome_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!projectUrl.startsWith('https://') || !publishableKey.startsWith('sb_publishable_')) {
    runApp(const MaterialApp(home: Scaffold(body: Center(child: Text(
      'lib/database.dart дотор Project URL болон Publishable key оруулна уу.')))));
    return;
  }
  await Supabase.initialize(url: projectUrl, publishableKey: publishableKey);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Бяцхан математик',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF0FAF6),
        colorSchemeSeed: const Color(0xFF00B4A0),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFF0FAF6)),
        filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
          minimumSize: const Size(100, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        )),
      ),
      home: const WelcomePage(),
    );
  }
}

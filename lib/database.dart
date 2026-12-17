import 'package:supabase_flutter/supabase_flutter.dart';


const projectUrl = 'https://syhebvgeeeuceasrrsvn.supabase.co';
const publishableKey = 'sb_publishable_oJb8iU45X06DM_8UGVMTkA_wbF86_Js';

final db = Supabase.instance.client;
typedef RowData = Map<String, dynamic>;

// Нэг нэвтрэлт нэг сурагчтай холбоотой. Хоч бол нууц үг биш.
Future<String?> oldName() async {
  if (db.auth.currentUser == null) return null;
  final row = await db.from('students').select('nickname').maybeSingle();
  return row?['nickname'];
}

Future<String> startStudent(String name) async {
  if (db.auth.currentUser == null) {
    await db.auth.signInAnonymously();
  }
  final old = await oldName();
  if (old != null) return old;
  await db.from('students').insert({'nickname': name});
  return name;
}

Future<List<RowData>> topics(int grade) async {
  return await db.from('topics').select().eq('grade', grade).order('id');
}

Future<List<RowData>> history() async {
  // RLS зөвхөн нэвтэрсэн сурагчийн мөрүүдийг буцаана.
  return await db.from('attempts').select('*, topics(title,grade)')
      .order('completed_at', ascending: false);
}

Future<List<RowData>> questions(int topic) async {
  // SQL функц бас id өсөх дарааллаар хариултуудыг шалгана.
    return await db
      .from('questions')
      .select()
      .eq('topic_id', topic)
      .eq('is_active', true)
      .order('id');
}

// Оноог утаснаас илгээхгүй. SQL доторх save_attempt тооцно.
Future<String> saveAttempt(int topic, List<int> choices, String? previous) async {
  final id = await db.rpc('save_attempt', params: {
    'p_topic': topic,
    'p_choices': choices,
    'p_previous': previous,
  });
  return id as String;
}

String errorText(Object e) {
  if (e is AuthException) return 'Нэвтрэх үед алдаа гарлаа. ${e.message}';
  if (e is PostgrestException) return 'Өгөгдлийн сангийн алдаа. ${e.message}';
  return 'Холболт амжилтгүй. Интернет, Project URL болон түлхүүрээ шалгаарай.';
}

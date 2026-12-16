import 'database.dart';

// Нүүрнээс нэг сурагч сонгосны дараа л дасгал нээгдэнэ.
String? selectedStudent;

Future<List<RowData>> profiles() async {
  if (db.auth.currentUser == null) return [];
  return await db
      .from('students')
      .select('id,nickname')
      .order('nickname', ascending: true);
}

// Нэг нэвтрэлтэд хэд хэдэн профайл байж болно.
Future<RowData> openStudent(String name) async {
  if (db.auth.currentUser == null) {
    await db.auth.signInAnonymously();
  }
  final row = await db.rpc('open_student', params: {'p_name': name}).single();
  return Map<String, dynamic>.from(row);
}

Future<List<RowData>> studentHistory() async {
  final id = selectedStudent;
  if (id == null) return [];
  return await db
      .from('attempts')
      .select('*, topics(title,grade)')
      .eq('student_id', id)
      .order('completed_at', ascending: false);
}

Future<String> saveStudentAttempt(
  int topic,
  List<int> choices,
  String? previous,
) async {
  final id = selectedStudent;
  if (id == null) throw StateError('Профайлаа сонгоно уу');
  final result = await db.rpc(
    'save_profile_attempt',
    params: {
      'p_student': id,
      'p_topic': topic,
      'p_choices': choices,
      'p_previous': previous,
    },
  );
  return result as String;
}

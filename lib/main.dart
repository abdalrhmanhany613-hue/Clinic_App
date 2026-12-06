// عيادتي الذكية - نظام حجز المواعيد الذكي للعيادة
// متصل بقاعدة بيانات Supabase + الشات بوت الذكي + لوحة تحكم الدكتور

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseKey);
  await ClinicRepo.loadDoctors();
  runApp(const ClinicApp());
}

// ====================== أدوات التاريخ والوقت ======================
String arDate(DateTime d) {
  const wd = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد'
  ];
  const mo = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر'
  ];
  return '${wd[d.weekday - 1]} ${d.day} ${mo[d.month - 1]}';
}

String isoDate(DateTime d) {
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

String arDateFromIso(String iso) {
  final parsed = DateTime.tryParse(iso);
  return parsed == null ? iso : arDate(parsed);
}

String arDay(int plusDays) =>
    arDate(DateTime.now().add(Duration(days: plusDays)));

String isoDay(int plusDays) =>
    isoDate(DateTime.now().add(Duration(days: plusDays)));

String formatTimeAr(String time24) {
  final m = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(time24.trim());
  if (m == null) return time24;
  final h = int.parse(m.group(1)!);
  final min = m.group(2)!;
  final period = h >= 12 ? 'مساءً' : 'صباحًا';
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '${h12.toString().padLeft(2, '0')}:$min $period';
}

const Color kGreen = Color(0xFF3F7A6C);
const Color kBg = Color(0xFFF4F7F5);
const Color kBorder = Color(0xFFE1E8E4);
const Color kRed = Color(0xFFB85C54);
const Color kOrange = Color(0xFFD08A2E);

const List<String> kClinicSlots24 = [
  '10:00',
  '11:00',
  '14:00',
  '15:00',
  '16:00',
  '17:00',
  '17:30',
  '18:00',
  '18:30',
  '19:00',
  '19:30',
  '20:00',
];

// ====================== النماذج والبيانات ======================
class Doctor {
  final int id;
  final String name, spec, title, emoji, hours, slots, bio;
  final int stars, price, count;
  final double score;
  final bool today;
  const Doctor(
      this.id,
      this.name,
      this.spec,
      this.title,
      this.emoji,
      this.stars,
      this.score,
      this.count,
      this.price,
      this.today,
      this.hours,
      this.slots,
      this.bio);
}

final List<Doctor> fallbackDoctors = const [
  Doctor(
      9,
      'د. طارق منصور',
      'باطنة',
      'استشاري الأمراض الباطنية',
      '👨‍⚕️',
      5,
      4.5,
      120,
      250,
      true,
      '05:00 م - 08:00 م',
      '05:00 م، 06:00 م، 07:00 م',
      'خبرة في متابعة الحالات الباطنية والجهاز الهضمي والغدد الصماء داخل العيادة، مع اهتمام واضح بشرح خطة العلاج للمريض.'),
  Doctor(
      10,
      'د. يارا سمير',
      'أسنان',
      'أخصائية طب الأسنان',
      '👩‍⚕️',
      4,
      4.0,
      85,
      200,
      true,
      '03:00 م - 07:00 م',
      '03:00 م، 04:00 م، 06:00 م',
      'متخصصة في علاج وتجميل الأسنان داخل العيادة، مع اهتمام بتبسيط خطوات العلاج للمريض.'),
  Doctor(
      11,
      'د. حازم فؤاد',
      'عيون',
      'أخصائي طب وجراحة العيون',
      '👨‍⚕️',
      3,
      3.0,
      40,
      300,
      true,
      '04:30 م - 08:00 م',
      '04:30 م، 05:30 م، 08:00 م',
      'خبرة في فحص النظر ومتابعة أمراض العيون الشائعة داخل العيادة.'),
  Doctor(
      12,
      'د. رانيا كمال',
      'قلب',
      'استشارية أمراض القلب',
      '👩‍⚕️',
      5,
      4.8,
      150,
      350,
      true,
      '02:00 م - 07:00 م',
      '02:00 م، 05:00 م، 07:00 م',
      'متابعة حالات القلب والضغط داخل العيادة، مع شرح واضح لخطة المتابعة.'),
  Doctor(
      1,
      'د. أحمد علي',
      'قلب',
      'استشاري أمراض القلب',
      '👨‍⚕️',
      5,
      5.0,
      140,
      250,
      true,
      '02:00 م - 08:00 م',
      '02:00 م، 04:00 م، 06:00 م',
      'استشاري أمراض القلب داخل العيادة، متابعة الضغط وفحوصات القلب الدورية.'),
  Doctor(
      2,
      'د. سارة محمد',
      'قلب',
      'أخصائية أمراض القلب',
      '👩‍⚕️',
      5,
      5.0,
      95,
      250,
      true,
      '03:00 م - 08:00 م',
      '03:00 م، 05:00 م، 07:00 م',
      'أخصائية أمراض القلب داخل العيادة، متابعة الحالات القلبية والفحص الدوري.'),
  Doctor(
      3,
      'د. عمر حسن',
      'قلب',
      'أخصائي أمراض القلب',
      '👨‍⚕️',
      5,
      5.0,
      60,
      250,
      true,
      '04:00 م - 08:00 م',
      '04:00 م، 06:00 م، 08:00 م',
      'أخصائي أمراض القلب داخل العيادة، متابعة ضغط الدم وتخطيط القلب.'),
  Doctor(
      4,
      'د. نور عادل',
      'قلب',
      'أخصائية أمراض القلب',
      '👩‍⚕️',
      5,
      5.0,
      110,
      250,
      true,
      '02:00 م - 07:00 م',
      '02:00 م، 05:00 م، 07:00 م',
      'أخصائية أمراض القلب داخل العيادة، متابعة ما بعد القسطرة والفحص الدوري.'),
];

List<Doctor> doctors = [...fallbackDoctors];
final Set<int> favorites = {9, 10, 12};

class Appt {
  final int? dbId;
  final String code;
  final Doctor doc;
  String dateIso, time24, pay, statusDb, kind;

  Appt({
    this.dbId,
    required this.code,
    required this.doc,
    required this.dateIso,
    required this.time24,
    required this.pay,
    required this.statusDb,
    required this.kind,
  });

  String get day => arDateFromIso(dateIso);
  String get time => formatTimeAr(time24);
  String get statusAr {
    if (statusDb == 'confirmed') return 'مؤكد';
    if (statusDb == 'cancelled') return 'ملغي';
    return 'قيد الانتظار';
  }
}

class ClinicSession {
  static int patientId = 1;
  static String patientName = 'Mona Adel';
  static String patientPhone = '01111111111';
}

class ClinicRepo {
  static SupabaseClient get _db => Supabase.instance.client;

  static String _normSpec(String? raw, String? deptName) {
    final s = (raw ?? deptName ?? 'عام').toLowerCase();
    if (s.contains('cardio') || s.contains('قلب')) return 'قلب';
    if (s.contains('باطن')) return 'باطنة';
    if (s.contains('اسنان') || s.contains('أسنان')) return 'أسنان';
    if (s.contains('عيون')) return 'عيون';
    return raw ?? deptName ?? 'عام';
  }

  static Future<void> loadDoctors() async {
    try {
      final rows = await _db
          .from('doctors')
          .select('id, name, specialty, department_id, price, rating, departments(name)')
          .order('id');
      if (rows.isEmpty) return;

      final fallbackById = {for (final d in fallbackDoctors) d.id: d};
      doctors = rows.map<Doctor>((r) {
        final id = (r['id'] as num).toInt();
        final fb = fallbackById[id];
        final dept = r['departments'] as Map<String, dynamic>?;
        final spec = _normSpec(r['specialty'] as String?, dept?['name'] as String?);
        final name = (r['name'] as String?) ?? fb?.name ?? 'دكتور';
        final price = (r['price'] as num?)?.toInt() ?? fb?.price ?? 250;
        final rating = (r['rating'] as num?)?.toInt() ?? fb?.stars ?? 5;
        final isFemale = name.contains('سارة') ||
            name.contains('يارا') ||
            name.contains('رانيا') ||
            name.contains('نور') ||
            name.contains('Sara') ||
            name.contains('Nour');
        return Doctor(
          id,
          name,
          spec,
          fb?.title ?? 'أخصائي $spec',
          fb?.emoji ?? (isFemale ? '👩‍⚕️' : '👨‍⚕️'),
          rating.clamp(1, 5),
          fb?.score ?? rating.toDouble(),
          fb?.count ?? 80,
          price,
          true,
          fb?.hours ?? '02:00 م - 08:00 م',
          fb?.slots ?? '05:00 م، 06:00 م، 07:00 م',
          fb?.bio ?? 'متابعة الحالات الطبية في تخصص $spec داخل العيادة الذكية.',
        );
      }).toList();
    } catch (_) {
      // Keep fallbackDoctors when offline
    }
  }

  static Future<void> loginOrRegister({
    required String name,
    required String phone,
    String? email,
  }) async {
    final cleanPhone = phone.trim();
    final cleanName = name.trim().isEmpty ? 'مريض العيادة' : name.trim();
    try {
      final existing = await _db
          .from('patients')
          .select('id, name, phone')
          .eq('phone', cleanPhone)
          .limit(1);
      if (existing.isNotEmpty) {
        ClinicSession.patientId = (existing.first['id'] as num).toInt();
        ClinicSession.patientName =
            (existing.first['name'] as String?) ?? cleanName;
        ClinicSession.patientPhone = cleanPhone;
        return;
      }
      final inserted = await _db
          .from('patients')
          .insert({
            'name': cleanName,
            'phone': cleanPhone,
            if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
          })
          .select('id, name, phone')
          .single();
      ClinicSession.patientId = (inserted['id'] as num).toInt();
      ClinicSession.patientName =
          (inserted['name'] as String?) ?? cleanName;
      ClinicSession.patientPhone = cleanPhone;
    } catch (_) {
      ClinicSession.patientName = cleanName;
      ClinicSession.patientPhone = cleanPhone;
    }
  }

  static Future<Set<String>> fetchBookedSlots(int doctorId, String dateIso) async {
    try {
      final rows = await _db
          .from('appointments')
          .select('appointment_time, status')
          .eq('doctor_id', doctorId)
          .eq('appointment_date', dateIso)
          .neq('status', 'cancelled');
      return rows
          .map<String>((r) => '${r['appointment_time']}'.substring(0, 5))
          .toSet();
    } catch (_) {
      return {};
    }
  }

  static Future<void> createAppointment({
    required Doctor doctor,
    required String dateIso,
    required String time24,
    required String paymentMethod,
    String? notes,
  }) async {
    await _db.from('appointments').insert({
      'patient_id': ClinicSession.patientId,
      'doctor_id': doctor.id,
      'appointment_date': dateIso,
      'appointment_time': time24,
      'status': 'pending',
      'payment_method': paymentMethod,
      if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
    });
  }

  static Future<List<Appt>> fetchMyAppointments() async {
    final rows = await _db
        .from('appointments')
        .select('id, patient_id, doctor_id, appointment_date, appointment_time, status, payment_method')
        .eq('patient_id', ClinicSession.patientId)
        .order('appointment_date', ascending: false)
        .order('appointment_time', ascending: false);

    final docMap = {for (final d in doctors) d.id: d};
    final todayIso = isoDay(0);

    return rows.map<Appt>((r) {
      final id = (r['id'] as num).toInt();
      final docId = (r['doctor_id'] as num?)?.toInt() ?? doctors.first.id;
      final doc = docMap[docId] ?? doctors.first;
      final dateStr = '${r['appointment_date']}';
      final timeStr = '${r['appointment_time']}';
      final statusDb = '${r['status'] ?? 'pending'}'.toLowerCase();
      String kind;
      if (statusDb == 'cancelled') {
        kind = 'cancelled';
      } else if (dateStr.compareTo(todayIso) < 0) {
        kind = 'done';
      } else {
        kind = 'upcoming';
      }
      return Appt(
        dbId: id,
        code: 'APT-$id',
        doc: doc,
        dateIso: dateStr,
        time24: timeStr,
        pay: '${r['payment_method'] ?? 'الدفع كاش في العيادة'}',
        statusDb: statusDb,
        kind: kind,
      );
    }).toList();
  }

  static Future<void> updateAppointment(
      int id, String dateIso, String time24) async {
    await _db
        .from('appointments')
        .update({'appointment_date': dateIso, 'appointment_time': time24})
        .eq('id', id);
  }

  static Future<void> cancelAppointment(int id) async {
    await _db
        .from('appointments')
        .update({'status': 'cancelled'})
        .eq('id', id);
  }
}

final List<Map<String, Object>> reviewsList = [
  {'name': 'مروة عادل', 'stars': 5, 'text': 'دكتور شاطر جدًا ومواعيد الكشف منظمة.'},
  {'name': 'كريم سعيد', 'stars': 5, 'text': 'العيادة نضيفة والاستقبال ممتاز.'},
  {'name': 'نهى إبراهيم', 'stars': 4, 'text': 'شرح واضح وتعامل راقٍ جدًا.'},
];

Color statusColor(String s) {
  if (s == 'مؤكد' || s == 'confirmed') return kGreen;
  if (s == 'ملغي' || s == 'cancelled') return kRed;
  return kOrange;
}

// ====================== أدوات مساعدة ======================
Future<void> go(BuildContext c, Widget p) =>
    Navigator.of(c).push(MaterialPageRoute(builder: (_) => p));

Widget bigBtn(String t, VoidCallback? f,
    {Color col = kGreen, bool outline = false}) {
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
  const style = TextStyle(fontSize: 16, fontWeight: FontWeight.bold);
  return SizedBox(
    width: double.infinity,
    height: 50,
    child: outline
        ? OutlinedButton(
            style: OutlinedButton.styleFrom(
                foregroundColor: col,
                side: BorderSide(color: col),
                shape: shape),
            onPressed: f,
            child: Text(t, style: style))
        : ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: col,
                foregroundColor: Colors.white,
                shape: shape),
            onPressed: f,
            child: Text(t, style: style)),
  );
}

Widget box(
        {required Widget child, EdgeInsets pad = const EdgeInsets.all(14)}) =>
    Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: pad,
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: kBorder)),
      child: child,
    );

Widget field(String label, TextEditingController c, {bool obscure = false}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        TextField(
          controller: c,
          obscureText: obscure,
          decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
        ),
      ]),
    );

Widget chipSel(String label, bool sel, VoidCallback? onTap) => ChoiceChip(
      label: Text(label,
          style: TextStyle(color: sel ? Colors.white : Colors.black87)),
      selected: sel,
      selectedColor: kGreen,
      showCheckmark: false,
      onSelected: onTap == null ? null : (_) => onTap(),
    );

Widget statusChip(String s) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: statusColor(s).withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20)),
      child: Text(s,
          style: TextStyle(color: statusColor(s), fontWeight: FontWeight.bold)),
    );

class DoctorCard extends StatelessWidget {
  final Doctor d;
  final VoidCallback onTap;
  final Widget? trailing;
  final bool showPrice;
  const DoctorCard(
      {super.key,
      required this.d,
      required this.onTap,
      this.trailing,
      this.showPrice = false});
  @override
  Widget build(BuildContext context) {
    final sub =
        showPrice ? '${d.spec} • كشف: ${d.price} ج.م' : '${d.spec} • متاح النهاردة';
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: box(
        child: Row(children: [
          CircleAvatar(
              radius: 26,
              backgroundColor: kBg,
              child: Text(d.emoji, style: const TextStyle(fontSize: 26))),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(d.name,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              Text(sub, style: const TextStyle(color: Colors.black54)),
              Text('${'⭐' * d.stars} (${d.stars} نجوم)'),
            ]),
          ),
          if (trailing != null) trailing!,
        ]),
      ),
    );
  }
}

// ====================== التطبيق ======================
class ClinicApp extends StatelessWidget {
  const ClinicApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'عيادتي الذكية',
        builder: (context, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: kGreen, primary: kGreen),
          scaffoldBackgroundColor: kBg,
          appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black87,
              elevation: 0,
              scrolledUnderElevation: 0,
              centerTitle: true),
        ),
        home: const SplashScreen(),
      );
}

// ---------- 1 Splash ----------
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashState();
}

class _SplashState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const OnboardingScreen()));
      }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFE8F0EC),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('🏥', style: TextStyle(fontSize: 90)),
                const SizedBox(height: 8),
                const Text('عيادتي الذكية',
                    style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: kGreen)),
                const SizedBox(height: 6),
                const Text('نظام حجز المواعيد الذكي للعيادة',
                    textAlign: TextAlign.center),
                const SizedBox(height: 30),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20)),
                  child: const Text('جاري الاتصال بقاعدة البيانات...'),
                ),
              ]),
            ),
          ),
        ),
      );
}

// ---------- 2 Onboarding ----------
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  void _next(BuildContext context) => Navigator.of(context)
      .pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));

  Widget _feature(String icon, String t) => box(
        child: Row(children: [
          Text(icon, style: const TextStyle(fontSize: 26)),
          const SizedBox(width: 12),
          Expanded(child: Text(t)),
        ]),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: ListView(padding: const EdgeInsets.all(20), children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('جولة تعريفية', style: TextStyle(color: Colors.grey)),
              TextButton(
                  onPressed: () => _next(context), child: const Text('تخطي')),
            ]),
            const SizedBox(height: 20),
            const Center(child: Text('🩺 📅 🤖', style: TextStyle(fontSize: 52))),
            const SizedBox(height: 16),
            const Text('اعرف التخصصات والدكاترة',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text(
                'احجز وعدّل وألغي بسهولة في أي وقت، واسأل الشات بوت عن أي معاد متاح من بيانات العيادة فورًا.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54, height: 1.6)),
            const SizedBox(height: 20),
            _feature('🩺', 'تصفّح التخصصات والدكاترة وتقييمات المرضى بوضوح.'),
            _feature('📅', 'احجز المعاد المناسب، اختار طريقة الدفع وتابع حجزك.'),
            _feature('🤖', 'اسأل الشات بوت عن المواعيد المتاحة وبدائل فورية.'),
            const SizedBox(height: 10),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (int i = 0; i < 3; i++)
                Container(
                    width: i == 2 ? 22 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                        color: i == 2 ? kGreen : kBorder,
                        borderRadius: BorderRadius.circular(4))),
            ]),
            const SizedBox(height: 20),
            bigBtn('ابدأ الآن', () => _next(context)),
          ]),
        ),
      );
}

// ---------- 3 Login ----------
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final phone = TextEditingController(text: '01111111111');
  final pass = TextEditingController(text: '1234567890');
  bool _loading = false;

  @override
  void dispose() {
    phone.dispose();
    pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    await ClinicRepo.loginOrRegister(name: 'Mona Adel', phone: phone.text);
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          const SizedBox(height: 20),
          const Center(child: Text('🔐', style: TextStyle(fontSize: 64))),
          const Center(
              child: Text('تسجيل الدخول',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold))),
          const Center(
              child: Text('أهلًا بك في العيادة الذكية',
                  style: TextStyle(color: Colors.grey))),
          const SizedBox(height: 24),
          field('رقم الموبايل', phone),
          field('كلمة السر', pass, obscure: true),
          const Text('نسيت كلمة السر؟', style: TextStyle(color: kGreen)),
          const SizedBox(height: 16),
          bigBtn(_loading ? 'جاري الدخول...' : 'تسجيل الدخول',
              _loading ? null : _submit),
          const SizedBox(height: 12),
          Center(
              child: TextButton(
                  onPressed: () => go(context, const RegisterScreen()),
                  child: const Text('ليس لديك حساب؟ إنشاء حساب'))),
        ]),
      ),
    );
  }
}

// ---------- 4 Register ----------
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final name = TextEditingController(text: 'سلمى محمود حسن');
  final phone = TextEditingController(text: '01123456789');
  final pass = TextEditingController(text: '1234567890');
  bool _loading = false;

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    await ClinicRepo.loginOrRegister(name: name.text, phone: phone.text);
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeScreen()), (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إنشاء حساب')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Center(child: Text('📝', style: TextStyle(fontSize: 56))),
        const Center(
            child: Text('سجّل بياناتك لمتابعة حجوزاتك وتنبيهاتك',
                style: TextStyle(color: Colors.grey))),
        const SizedBox(height: 20),
        field('اسم المريض', name),
        field('رقم الموبايل', phone),
        field('كلمة السر', pass, obscure: true),
        bigBtn(_loading ? 'جاري التسجيل...' : 'إنشاء حساب',
            _loading ? null : _submit),
        const SizedBox(height: 10),
        Center(
            child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('لديك حساب بالفعل؟ تسجيل الدخول'))),
      ]),
    );
  }
}

// ---------- 5 Home ----------
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeState();
}

class _HomeState extends State<HomeScreen> {
  final List<String> specs = ['الكل', 'باطنة', 'أسنان', 'عيون', 'قلب'];
  String spec = 'الكل';
  bool todayOnly = false;

  @override
  void initState() {
    super.initState();
    ClinicRepo.loadDoctors().then((_) {
      if (mounted) setState(() {});
    });
  }

  void _open(Widget p) => go(context, p).then((_) => setState(() {}));

  @override
  Widget build(BuildContext context) {
    final list = doctors
        .where((d) => (spec == 'الكل' || d.spec == spec) && (!todayOnly || d.today))
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('التخصصات والدكاترة'),
        actions: [
          IconButton(
              icon: const Icon(Icons.notifications_none),
              onPressed: () => _open(const ProfileScreen())),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(14), children: [
        Text('مرحبًا ${ClinicSession.patientName} 👋',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        TextField(
          readOnly: true,
          onTap: () => _open(const SearchScreen()),
          decoration: InputDecoration(
              hintText: 'ابحث عن دكتور أو تخصص...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
              children: specs
                  .map((s) => Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child:
                          chipSel(s, spec == s, () => setState(() => spec = s))))
                  .toList()),
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          activeColor: kGreen,
          value: todayOnly,
          onChanged: (v) => setState(() => todayOnly = v ?? false),
          title: const Text('متاح النهاردة بس'),
        ),
        const Text('قائمة الدكاترة',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        if (list.isEmpty)
          box(child: const Center(child: Text('مفيش دكاترة في التخصص ده حاليًا'))),
        ...list.map((d) => DoctorCard(
              d: d,
              onTap: () => _open(DoctorDetailsScreen(d: d)),
              trailing: IconButton(
                icon: Icon(
                    favorites.contains(d.id)
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: kRed),
                onPressed: () => setState(() {
                  if (favorites.contains(d.id)) {
                    favorites.remove(d.id);
                  } else {
                    favorites.add(d.id);
                  }
                }),
              ),
            )),
      ]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: kGreen,
        unselectedItemColor: Colors.grey,
        onTap: (i) {
          if (i == 1) _open(const ChatScreen());
          if (i == 2) _open(const MyAppointmentsScreen());
          if (i == 3) _open(const FavsScreen());
          if (i == 4) _open(const ProfileScreen());
        },
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined), label: 'الرئيسية'),
          BottomNavigationBarItem(
              icon: Icon(Icons.smart_toy_outlined), label: 'الشات بوت'),
          BottomNavigationBarItem(
              icon: Icon(Icons.event_note_outlined), label: 'مواعيدي'),
          BottomNavigationBarItem(
              icon: Icon(Icons.favorite_border), label: 'المفضلة'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: 'بروفايلي'),
        ],
      ),
    );
  }
}

// ---------- 6 Search ----------
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchState();
}

class _SearchState extends State<SearchScreen> {
  String q = '';
  String sort = 'none';
  bool todayOnly = false;

  @override
  Widget build(BuildContext context) {
    var list = doctors
        .where((d) =>
            (d.name.toLowerCase().contains(q.toLowerCase()) ||
                d.spec.toLowerCase().contains(q.toLowerCase())) &&
            (!todayOnly || d.today))
        .toList();
    if (sort == 'spec') list.sort((a, b) => a.spec.compareTo(b.spec));
    if (sort == 'price') list.sort((a, b) => a.price.compareTo(b.price));
    if (sort == 'rating') list.sort((a, b) => b.stars.compareTo(a.stars));
    return Scaffold(
      appBar: AppBar(title: Text('البحث والفلتر • ${list.length} نتائج')),
      body: ListView(padding: const EdgeInsets.all(14), children: [
        TextField(
          onChanged: (v) => setState(() => q = v.trim()),
          decoration: InputDecoration(
              hintText: 'اكتب اسم دكتور أو تخصص...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
        ),
        const SizedBox(height: 10),
        Wrap(spacing: 8, children: [
          chipSel('التخصص', sort == 'spec',
              () => setState(() => sort = sort == 'spec' ? 'none' : 'spec')),
          chipSel('السعر', sort == 'price',
              () => setState(() => sort = sort == 'price' ? 'none' : 'price')),
          chipSel(
              'الأعلى تقييمًا',
              sort == 'rating',
              () => setState(
                  () => sort = sort == 'rating' ? 'none' : 'rating')),
          chipSel('المتاح النهاردة', todayOnly,
              () => setState(() => todayOnly = !todayOnly)),
        ]),
        const SizedBox(height: 12),
        if (list.isEmpty) box(child: const Center(child: Text('مفيش نتائج'))),
        ...list.map((d) => DoctorCard(
            d: d,
            showPrice: true,
            onTap: () => go(context, DoctorDetailsScreen(d: d)))),
      ]),
    );
  }
}

// ---------- 7 Doctor details ----------
class DoctorDetailsScreen extends StatefulWidget {
  final Doctor d;
  const DoctorDetailsScreen({super.key, required this.d});
  @override
  State<DoctorDetailsScreen> createState() => _DetailsState();
}

class _DetailsState extends State<DoctorDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final d = widget.d;
    final fav = favorites.contains(d.id);
    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل الدكتور'),
        actions: [
          TextButton(
            onPressed: () => setState(() {
              if (fav) {
                favorites.remove(d.id);
              } else {
                favorites.add(d.id);
              }
            }),
            child: Text(fav ? '❤️ في المفضلة' : '🤍 أضف للمفضلة'),
          ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        box(
          child: Column(children: [
            CircleAvatar(
                radius: 40,
                backgroundColor: kBg,
                child: Text(d.emoji, style: const TextStyle(fontSize: 42))),
            const SizedBox(height: 8),
            Text(d.name,
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(d.title, style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 6),
            Text('${'⭐' * d.stars} ${d.score} من 5 (من ${d.count} مريض)',
                textAlign: TextAlign.center),
          ]),
        ),
        Row(children: [
          Expanded(
              child: box(
                  child: Column(children: [
            const Text('سعر الكشف', style: TextStyle(color: Colors.black54)),
            Text('${d.price} ج.م',
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ]))),
          const SizedBox(width: 10),
          Expanded(
              child: box(
                  child: Column(children: [
            const Text('المواعيد المتاحة',
                style: TextStyle(color: Colors.black54)),
            Text(d.hours,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ]))),
        ]),
        box(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('نبذة عن الدكتور',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(d.bio, style: const TextStyle(height: 1.6)),
          ]),
        ),
        const SizedBox(height: 6),
        bigBtn('احجز', () => go(context, BookingScreen(doctor: d))),
        const SizedBox(height: 10),
        bigBtn('شوف التقييمات', () => go(context, ReviewsScreen(d: d)),
            outline: true),
      ]),
    );
  }
}

// ---------- 8 Reviews ----------
class ReviewsScreen extends StatefulWidget {
  final Doctor d;
  const ReviewsScreen({super.key, required this.d});
  @override
  State<ReviewsScreen> createState() => _ReviewsState();
}

class _ReviewsState extends State<ReviewsScreen> {
  Widget _bar(String label, int n, int total) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          SizedBox(width: 60, child: Text(label)),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                  value: n / total,
                  minHeight: 10,
                  color: Colors.amber,
                  backgroundColor: kBorder),
            ),
          ),
          SizedBox(width: 34, child: Text('$n', textAlign: TextAlign.end)),
        ]),
      );

  Future<void> _rate() async {
    final res = await showDialog<Map<String, Object>>(
        context: context, builder: (_) => const RateDialog());
    if (res != null) setState(() => reviewsList.insert(0, res));
  }

  @override
  Widget build(BuildContext context) {
    final total = 82 + 26 + 12;
    return Scaffold(
      appBar: AppBar(title: Text('تقييمات ${widget.d.name} ⭐')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        box(
          child: Column(children: [
            _bar('5 نجوم', 82, total),
            _bar('4 نجوم', 26, total),
            _bar('3 نجوم', 12, total),
          ]),
        ),
        ...reviewsList.map((r) => box(
              child:
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${r['name']} ${'⭐' * (r['stars'] as int)}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('${r['text']}'),
              ]),
            )),
        const SizedBox(height: 6),
        bigBtn('قيّم الدكتور', _rate),
      ]),
    );
  }
}

class RateDialog extends StatefulWidget {
  const RateDialog({super.key});
  @override
  State<RateDialog> createState() => _RateDialogState();
}

class _RateDialogState extends State<RateDialog> {
  int stars = 5;
  final TextEditingController c = TextEditingController();

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('قيّم الدكتور'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                  5,
                  (i) => IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => setState(() => stars = i + 1),
                      icon: Icon(i < stars ? Icons.star : Icons.star_border,
                          color: Colors.amber)))),
          TextField(
              controller: c,
              maxLines: 3,
              decoration: const InputDecoration(
                  hintText: 'اكتب تعليقك...', border: OutlineInputBorder())),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء')),
          TextButton(
              onPressed: () => Navigator.pop(context, <String, Object>{
                    'name': ClinicSession.patientName,
                    'stars': stars,
                    'text':
                        c.text.trim().isEmpty ? 'تجربة ممتازة.' : c.text.trim(),
                  }),
              child: const Text('إرسال')),
        ],
      );
}

// ---------- 9 Booking ----------
class BookingScreen extends StatefulWidget {
  final Doctor doctor;
  final Appt? editing;
  final String? initialDateIso;
  final String? initialTime24;
  const BookingScreen({
    super.key,
    required this.doctor,
    this.editing,
    this.initialDateIso,
    this.initialTime24,
  });
  @override
  State<BookingScreen> createState() => _BookingState();
}

class _BookingState extends State<BookingScreen> {
  late final List<String> days;
  Set<String> booked = {};
  bool loadingSlots = true;
  bool saving = false;
  late String dayIso;
  late String time24;

  @override
  void initState() {
    super.initState();
    days = [isoDay(0), isoDay(1), isoDay(2)];
    dayIso = widget.editing?.dateIso ??
        (widget.initialDateIso != null && days.contains(widget.initialDateIso)
            ? widget.initialDateIso!
            : days.first);
    time24 = widget.editing?.time24 ?? widget.initialTime24 ?? '17:00';
    _loadBooked();
  }

  Future<void> _loadBooked() async {
    setState(() => loadingSlots = true);
    final res = await ClinicRepo.fetchBookedSlots(widget.doctor.id, dayIso);
    if (!mounted) return;
    setState(() {
      booked = res;
      if (booked.contains(time24)) {
        final free = kClinicSlots24.firstWhere((s) => !booked.contains(s),
            orElse: () => kClinicSlots24.first);
        time24 = free;
      }
      loadingSlots = false;
    });
  }

  Future<void> _submit() async {
    if (widget.editing != null && widget.editing!.dbId != null) {
      setState(() => saving = true);
      try {
        await ClinicRepo.updateAppointment(widget.editing!.dbId!, dayIso, time24);
        widget.editing!.dateIso = dayIso;
        widget.editing!.time24 = time24;
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('تم تعديل المعاد بنجاح ✅')));
        Navigator.of(context).pop(true);
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('فشل التعديل: $e')));
      } finally {
        if (mounted) setState(() => saving = false);
      }
    } else {
      go(
          context,
          PaymentScreen(
              doctor: widget.doctor, dateIso: dayIso, time24: time24));
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.editing != null;
    final allBooked = kClinicSlots24.every((s) => booked.contains(s));
    return Scaffold(
      appBar: AppBar(title: Text('الحجز - اختيار المعاد • ${widget.doctor.name}')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('اختر اليوم من التقويم',
            style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(
            spacing: 8,
            runSpacing: 8,
            children: days
                .map((x) => chipSel(arDateFromIso(x), dayIso == x, () {
                      setState(() => dayIso = x);
                      _loadBooked();
                    }))
                .toList()),
        const SizedBox(height: 18),
        Row(children: [
          const Text('المواعيد المتاحة والمحجوزة',
              style: TextStyle(fontWeight: FontWeight.bold)),
          if (loadingSlots) ...[
            const SizedBox(width: 10),
            const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2)),
          ],
        ]),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: kClinicSlots24.map((t) {
            final isBooked = booked.contains(t);
            final label = formatTimeAr(t);
            return chipSel(
                isBooked ? '$label (محجوز)' : '$label (متاح)',
                time24 == t && !isBooked,
                isBooked ? null : () => setState(() => time24 = t));
          }).toList(),
        ),
        const SizedBox(height: 30),
        bigBtn(
          saving
              ? 'جاري الحفظ...'
              : (editing ? 'حفظ التعديل' : 'متابعة إلى التأكيد والدفع'),
          (saving || allBooked) ? null : _submit,
        ),
      ]),
    );
  }
}

// ---------- 10 Payment ----------
class PaymentScreen extends StatefulWidget {
  final Doctor doctor;
  final String dateIso, time24;
  const PaymentScreen(
      {super.key,
      required this.doctor,
      required this.dateIso,
      required this.time24});
  @override
  State<PaymentScreen> createState() => _PaymentState();
}

class _PaymentState extends State<PaymentScreen> {
  final List<String> methods = [
    'الدفع كاش في العيادة',
    'فيزا / ماستر كارد',
    'فودافون كاش',
    'فوري',
    'انستا باي'
  ];
  String m = 'الدفع كاش في العيادة';
  final TextEditingController notesCtrl = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    setState(() => _busy = true);
    try {
      await ClinicRepo.createAppointment(
        doctor: widget.doctor,
        dateIso: widget.dateIso,
        time24: widget.time24,
        paymentMethod: m,
        notes: notesCtrl.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('تم الحجز بنجاح ✅')));
      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const MyAppointmentsScreen()),
          (r) => r.isFirst);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('فشل الحجز: $e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.doctor;
    return Scaffold(
      appBar: AppBar(title: const Text('تأكيد الحجز والدفع')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        box(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('ملخص الحجز',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Text('الدكتور: ${d.name}'),
            Text('التخصص: ${d.spec}'),
            Text('اليوم: ${arDateFromIso(widget.dateIso)}'),
            Text('الساعة: ${formatTimeAr(widget.time24)}'),
            Text('سعر الكشف: ${d.price} ج.م'),
          ]),
        ),
        field('ملاحظات أو سبب الكشف (اختياري)', notesCtrl),
        const Text('اختر طريقة الدفع',
            style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...methods.map((x) => InkWell(
              onTap: () => setState(() => m = x),
              child: box(
                pad: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(children: [
                  Icon(
                      m == x
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: m == x ? kGreen : Colors.grey),
                  const SizedBox(width: 10),
                  Text(x),
                ]),
              ),
            )),
        const SizedBox(height: 14),
        bigBtn(_busy ? 'جاري التأكيد...' : 'تأكيد الحجز',
            _busy ? null : _confirm),
      ]),
    );
  }
}

// ---------- 11 My appointments ----------
class MyAppointmentsScreen extends StatefulWidget {
  const MyAppointmentsScreen({super.key});
  @override
  State<MyAppointmentsScreen> createState() => _MyApptsState();
}

class _MyApptsState extends State<MyAppointmentsScreen> {
  late Future<List<Appt>> _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _future = ClinicRepo.fetchMyAppointments();
  }

  Widget _list(List<Appt> all, String kind) {
    final items = all.where((a) => a.kind == kind).toList();
    if (items.isEmpty) {
      return const Center(
          child: Text('مفيش مواعيد هنا', style: TextStyle(color: Colors.grey)));
    }
    return ListView(
      padding: const EdgeInsets.all(14),
      children: items
          .map((a) => InkWell(
                onTap: () => go(context, AppointmentDetailsScreen(a: a))
                    .then((_) => setState(_reload)),
                child: box(
                  child: Row(children: [
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${a.doc.name} — ${a.doc.spec}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text(
                                '${a.day} • ${a.time}${kind == 'done' ? ' (منتهي)' : ''}',
                                style: const TextStyle(color: Colors.black54)),
                          ]),
                    ),
                    statusChip(a.statusAr),
                  ]),
                ),
              ))
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('مواعيدي 📅'),
            bottom: const TabBar(
              labelColor: kGreen,
              indicatorColor: kGreen,
              tabs: [
                Tab(text: 'مواعيد جاية'),
                Tab(text: 'مواعيد خلصت'),
                Tab(text: 'مواعيد ملغية')
              ],
            ),
          ),
          body: FutureBuilder<List<Appt>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) {
                return Center(child: Text('حصل خطأ في تحميل المواعيد: ${snap.error}'));
              }
              final all = snap.data ?? [];
              return TabBarView(children: [
                _list(all, 'upcoming'),
                _list(all, 'done'),
                _list(all, 'cancelled')
              ]);
            },
          ),
        ),
      );
}

// ---------- 12 Appointment details ----------
class AppointmentDetailsScreen extends StatefulWidget {
  final Appt a;
  const AppointmentDetailsScreen({super.key, required this.a});
  @override
  State<AppointmentDetailsScreen> createState() => _ApptDetailsState();
}

class _ApptDetailsState extends State<AppointmentDetailsScreen> {
  Future<void> _cancel() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('رسالة تأكيد الإلغاء'),
        content: const Text('متأكد إنك عايز تلغي الحجز؟'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('لا')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('نعم، إلغاء')),
        ],
      ),
    );
    if (ok == true) {
      if (widget.a.dbId != null) {
        await ClinicRepo.cancelAppointment(widget.a.dbId!);
      }
      if (!mounted) return;
      setState(() {
        widget.a.statusDb = 'cancelled';
        widget.a.kind = 'cancelled';
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('تم إلغاء الحجز')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.a;
    final active = a.kind == 'upcoming';
    return Scaffold(
      appBar: AppBar(title: Text('تفاصيل الحجز ${a.code}#')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        box(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('الدكتور: ${a.doc.name}'),
            const SizedBox(height: 6),
            Text('المعاد: ${a.day} — ${a.time}'),
            const SizedBox(height: 6),
            Text('طريقة الدفع: ${a.pay}'),
            const SizedBox(height: 10),
            Row(children: [
              const Text('حالة الحجز: '),
              statusChip(a.statusAr)
            ]),
          ]),
        ),
        if (active) ...[
          const SizedBox(height: 10),
          bigBtn(
              'تعديل المعاد',
              () => go(context, BookingScreen(doctor: a.doc, editing: a))
                  .then((_) => setState(() {})),
              outline: true),
          const SizedBox(height: 10),
          bigBtn('إلغاء الحجز', _cancel, col: kRed),
        ],
      ]),
    );
  }
}

// ---------- 13 Chatbot ----------
class ChatMsg {
  final String from;
  final String text;
  final int? doctorId;
  final String? dateIso;
  final String? time24;
  ChatMsg({
    required this.from,
    required this.text,
    this.doctorId,
    this.dateIso,
    this.time24,
  });
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});
  @override
  State<ChatScreen> createState() => _ChatState();
}

class _ChatState extends State<ChatScreen> {
  final TextEditingController input = TextEditingController();
  final ScrollController sc = ScrollController();
  bool _busy = false;
  final List<ChatMsg> msgs = [
    ChatMsg(
        from: 'bot',
        text:
            'أهلًا! اسألني عن التخصصات والدكاترة والمواعيد المتاحة (مثال: عايز كشف عيون بكرة 5 العصر).'),
  ];

  @override
  void dispose() {
    input.dispose();
    sc.dispose();
    super.dispose();
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (sc.hasClients) {
        sc.animateTo(sc.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  static const String _fallback =
      'الشات بوت مش متاح دلوقتي (تأكد من الاتصال بالإنترنت). جرب تاني بعد شوية.';

  Future<void> _ask(String t) async {
    if (t.isEmpty || _busy) return;
    setState(() {
      msgs.add(ChatMsg(from: 'user', text: t));
      input.clear();
      _busy = true;
    });
    _scrollDown();
    String reply = _fallback;
    int? docId;
    String? dateIso;
    String? time24;
    try {
      final res = await Supabase.instance.client.functions
          .invoke('chatbot', body: {'message': t});
      final data = res.data;
      if (data is Map) {
        if (data['reply'] is String) reply = data['reply'] as String;
        if (data['suggested_doctor_id'] is num) {
          docId = (data['suggested_doctor_id'] as num).toInt();
        }
        if (data['suggested_date'] is String) {
          dateIso = data['suggested_date'] as String;
        }
        if (data['suggested_time'] is String) {
          time24 = data['suggested_time'] as String;
        }
      }
    } catch (_) {
      reply = _fallback;
    }
    if (!mounted) return;
    setState(() {
      msgs.add(ChatMsg(
        from: 'bot',
        text: reply,
        doctorId: docId,
        dateIso: dateIso,
        time24: time24,
      ));
      _busy = false;
    });
    _scrollDown();
  }

  void _send() => _ask(input.text.trim());

  void _bookSuggested(ChatMsg m) {
    final doc = doctors.firstWhere((d) => d.id == m.doctorId,
        orElse: () => doctors.first);
    go(
      context,
      BookingScreen(
        doctor: doc,
        initialDateIso: m.dateIso,
        initialTime24: m.time24,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxW = MediaQuery.of(context).size.width * 0.78;
    return Scaffold(
      appBar: AppBar(title: const Text('🤖 الشات بوت الذكي')),
      body: Column(children: [
        Container(
          width: double.infinity,
          color: const Color(0xFFE8F0EC),
          padding: const EdgeInsets.all(8),
          child: const Text('متصل بقاعدة بيانات العيادة مباشرة',
              textAlign: TextAlign.center, style: TextStyle(color: kGreen)),
        ),
        Expanded(
          child: ListView(
            controller: sc,
            padding: const EdgeInsets.all(14),
            children: msgs.map((m) {
              final user = m.from == 'user';
              return Align(
                alignment: user
                    ? AlignmentDirectional.centerStart
                    : AlignmentDirectional.centerEnd,
                child: Container(
                  constraints: BoxConstraints(maxWidth: maxW),
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: user ? kGreen : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: user ? kGreen : kBorder)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.text,
                          style: TextStyle(
                              color: user ? Colors.white : Colors.black87,
                              height: 1.5)),
                      if (!user && m.doctorId != null) ...[
                        const SizedBox(height: 8),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(backgroundColor: kGreen),
                          onPressed: () => _bookSuggested(m),
                          icon: const Icon(Icons.event_available, size: 18),
                          label: const Text('احجز المعاد ده'),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        if (_busy)
          const Padding(
            padding: EdgeInsets.only(bottom: 6),
            child: LinearProgressIndicator(color: kGreen),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              ActionChip(
                  label: const Text('🩺 التخصصات المتاحة'),
                  onPressed: () => _ask('ايه التخصصات المتاحة؟')),
              const SizedBox(width: 8),
              ActionChip(
                  label: const Text('👨‍⚕️ مواعيد الدكاترة'),
                  onPressed: () => _ask('مواعيد الدكاترة')),
              const SizedBox(width: 8),
              ActionChip(
                  label: const Text('👁️ كشف عيون بكرة 5'),
                  onPressed: () => _ask('عايز كشف عيون بكرة الساعة 5 العصر')),
            ]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: input,
            onSubmitted: (_) => _send(),
            decoration: InputDecoration(
              hintText: 'اسأل الشات بوت عن أي معاد...',
              filled: true,
              fillColor: Colors.white,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
              suffixIcon: IconButton(
                  icon: const Icon(Icons.send, color: kGreen), onPressed: _send),
            ),
          ),
        ),
      ]),
    );
  }
}

// ---------- 14 Favorites ----------
class FavsScreen extends StatefulWidget {
  const FavsScreen({super.key});
  @override
  State<FavsScreen> createState() => _FavsState();
}

class _FavsState extends State<FavsScreen> {
  @override
  Widget build(BuildContext context) {
    final list = doctors.where((d) => favorites.contains(d.id)).toList();
    return Scaffold(
      appBar: AppBar(title: Text('المفضلة ❤️ ${list.length} أطباء')),
      body: list.isEmpty
          ? const Center(
              child: Text('مفيش دكاترة في المفضلة',
                  style: TextStyle(color: Colors.grey)))
          : ListView(
              padding: const EdgeInsets.all(14),
              children: list
                  .map((d) => DoctorCard(
                        d: d,
                        showPrice: true,
                        onTap: () => go(context, DoctorDetailsScreen(d: d))
                            .then((_) => setState(() {})),
                        trailing: TextButton(
                          onPressed: () =>
                              setState(() => favorites.remove(d.id)),
                          child: const Text('❤️ إزالة',
                              style: TextStyle(color: kRed)),
                        ),
                      ))
                  .toList()),
    );
  }
}

// ---------- 15 Profile ----------
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Widget _item(String t, {Color? color, VoidCallback? onTap}) => InkWell(
        onTap: onTap,
        child: box(
            pad: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Text(t, style: TextStyle(color: color))),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('البروفايل والإعدادات ⚙️')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          box(
            child: Row(children: [
              const CircleAvatar(
                  radius: 32,
                  backgroundColor: kBg,
                  child: Text('👩', style: TextStyle(fontSize: 34))),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ClinicSession.patientName,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      Text(ClinicSession.patientPhone,
                          style: const TextStyle(color: Colors.black54)),
                    ]),
              ),
            ]),
          ),
          const Text('التنبيهات',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _item('⏰ معادك القادم متابع لحظيًا مع العيادة'),
          _item('✅ تقدر تتابع حالة حجزك من شاشة مواعيدي'),
          const SizedBox(height: 6),
          const Text('الإعدادات',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _item('🌐 اللغة: العربية'),
          _item('🚪 تسجيل الخروج',
              color: kRed,
              onTap: () => Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (r) => false)),
          const SizedBox(height: 8),
          bigBtn('لوحة تحكم الويب للعيادة',
              () => go(context, const DashboardScreen()),
              outline: true),
        ]),
      );
}

// ---------- 16 Dashboard ----------
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('لوحة تحكم الويب للعيادة')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          const Text('متابعة جدول الدكاترة والمواعيد والحجوزات',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Align(
              alignment: AlignmentDirectional.centerStart,
              child: statusChip('متصل بـ Supabase')),
          const SizedBox(height: 12),
          box(
            pad: EdgeInsets.zero,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingTextStyle:
                    const TextStyle(fontWeight: FontWeight.bold, color: kGreen),
                columns: const [
                  DataColumn(label: Text('الدكتور')),
                  DataColumn(label: Text('التخصص')),
                  DataColumn(label: Text('سعر الكشف')),
                  DataColumn(label: Text('المواعيد المتاحة')),
                ],
                rows: doctors
                    .map((d) => DataRow(cells: [
                          DataCell(Text(d.name)),
                          DataCell(Text(d.spec)),
                          DataCell(Text('${d.price} ج.م')),
                          DataCell(Text(d.slots)),
                        ]))
                    .toList(),
              ),
            ),
          ),
        ]),
      );
}

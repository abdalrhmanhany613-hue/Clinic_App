import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseKey);
  runApp(const ClinicApp());
}

const Color kNavy = Color(0xFF102A50);
const Color kMint = Color(0xFF35B294);
const Color kMintSoft = Color(0xFF7ED6B8);
const Color kBlue = Color(0xFF6BB6E6);
const Color kInk = Color(0xFF1D3557);
const Color kMuted = Color(0xFF617985);
const Color kBg = Color(0xFFF2F8FA);
const Color kField = Color(0xFFE9F4F5);
const Color kLine = Color(0xFFD7EAED);
const Color kDanger = Color(0xFFD6455D);
const Color kGold = Color(0xFFE0A81C);
const Color kCta = Color(0xFF00A87E);
const Color kCtaDark = Color(0xFF008F6B);
const Color kTileBlue = Color(0xFFD8E9FB);
const Color kTileMint = Color(0xFFD3F1E6);
const Color kTileLav = Color(0xFFE3E1F9);
const Color kTilePink = Color(0xFFFBE0E7);
const Color kTileAmber = Color(0xFFFBEFD2);
const Color kInkBlue = Color(0xFF2C6E9B);
const Color kInkMint = Color(0xFF1E8C6F);
const Color kInkLav = Color(0xFF5B57A8);
const Color kInkPink = Color(0xFFB4506A);
const Color kInkAmber = Color(0xFF9A7412);
const LinearGradient kCtaGrad =
    LinearGradient(colors: <Color>[Color(0xFF00B389), Color(0xFF3FA9C9)]);

const LinearGradient kBrandGrad = LinearGradient(
  colors: <Color>[kMintSoft, kBlue],
);
const LinearGradient kPageGrad = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: <Color>[Color(0xFFEAF4F8), Color(0xFFE4F3EC)],
);

class Doctor {
  const Doctor({
    required this.name,
    required this.specialty,
    required this.clinic,
    required this.price,
    required this.rating,
    required this.reviews,
    required this.availability,
    required this.tint,
  });

  final String name;
  final String specialty;
  final String clinic;
  final String price;
  final String rating;
  final String reviews;
  final String availability;
  final Color tint;

  String get initial {
    final String bare = name.startsWith('د. ') ? name.substring(3) : name;
    return bare.isEmpty ? '؟' : bare.substring(0, 1);
  }
}

class Appointment {
  Appointment({
    this.dbId,
    required this.doctor,
    required this.specialty,
    required this.date,
    required this.time,
    required this.status,
    required this.tone,
  });

  final int? dbId;
  final String doctor;
  final String specialty;
  final String date;
  final String time;
  String status;
  final Color tone;
}

class MedRecord {
  const MedRecord({
    required this.title,
    required this.value,
    required this.note,
    required this.tint,
  });

  final String title;
  final String value;
  final String note;
  final Color tint;
}

class ChatMsg {
  const ChatMsg(this.text, {this.fromBot = true, this.time = '10:09'});

  final String text;
  final bool fromBot;
  final String time;
}

const List<Doctor> kDoctors = <Doctor>[
  Doctor(
    name: 'د. سارة أحمد',
    specialty: 'طب الأسنان',
    clinic: 'عيادات النور • الرياض',
    price: '120 ج.م',
    rating: '4.9',
    reviews: '128',
    availability: 'متاح اليوم',
    tint: Color(0xFFBFEDE2),
  ),
  Doctor(
    name: 'د. محمد العلي',
    specialty: 'طب الأطفال',
    clinic: 'مركز العافية • الرياض',
    price: '150 ج.م',
    rating: '4.8',
    reviews: '95',
    availability: 'متاح اليوم',
    tint: Color(0xFFCFE7F7),
  ),
  Doctor(
    name: 'د. ليلى حسن',
    specialty: 'الجلدية',
    clinic: 'مجمع الشفاء • الرياض',
    price: '100 ج.م',
    rating: '4.7',
    reviews: '74',
    availability: 'متاح اليوم',
    tint: Color(0xFFF7DDE4),
  ),
  Doctor(
    name: 'د. أحمد خالد',
    specialty: 'أمراض القلب',
    clinic: 'مركز القلب الطبي • الرياض',
    price: '400 ج.م',
    rating: '4.6',
    reviews: '156',
    availability: 'متاح غدًا',
    tint: Color(0xFFE2E3F7),
  ),
  Doctor(
    name: 'د. منى أحمد',
    specialty: 'طب عام',
    clinic: 'عيادات الزهراء • الرياض',
    price: '120 ج.م',
    rating: '4.5',
    reviews: '88',
    availability: 'متاح اليوم',
    tint: Color(0xFFDCEFE1),
  ),
];

const List<String> kSpecialties = <String>[
  'الكل',
  'طب عام',
  'أسنان',
  'جلدية',
  'أطفال',
  'قلب',
];

const List<String> kTimeSlots = <String>[
  '10:00 صباحًا',
  '11:00 صباحًا',
  '12:00 ظهرًا',
  '1:00 ظهرًا',
];

const List<String> kPayMethods = <String>[
  'نقدي',
  'فودافون كاش',
  'فوري',
  'إنستا باي',
  'بطاقة بنكية',
];

class ClinicApp extends StatefulWidget {
  const ClinicApp({super.key});

  @override
  State<ClinicApp> createState() => _ClinicAppState();
}

enum _Size { compact, medium, expanded }

class _ClinicAppState extends State<ClinicApp> {
  int _page = const int.fromEnvironment('START_PAGE');
  int _patientId = 1;
  double _windowWidth = 390;

  _Size get _size {
    if (_windowWidth >= 1024) return _Size.expanded;
    if (_windowWidth >= 600) return _Size.medium;
    return _Size.compact;
  }

  int get _columns =>
      _size == _Size.expanded ? 3 : (_size == _Size.medium ? 2 : 1);

  void _selectNav(int i) {
    if (i == 0) {
      _replace(5);
    } else if (i == 1) {
      _go(12);
    } else if (i == 2) {
      _go(14);
    } else {
      _go(16);
    }
  }

  final List<int> _history = <int>[];

  String _userName = 'أحمد محمد';
  String _userPhone = '+20 112 345 6789';
  String _specialty = 'الكل';
  String _sortMode = 'none';
  bool _onlyToday = false;

  String _payment = 'نقدي';
  String _appointmentType = 'عيادة';
  String _selectedTime = '10:00 صباحًا';
  DateTime _month = DateTime(2024, 11, 1);
  DateTime _day = DateTime(2024, 11, 20);

  final Set<int> _favorites = <int>{0, 1, 2};

  final List<Appointment> _appointments = <Appointment>[
    Appointment(
      doctor: 'د. منى أحمد',
      specialty: 'أخصائية طب الأطفال',
      date: 'الأربعاء، 20 نوفمبر 2024',
      time: '10:30 صباحاً',
      status: 'مؤكد',
      tone: kMint,
    ),
    Appointment(
      doctor: 'د. أحمد خالد',
      specialty: 'استشاري القلب',
      date: 'الجمعة، 22 نوفمبر 2024',
      time: '1:00 ظهراً',
      status: 'قيد الانتظار',
      tone: kGold,
    ),
    Appointment(
      doctor: 'د. سارة محمود',
      specialty: 'أخصائية الأسنان',
      date: 'الاثنين، 18 نوفمبر 2024',
      time: '9:00 صباحاً',
      status: 'مكتمل',
      tone: kMuted,
    ),
  ];

  final List<MedRecord> _records = <MedRecord>[
    const MedRecord(
      title: 'ضغط الدم',
      value: 'طبيعي 120/80',
      note: 'آخر قياس: 14 أكتوبر 2024 • 09:30 ص',
      tint: Color(0xFFCFE7F7),
    ),
    const MedRecord(
      title: 'مرض السكري',
      value: 'سكري من النوع الثاني • تحت السيطرة',
      note: 'آخر فحص: 12 أكتوبر 2024 • HbA1c 7.0%',
      tint: Color(0xFFD6EFDF),
    ),
    const MedRecord(
      title: 'الحساسية',
      value: 'حساسية: البنسلين',
      note: 'الأعراض: طفح جلدي، حكة',
      tint: Color(0xFFF9E2D6),
    ),
  ];

  final List<ChatMsg> _chat = <ChatMsg>[
    const ChatMsg(
      'مرحباً! أنا مساعد العيادة الذكي 👋\nأستطيع مساعدتك بحجز موعد أو عرض جداول الأطباء المتاحة.',
    ),
    const ChatMsg('جميع إجاباتي من بيانات العيادة المعتمدة فقط.'),
  ];

  final TextEditingController _phoneInput = TextEditingController();
  final TextEditingController _passwordInput = TextEditingController();
  final TextEditingController _otpInput = TextEditingController();
  final TextEditingController _searchInput = TextEditingController();
  final TextEditingController _chatInput = TextEditingController();
  final TextEditingController _supportInput = TextEditingController();
  final ScrollController _chatScroll = ScrollController();

  @override
  void dispose() {
    _phoneInput.dispose();
    _passwordInput.dispose();
    _otpInput.dispose();
    _searchInput.dispose();
    _chatInput.dispose();
    _supportInput.dispose();
    _chatScroll.dispose();
    super.dispose();
  }

  void _go(int page) {
    final int next = page.clamp(0, 19);
    if (next == _page) return;
    setState(() {
      _history.add(_page);
      _page = next;
    });
  }

  void _replace(int page) {
    setState(() {
      _history.clear();
      _page = page;
    });
  }

  void _back() {
    if (_history.isEmpty) {
      _replace(5);
      return;
    }
    setState(() => _page = _history.removeLast());
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, textDirection: TextDirection.rtl),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<String?> _askText(String title,
      {String hint = '', String initial = ''}) async {
    final TextEditingController controller =
        TextEditingController(text: initial);
    final String? value = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(title, textDirection: TextDirection.rtl),
        content: TextField(
          controller: controller,
          autofocus: true,
          textDirection: TextDirection.rtl,
          decoration: InputDecoration(hintText: hint),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
    controller.dispose();
    return value;
  }

  Future<void> _syncPatient(String name, String phone) async {
    try {
      final db = Supabase.instance.client;
      final existing = await db
          .from('patients')
          .select('id')
          .eq('phone', phone)
          .limit(1);
      if (existing.isNotEmpty) {
        _patientId = (existing.first['id'] as num).toInt();
        return;
      }
      final inserted = await db
          .from('patients')
          .insert({
            'name': name.isEmpty ? 'مريض العيادة' : name,
            'phone': phone,
          })
          .select('id')
          .single();
      _patientId = (inserted['id'] as num).toInt();
    } catch (_) {}
  }

  Future<void> _login() async {
    if (_phoneInput.text.trim().isEmpty || _passwordInput.text.isEmpty) {
      _toast('اكتب رقم الهاتف وكلمة المرور في الخانات');
      return;
    }
    _userPhone = _phoneInput.text.trim();
    await _syncPatient(_userName, _userPhone);
    _replace(5);
    _toast('تم تسجيل الدخول');
  }

  Future<void> _register() async {
    final TextEditingController name = TextEditingController(text: _userName);
    final TextEditingController phone = TextEditingController();
    final TextEditingController password = TextEditingController();
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('إنشاء حساب جديد', textDirection: TextDirection.rtl),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextField(
                controller: name,
                textDirection: TextDirection.rtl,
                decoration: const InputDecoration(labelText: 'الاسم الكامل'),
              ),
              TextField(
                controller: phone,
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(labelText: 'رقم الهاتف'),
              ),
              TextField(
                controller: password,
                obscureText: true,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(labelText: 'كلمة المرور'),
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('رجوع'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('إنشاء الحساب'),
          ),
        ],
      ),
    );
    if (ok == true) {
      if (name.text.trim().isEmpty ||
          phone.text.trim().isEmpty ||
          password.text.isEmpty) {
        _toast('اكتب الاسم ورقم الهاتف وكلمة المرور');
      } else {
        setState(() {
          _userName = name.text.trim();
          _userPhone = phone.text.trim();
        });
        await _syncPatient(_userName, _userPhone);
        _replace(5);
        _toast('تم إنشاء الحساب وتسجيل الدخول');
      }
    }
    name.dispose();
    phone.dispose();
    password.dispose();
  }

  void _sendOtp() {
    if (_phoneInput.text.trim().isEmpty) {
      _toast('اكتب رقم الهاتف في الخانة لإرسال الرمز');
      return;
    }
    _go(4);
    _toast('تم إرسال رمز تجريبي من 4 أرقام');
  }

  void _verifyOtp() {
    if (_otpInput.text.trim().length == 4) {
      _otpInput.clear();
      _replace(2);
      _toast('تم التحقق بنجاح. سجّل الدخول الآن');
    } else {
      _toast('الرمز مكوّن من 4 أرقام');
    }
  }

  String _timeTo24(String slot) {
    if (slot.startsWith('11')) return '11:00';
    if (slot.startsWith('12')) return '12:00';
    if (slot.startsWith('1:')) return '13:00';
    return '10:00';
  }

  Future<void> _confirmBooking() async {
    int? dbId;
    final String dateIso =
        '${_day.year.toString().padLeft(4, '0')}-${_day.month.toString().padLeft(2, '0')}-${_day.day.toString().padLeft(2, '0')}';
    try {
      final inserted = await Supabase.instance.client
          .from('appointments')
          .insert({
            'patient_id': _patientId,
            'doctor_id': 1,
            'appointment_date': dateIso,
            'appointment_time': _timeTo24(_selectedTime),
            'status': 'pending',
            'payment_method': _payment,
            'notes': '$_appointmentType • د. منى أحمد',
          })
          .select('id')
          .single();
      dbId = (inserted['id'] as num).toInt();
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _appointments.insert(
        0,
        Appointment(
          dbId: dbId,
          doctor: 'د. منى أحمد',
          specialty: 'أخصائية طب الأطفال',
          date: '${_day.day}/${_day.month}/${_day.year}',
          time: _selectedTime,
          status: 'مؤكد',
          tone: kMint,
        ),
      );
    });
    _replace(12);
    _toast('تم الحجز بنجاح. طريقة الدفع: $_payment');
  }

  Future<void> _cancelAppointment(int index) async {
    final int? dbId = _appointments[index].dbId;
    if (dbId != null) {
      try {
        await Supabase.instance.client
            .from('appointments')
            .update({'status': 'cancelled'})
            .eq('id', dbId);
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() => _appointments[index].status = 'ملغي');
    _toast('تم إلغاء الموعد');
  }

  void _pickSpecialty(String specialty) {
    setState(() {
      _specialty = specialty;
      _sortMode = 'none';
      _onlyToday = false;
    });
    _go(6);
  }

  static const Map<String, String> _specialtyMap = <String, String>{
    'طب عام': 'طب عام',
    'أسنان': 'طب الأسنان',
    'جلدية': 'الجلدية',
    'أطفال': 'طب الأطفال',
    'قلب': 'أمراض القلب',
  };

  List<Doctor> get _visibleDoctors {
    final String? target = _specialtyMap[_specialty];
    List<Doctor> list = kDoctors
        .where((Doctor d) => target == null || d.specialty == target)
        .toList();
    if (_onlyToday) {
      list = list.where((Doctor d) => d.availability == 'متاح اليوم').toList();
    }
    if (_sortMode == 'cheap') {
      list.sort(
          (Doctor a, Doctor b) => _priceValue(a).compareTo(_priceValue(b)));
    } else if (_sortMode == 'rating') {
      list.sort((Doctor a, Doctor b) =>
          double.parse(b.rating).compareTo(double.parse(a.rating)));
    }
    return list;
  }

  int _priceValue(Doctor d) => int.tryParse(d.price.split(' ').first) ?? 0;

  void _toggleFavorite(int index) {
    setState(() {
      if (_favorites.contains(index)) {
        _favorites.remove(index);
        _toast('اتشال من المفضلة');
      } else {
        _favorites.add(index);
        _toast('اتضاف للطبيب المفضل');
      }
    });
  }

  Future<void> _addRecord() async {
    final String? title =
        await _askText('إضافة معلومة طبية', hint: 'مثال: حساسية البنسلين');
    if (title == null || title.isEmpty) return;
    setState(() {
      _records.add(MedRecord(
        title: title,
        value: 'معلومة مضافة',
        note: 'أُضيفت اليوم',
        tint: const Color(0xFFE7EEF6),
      ));
    });
    _toast('تمت إضافة $title لملفك الطبي');
  }

  String _clock() {
    final DateTime now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _sendChat() async {
    final String prompt = _chatInput.text.trim();
    if (prompt.isEmpty) {
      _toast('اكتب سؤالك في خانة الرسالة');
      return;
    }
    _chatInput.clear();
    FocusScope.of(context).unfocus();
    final String stamp = _clock();
    setState(() {
      _chat.add(ChatMsg(prompt, fromBot: false, time: stamp));
    });
    String reply = '';
    try {
      final res = await Supabase.instance.client.functions
          .invoke('chatbot', body: {'message': prompt});
      final data = res.data;
      if (data is Map && data['reply'] is String) {
        reply = data['reply'] as String;
      }
    } catch (_) {}
    if (reply.isEmpty) {
      reply = _botAnswer(prompt);
    }
    if (!mounted) return;
    setState(() {
      _chat.add(ChatMsg(reply, time: _clock()));
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScroll.hasClients) {
        _chatScroll.animateTo(
          _chatScroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _botAnswer(String prompt) {
    if (prompt.contains('أطفال') || prompt.contains('اطفال')) {
      return 'د. محمد العلي، أخصائي طب الأطفال، متاح الاثنين الساعة 12:00 ظهرًا. '
          'الكشف 150 ريال في مركز العافية بالرياض.';
    }
    if (prompt.contains('أسنان') || prompt.contains('اسنان')) {
      return 'د. سارة أحمد متاحة اليوم من الساعة 1:00 ظهرًا. سعر الكشف 120 ريال.';
    }
    if (prompt.contains('قلب')) {
      return 'د. أحمد خالد، أخصائي أمراض القلب، متاح من الساعة 6:00 مساءً. سعر الكشف 400 ريال.';
    }
    if (prompt.contains('جلد')) {
      return 'د. ليلى حسن متاحة غدًا من الساعة 10:00 صباحًا. سعر الكشف 100 ريال.';
    }
    if (prompt.contains('موعد') ||
        prompt.contains('ميعاد') ||
        prompt.contains('جدول')) {
      return 'اكتب اسم التخصص الذي تبحث عنه: أطفال، أسنان، قلب، أو جلدية، وسأعرض المواعيد المتاحة.';
    }
    return 'أقدر أساعدك بمواعيد الأطباء المتاحة في العيادة. اسأل عن تخصص الأطفال أو الأسنان أو القلب أو الجلدية.';
  }

  void _sendSupport() {
    if (_supportInput.text.trim().isEmpty) {
      _toast('اكتب رسالتك في الخانة أولًا');
      return;
    }
    _supportInput.clear();
    FocusScope.of(context).unfocus();
    _toast('تم إرسال رسالتك للعيادة');
  }

  void _handleBack() {
    if (_page == 0) return;
    _back();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'العيادة الذكية',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kMint,
          primary: kMint,
          secondary: kBlue,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: kBg,
        textTheme:
            ThemeData.light().textTheme.apply(bodyColor: kInk, displayColor: kInk),
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: kNavy,
          contentTextStyle: TextStyle(color: Colors.white, fontSize: 13),
        ),
      ),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: PopScope(
          canPop: false,
          onPopInvokedWithResult: (bool didPop, Object? result) {
            if (didPop) return;
            _handleBack();
          },
          child: _shell(),
        ),
      ),
    );
  }

  Widget _shell() {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          _windowWidth = constraints.maxWidth;
          final Widget body = _screenFor(_page);
          return DecoratedBox(
            decoration: const BoxDecoration(gradient: kPageGrad),
            child: Stack(
              children: <Widget>[
                _softCircle(
                    top: -130,
                    right: -90,
                    size: 340,
                    color: const Color(0x2E7ED6B8)),
                _softCircle(
                    top: 240,
                    left: -130,
                    size: 300,
                    color: const Color(0x1F6BB6E6)),
                _softCircle(
                    bottom: -150,
                    right: -70,
                    size: 320,
                    color: const Color(0x247ED6B8)),
                Positioned.fill(
                  child: SafeArea(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: _size == _Size.expanded
                              ? 1180
                              : _size == _Size.medium
                                  ? 720
                                  : double.infinity,
                        ),
                        child: body,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _screenFor(int page) {
    switch (page) {
      case 0:
        return _splashScreen();
      case 1:
        return _welcomeScreen();
      case 2:
        return _loginScreen();
      case 3:
        return _forgotScreen();
      case 4:
        return _otpScreen();
      case 5:
        return _homeScreen();
      case 6:
        return _searchScreen();
      case 7:
        return _doctorScreen();
      case 8:
        return _reviewsScreen();
      case 9:
        return _bookingScreen();
      case 10:
        return _calendarScreen();
      case 11:
        return _paymentScreen();
      case 12:
        return _appointmentsScreen();
      case 13:
        return _appointmentDetailScreen();
      case 14:
        return _assistantScreen();
      case 15:
        return _favoritesScreen();
      case 16:
        return _profileScreen();
      case 17:
        return _medicalScreen();
      case 18:
        return _locationScreen();
      default:
        return _supportScreen();
    }
  }

  Widget _softCircle(
      {double? top,
      double? bottom,
      double? left,
      double? right,
      required double size,
      required Color color}) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ),
    );
  }

  Widget _brandMark({double size = 96}) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.09),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: <BoxShadow>[
          BoxShadow(
              color: Color(0x446BB6E6), blurRadius: 24, offset: Offset(0, 10)),
        ],
      ),
      child: DecoratedBox(
        decoration: const BoxDecoration(shape: BoxShape.circle, gradient: kBrandGrad),
        child: Icon(Icons.monitor_heart_outlined,
            color: Colors.white, size: size * 0.5),
      ),
    );
  }

  Widget _splashScreen() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _go(1),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFFF1FAF6), Color(0xFFE7F3FA)],
          ),
        ),
        child: Stack(
          children: <Widget>[
            _softCircle(
                top: -70, right: -50, size: 230, color: const Color(0x337ED6B8)),
            _softCircle(
                top: 120, left: -80, size: 190, color: const Color(0x266BB6E6)),
            _softCircle(
                bottom: -60,
                left: -40,
                size: 220,
                color: const Color(0x2E7ED6B8)),
            _softCircle(
                bottom: 90,
                right: -60,
                size: 160,
                color: const Color(0x266BB6E6)),
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    _brandMark(size: 112),
                    const SizedBox(height: 26),
                    const Text(
                      'العيادة الذكية',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: kNavy),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'احجز موعدك بسهولة وفي لحظات',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, color: kMuted),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 40,
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: const Color(0xFFD5EDE6)),
                  ),
                  child: const Text(
                    'Demo Prototype • Supabase Connected',
                    style: TextStyle(
                        fontSize: 12,
                        color: kMuted,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _featureCard(IconData icon, String title, String body, Color tint) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xDBFFFFFF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFDCEFF0)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
            child: Icon(icon, color: kNavy, size: 26),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: kNavy,
                height: 1.5),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: kMuted, height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _welcomeScreen() {
    final List<Widget> cards = <Widget>[
      _featureCard(
          Icons.calendar_month_outlined,
          'احجز موعدك بسهولة',
          'احجز الموعد المناسب لك في ثوانٍ مع أطباء موثوقين',
          const Color(0xFFCFE7F7)),
      _featureCard(
          Icons.location_on_outlined,
          'ابحث عن العيادة الأقرب',
          'اكتشف العيادات القريبة من موقعك واحصل على الاتجاهات',
          const Color(0xFFD9F0E4)),
      _featureCard(
          Icons.notifications_active_outlined,
          'تذكيرات واستشارات فورية',
          'تذكيرات بالمواعيد واستشارات طبية عبر التطبيق',
          const Color(0xFFDCE3F7)),
    ];
    return DecoratedBox(
      decoration: const BoxDecoration(color: Colors.transparent),
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: <Widget>[
                TextButton(
                  onPressed: () => _go(2),
                  style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
                  child: const Text('تخطي',
                      style: TextStyle(color: kMuted, fontSize: 14)),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const SizedBox(height: 8),
                  const Text(
                    'مرحبًا بك في عيادتي',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 26, fontWeight: FontWeight.w800, color: kNavy),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'تطبيقك الذكي لحجز المواعيد الطبية بسهولة وأمان',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: kMuted, height: 1.6),
                  ),
                  const SizedBox(height: 26),
                  LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints c) {
                      if (c.maxWidth < 380) {
                        return Column(
                          children: <Widget>[
                            for (final Widget card in cards)
                              Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: card),
                          ],
                        );
                      }
                      return IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            for (final Widget card in cards)
                              Expanded(
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 5),
                                  child: card,
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: _GradientButton(label: 'ابدأ الآن', onPressed: () => _go(2)),
          ),
        ],
      ),
    );
  }

  Widget _loginScreen() {
    return DecoratedBox(
      decoration: const BoxDecoration(color: Colors.transparent),
      child: Column(
        children: <Widget>[
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Center(child: _brandMark(size: 84)),
                  const SizedBox(height: 14),
                  const Text(
                    'العيادة الذكية',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w800, color: kNavy),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'مرحبًا بك! سجّل الدخول إلى حسابك',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: kMuted),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'تسجيل الدخول',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 24, fontWeight: FontWeight.w800, color: kNavy),
                  ),
                  const SizedBox(height: 20),
                  const _FieldLabel('رقم الهاتف'),
                  const SizedBox(height: 8),
                  _RoundedField(
                    controller: _phoneInput,
                    hint: '+20 1XX XXX XXXX',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    ltr: true,
                  ),
                  const SizedBox(height: 16),
                  const _FieldLabel('كلمة المرور'),
                  const SizedBox(height: 8),
                  _RoundedField(
                    controller: _passwordInput,
                    hint: '••••••••',
                    icon: Icons.lock_outline,
                    obscure: true,
                    ltr: true,
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () => _go(3),
                      style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
                      child: const Text(
                        'نسيت كلمة المرور؟',
                        style: TextStyle(
                            color: kMint,
                            fontWeight: FontWeight.w700,
                            fontSize: 13),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  _GradientButton(label: 'تسجيل الدخول', onPressed: _login),
                  const SizedBox(height: 18),
                  const Row(
                    children: <Widget>[
                      Expanded(child: Divider(color: kLine)),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Text('أو',
                            style: TextStyle(color: kMuted, fontSize: 13)),
                      ),
                      Expanded(child: Divider(color: kLine)),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _SoftButton(label: 'إنشاء حساب جديد', onPressed: _register),
                  const SizedBox(height: 18),
                  const Text(
                    'ليس لديك حساب؟\nبالتسجيل أنت توافق على سياسة الخصوصية',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: kMuted, height: 1.7),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _forgotScreen() {
    return DecoratedBox(
      decoration: const BoxDecoration(color: Colors.transparent),
      child: Column(
        children: <Widget>[
          _TopBar(title: 'نسيت كلمة المرور', onBack: _back),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Center(
                    child: Container(
                      width: 118,
                      height: 118,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(colors: <Color>[
                          Color(0xFFD9F2E8),
                          Color(0xFFCFE7F7)
                        ]),
                      ),
                      child: const Icon(Icons.mark_email_unread_outlined,
                          size: 52, color: kNavy),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'نسيت كلمة المرور؟',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 23, fontWeight: FontWeight.w800, color: kNavy),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'أدخل رقم هاتفك وسنرسل لك رمز التحقق لإعادة تعيين كلمة المرور',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: kMuted, height: 1.8),
                  ),
                  const SizedBox(height: 24),
                  const _FieldLabel('رقم الهاتف'),
                  const SizedBox(height: 8),
                  _RoundedField(
                    controller: _phoneInput,
                    hint: '+20 1XX XXX XXXX',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    ltr: true,
                  ),
                  const SizedBox(height: 12),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Icon(Icons.info_outline, size: 15, color: kMuted),
                      SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'سنرسل رمز مكون من 4 أرقام عبر رسالة نصية',
                          style: TextStyle(fontSize: 11, color: kMuted),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _GradientButton(label: 'إرسال الرمز', onPressed: _sendOtp),
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton(
                      onPressed: _back,
                      style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
                      child: const Text(
                        'العودة إلى تسجيل الدخول',
                        style: TextStyle(
                            color: kNavy,
                            fontWeight: FontWeight.w700,
                            fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _otpScreen() {
    return DecoratedBox(
      decoration: const BoxDecoration(color: Colors.transparent),
      child: Column(
        children: <Widget>[
          _TopBar(title: 'التحقق من الرمز', onBack: _back),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Center(
                    child: Container(
                      width: 114,
                      height: 114,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(colors: <Color>[
                          Color(0xFFCDEFE3),
                          Color(0xFFCFE7F7)
                        ]),
                        border: Border.all(color: Colors.white, width: 4),
                      ),
                      child: const Icon(Icons.verified_user_outlined,
                          size: 50, color: kNavy),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'أدخل رمز التحقق',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 23, fontWeight: FontWeight.w800, color: kNavy),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'أرسلنا رمز مكون من 4 أرقام إلى رقم هاتفك',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: kMuted),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: kLine),
                    ),
                    child: TextField(
                      controller: _otpInput,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                      ],
                      style: const TextStyle(
                          fontSize: 26,
                          letterSpacing: 20,
                          fontWeight: FontWeight.w800,
                          color: kNavy),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: '----',
                        counterText: '',
                        contentPadding: EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  _GradientButton(label: 'تأكيد الرمز', onPressed: _verifyOtp),
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton(
                      onPressed: () => _toast('تم إرسال رمز جديد'),
                      style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
                      child: const Text(
                        'إعادة إرسال الرمز',
                        style: TextStyle(
                            color: kMint,
                            fontWeight: FontWeight.w700,
                            fontSize: 13),
                      ),
                    ),
                  ),
                  const Text(
                    'إعادة الإرسال خلال 00:52',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: kMuted),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'لم تستلم الرمز؟ تأكد من رقم الهاتف أو تواصل مع الدعم',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: kMuted),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _homeScreen() {
    final List<Doctor> doctors = kDoctors.take(3).toList();
    final List<Widget> tiles = <Widget>[
      for (int i = 0; i < kSpecialties.length; i++)
        _SpecialtyTile(
          label: kSpecialties[i],
          icon: _specialtyIcon(kSpecialties[i]),
          tint: _specTint[i],
          ink: _specInk[i],
          selected: _specialty == kSpecialties[i],
          onTap: () => _pickSpecialty(kSpecialties[i]),
        ),
    ];
    return Column(
      children: <Widget>[
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'مرحبًا، ${_userName.split(' ').first}',
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(
                      fontSize: 25, fontWeight: FontWeight.w800, color: kNavy),
                ),
                const SizedBox(height: 4),
                const Text(
                  'كيف يمكننا مساعدتك اليوم؟',
                  style: TextStyle(fontSize: 13, color: kMuted),
                ),
                const SizedBox(height: 16),
                _SearchField(
                  controller: _searchInput,
                  hint: 'ابحث عن طبيب، تخصص، أو عيادة',
                  onSubmitted: () => _go(6),
                ),
                const SizedBox(height: 18),
                if (_size == _Size.expanded)
                  Row(
                    children: <Widget>[
                      for (int i = 0; i < tiles.length; i++)
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                                left: i == tiles.length - 1 ? 0 : 10),
                            child: tiles[i],
                          ),
                        ),
                    ],
                  )
                else
                  SizedBox(
                    height: 88,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: tiles.length,
                      separatorBuilder: (BuildContext context, int index) =>
                          const SizedBox(width: 10),
                      itemBuilder: (BuildContext context, int index) =>
                          SizedBox(width: 78, child: tiles[index]),
                    ),
                  ),
                const SizedBox(height: 18),
                Row(
                  children: <Widget>[
                    const Expanded(
                      child: Text(
                        'الأطباء المتاحون',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: kNavy),
                      ),
                    ),
                    const Text('متوفر اليوم فقط',
                        style: TextStyle(fontSize: 11.5, color: kMuted)),
                    const SizedBox(width: 6),
                    Transform.scale(
                      scale: 0.8,
                      child: Switch(
                        value: _onlyToday,
                        activeThumbColor: Colors.white,
                        activeTrackColor: kCta,
                        onChanged: (bool value) {
                          setState(() => _onlyToday = value);
                          _toast(value
                              ? 'يعرض الأطباء المتاحين اليوم فقط'
                              : 'يعرض كل الأطباء');
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _CardGrid(
                  columns: _columns,
                  items: <Widget>[
                    for (int i = 0; i < doctors.length; i++)
                      _DoctorCard(
                        doctor: doctors[i],
                        favorite: _favorites.contains(i),
                        onFavorite: () => _toggleFavorite(i),
                        onTap: () => _go(7),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                _nextAppointmentCard(),
              ],
            ),
          ),
        ),
        _BottomNav(index: 0, onSelect: _selectNav),
      ],
    );
  }

  static const List<Color> _specTint = <Color>[
    kTileBlue,
    kTileMint,
    kTileLav,
    kTilePink,
    kTileAmber,
    kTileBlue,
  ];
  static const List<Color> _specInk = <Color>[
    kInkBlue,
    kInkMint,
    kInkLav,
    kInkPink,
    kInkAmber,
    kInkBlue,
  ];

  IconData _specialtyIcon(String label) {
    switch (label) {
      case 'طب عام':
        return Icons.medical_services_outlined;
      case 'أسنان':
        return Icons.sentiment_satisfied_outlined;
      case 'جلدية':
        return Icons.spa_outlined;
      case 'أطفال':
        return Icons.child_care_outlined;
      case 'قلب':
        return Icons.favorite_outline;
      default:
        return Icons.grid_view_rounded;
    }
  }

  Widget _nextAppointmentCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDeco(radius: 22),
      child: Row(
        children: <Widget>[
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
                color: kTileMint, borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.event_available, color: kCta, size: 22),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('موعدك القادم',
                    style: TextStyle(
                        fontSize: 11.5,
                        color: kMuted,
                        fontWeight: FontWeight.w600)),
                SizedBox(height: 3),
                Text(
                  'د. منى أحمد • الأربعاء، 20 نوفمبر 2024',
                  style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w800, color: kNavy),
                ),
                SizedBox(height: 3),
                Text('10:30 صباحًا • عيادات النور',
                    style: TextStyle(fontSize: 11.5, color: kMuted)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: kTileBlue,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => _go(13),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                child: const Text('التفاصيل',
                    style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: kNavy)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchScreen() {
    final List<Doctor> list = _visibleDoctors;
    return Column(
      children: <Widget>[
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Expanded(
                      child: Text(
                        'بحث وتصفية',
                        style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            color: kNavy),
                      ),
                    ),
                    IconButton(
                      onPressed: _back,
                      icon: const Icon(Icons.arrow_forward, color: kNavy),
                      tooltip: 'رجوع',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _SearchField(
                  controller: _searchInput,
                  hint: 'ابحث عن طبيب، تخصص، عيادة...',
                  onSubmitted: () => _toast('دي نتائج الأطباء المتاحة للبحث'),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    _FilterChip(
                      label: 'مسح الكل',
                      icon: Icons.delete_outline,
                      selected: _specialty == 'الكل' &&
                          _sortMode == 'none' &&
                          !_onlyToday,
                      onTap: () => setState(() {
                        _specialty = 'الكل';
                        _sortMode = 'none';
                        _onlyToday = false;
                      }),
                    ),
                    _FilterChip(
                      label: 'متاح اليوم',
                      icon: Icons.event_available,
                      selected: _onlyToday,
                      onTap: () => setState(() => _onlyToday = !_onlyToday),
                    ),
                    _FilterChip(
                      label: 'الأعلى تقييمًا',
                      icon: Icons.star_border,
                      selected: _sortMode == 'rating',
                      onTap: () => setState(() =>
                          _sortMode = _sortMode == 'rating' ? 'none' : 'rating'),
                    ),
                    _FilterChip(
                      label: 'الأقل سعرًا',
                      icon: Icons.sell_outlined,
                      selected: _sortMode == 'cheap',
                      onTap: () => setState(() =>
                          _sortMode = _sortMode == 'cheap' ? 'none' : 'cheap'),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  _specialty == 'الكل'
                      ? '${list.length} أطباء متاحين الآن'
                      : 'أطباء $_specialty المتاحون (${list.length})',
                  style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: kNavy),
                ),
                const SizedBox(height: 12),
                if (list.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Text(
                      'لا يوجد أطباء مطابقون لهذا التصنيف الآن',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: kMuted),
                    ),
                  ),
                _CardGrid(
                  columns: _columns,
                  items: <Widget>[
                    for (final Doctor doctor in list)
                      _ResultCard(
                        doctor: doctor,
                        favorite: _favorites.contains(kDoctors.indexOf(doctor)),
                        onFavorite: () =>
                            _toggleFavorite(kDoctors.indexOf(doctor)),
                        onTap: () => _go(7),
                        onBook: () => _go(9),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        _BottomNav(index: -1, onSelect: _selectNav),
      ],
    );
  }

  Widget _doctorScreen() {
    final bool wide = _size == _Size.expanded;
    final Widget header = Container(
      margin: const EdgeInsets.fromLTRB(14, 10, 14, 0),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
          color: kTileBlue, borderRadius: BorderRadius.circular(22)),
      child: Row(
        children: <Widget>[
          IconButton(
            onPressed: _back,
            icon: const Icon(Icons.arrow_forward, color: kNavy),
            tooltip: 'رجوع',
          ),
          const Expanded(
            child: Text(
              'تفاصيل الطبيب',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w800, color: kNavy),
            ),
          ),
          Material(
            color: kTileMint,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => _toggleFavorite(0),
              child: SizedBox(
                width: 44,
                height: 44,
                child: Icon(
                  _favorites.contains(0)
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: kDanger,
                  size: 21,
                ),
              ),
            ),
          ),
        ],
      ),
    );
    final Widget hero = Container(
      padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[Color(0xFFD6F1E6), Color(0xFFCFE7F7)],
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: const <BoxShadow>[
          BoxShadow(
              color: Color(0x1A0F2E45), blurRadius: 22, offset: Offset(0, 10))
        ],
      ),
      child: const Column(
        children: <Widget>[
          _InitialAvatar(
              name: 'سارة الأحمد', size: 108, tint: Color(0xFFBFEDE2)),
          SizedBox(height: 14),
          Text(
            'د. سارة الأحمد',
            style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.w800, color: kNavy),
          ),
          SizedBox(height: 6),
          Text(
            'طب الأسنان • تجميل الأسنان',
            style: TextStyle(
                fontSize: 13,
                color: Color(0xFF2E8C7B),
                fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
    final Widget stats = Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: cardDeco(radius: 22),
      child: Row(
        children: <Widget>[
          const Expanded(
            child: _StatBlock(
                icon: Icons.star_rounded,
                iconColor: kGold,
                value: '4.5',
                caption: 'من 5 • 120 مريض'),
          ),
          Container(width: 1, height: 42, color: kLine),
          const Expanded(
            child: _StatBlock(
                icon: Icons.sell_outlined,
                iconColor: kCta,
                value: '250 ج.م',
                caption: 'سعر الكشف'),
          ),
        ],
      ),
    );
    final Widget about = Container(
      padding: const EdgeInsets.all(18),
      decoration: cardDeco(radius: 22),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('حول الطبيب',
              style: TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w800, color: kNavy)),
          SizedBox(height: 10),
          Text(
            'طبيبة أسنان بخبرة أكثر من 8 سنوات في تجميل وزراعة الأسنان. حاصلة على البورد السعودي في طب الأسنان، '
            'تهتم بتقديم رعاية مريحة وآمنة باستخدام أحدث التقنيات لضمان ابتسامة صحية وجميلة.',
            style: TextStyle(fontSize: 13, color: kMuted, height: 1.9),
          ),
        ],
      ),
    );
    final Widget reviews = Material(
      color: kTileBlue,
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: () => _go(8),
        child: Container(
          height: 52,
          alignment: Alignment.center,
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(Icons.rate_review_outlined, size: 19, color: kInkBlue),
              SizedBox(width: 8),
              Text('عرض التقييمات',
                  style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: kInkBlue)),
            ],
          ),
        ),
      ),
    );
    final Widget cta = _GradientButton(
        label: 'حجز الآن',
        icon: Icons.calendar_month_outlined,
        onPressed: () => _go(9));

    if (wide) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(0, 0, 0, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            header,
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        hero,
                        const SizedBox(height: 16),
                        about,
                      ],
                    ),
                  ),
                  const SizedBox(width: 18),
                  SizedBox(
                    width: 330,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        stats,
                        const SizedBox(height: 14),
                        reviews,
                        const SizedBox(height: 14),
                        cta,
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          header,
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                hero,
                const SizedBox(height: 16),
                stats,
                const SizedBox(height: 16),
                about,
                const SizedBox(height: 16),
                reviews,
                const SizedBox(height: 14),
                cta,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _reviewsScreen() {
    const List<List<String>> distribution = <List<String>>[
      <String>['5 نجوم', '70', '0.70'],
      <String>['4 نجوم', '20', '0.20'],
      <String>['3 نجوم', '7', '0.07'],
      <String>['نجمتان', '2', '0.02'],
      <String>['نجمة واحدة', '1', '0.01'],
    ];
    const List<List<String>> reviews = <List<String>>[
      <String>[
        'سارة أحمد',
        'منذ 3 أيام',
        '4.5',
        'الدكتور ممتاز جدًا وشرحه واضح، الموعد كان منظم والخدمة رائعة. أنصح به بشدة.'
      ],
      <String>[
        'محمد علي',
        'منذ أسبوعين',
        '4.0',
        'تجربة جيدة والعيادة نظيفة، الانتظار كان قليل لكن أتمنى وقت أطول للاستشارة.'
      ],
      <String>[
        'نورة خالد',
        'منذ أسبوعين',
        '4.5',
        'الطبيب محترف ومتعاون، أعطاني خطة علاج واضحة ومتابعة ممتازة. شكرًا.'
      ],
    ];
    return DecoratedBox(
      decoration: const BoxDecoration(color: Colors.transparent),
      child: Column(
        children: <Widget>[
          _TopBar(title: 'تقييمات الطبيب وآراء المرضى', onBack: _back),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: <Color>[
                        Color(0xFFD6F1E6),
                        Color(0xFFCFE7F7)
                      ]),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Column(
                      children: <Widget>[
                        Text(
                          '4.5',
                          style: TextStyle(
                              fontSize: 44,
                              fontWeight: FontWeight.w800,
                              color: kNavy,
                              height: 1.1),
                        ),
                        SizedBox(height: 6),
                        _Stars(rating: 4.5, size: 20),
                        SizedBox(height: 8),
                        Text(
                          'تقييم 4.5 من 128 تقييم',
                          style: TextStyle(fontSize: 12, color: kMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'توزيع التقييمات',
                    style: TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w800, color: kNavy),
                  ),
                  const SizedBox(height: 12),
                  for (final List<String> row in distribution)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: <Widget>[
                          SizedBox(
                            width: 74,
                            child: Text(
                              row[0],
                              style: const TextStyle(fontSize: 12, color: kInk),
                            ),
                          ),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: double.parse(row[2]),
                                minHeight: 10,
                                backgroundColor: const Color(0xFFE4EFF5),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                    kMintSoft),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            width: 38,
                            child: Text(
                              '${row[1]}%',
                              textAlign: TextAlign.left,
                              style:
                                  const TextStyle(fontSize: 12, color: kMuted),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 14),
                  const Text(
                    'آراء المرضى (128)',
                    style: TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w800, color: kNavy),
                  ),
                  const SizedBox(height: 12),
                  for (final List<String> review in reviews)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: kLine),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _InitialAvatar(
                                name: review[0],
                                size: 44,
                                tint: const Color(0xFFCDEFE3)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      Expanded(
                                        child: Text(
                                          review[0],
                                          style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: kNavy),
                                        ),
                                      ),
                                      _Stars(
                                          rating: double.parse(review[2]),
                                          size: 13),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    review[1],
                                    style: const TextStyle(
                                        fontSize: 11, color: kMuted),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    review[3],
                                    style: const TextStyle(
                                        fontSize: 12.5,
                                        color: kInk,
                                        height: 1.7),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  _GradientButton(
                    label: 'قيّم الطبيب',
                    icon: Icons.star_outline,
                    onPressed: () => _toast('شكرًا، تم تسجيل تقييمك للطبيب'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bookingScreen() {
    final bool wide = _size == _Size.expanded;
    final Widget doctorCard = Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDeco(radius: 24),
      child: const Row(
        children: <Widget>[
          _InitialAvatar(
              name: 'منى أحمد', size: 66, tint: Color(0xFFBFEDE2)),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('د. منى أحمد',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: kNavy)),
                SizedBox(height: 2),
                Text('أخصائية طب الأطفال',
                    style: TextStyle(fontSize: 12, color: kMuted)),
                SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Icon(Icons.sell_outlined, size: 15, color: kCta),
                    SizedBox(width: 4),
                    Text('350 ج.م',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: kCta)),
                    SizedBox(width: 6),
                    Text('تشمل رسوم الكشف',
                        style: TextStyle(fontSize: 10.5, color: kMuted)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
    final Widget typeSection = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const Text('نوع الموعد',
            style: TextStyle(
                fontSize: 16.5, fontWeight: FontWeight.w800, color: kNavy)),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: _ChoiceBox(
                label: 'عيادة',
                icon: Icons.local_hospital_outlined,
                selected: _appointmentType == 'عيادة',
                onTap: () {
                  setState(() => _appointmentType = 'عيادة');
                  _toast('اختير الحجز في العيادة');
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ChoiceBox(
                label: 'أونلاين',
                icon: Icons.videocam_outlined,
                selected: _appointmentType == 'أونلاين',
                onTap: () {
                  setState(() => _appointmentType = 'أونلاين');
                  _toast('اختير الحجز أونلاين');
                },
              ),
            ),
          ],
        ),
      ],
    );
    final Widget details = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: kTileBlue, borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: <Widget>[
          _InfoLine(
              icon: Icons.calendar_month_outlined,
              text: 'الأربعاء، ${_day.day} نوفمبر 2024'),
          const SizedBox(height: 10),
          _InfoLine(icon: Icons.schedule, text: '$_selectedTime • 30 دقيقة'),
          const SizedBox(height: 10),
          const _InfoLine(
              icon: Icons.location_on_outlined,
              text: 'عيادة القاهرة - شارع النيل، المهندسين'),
        ],
      ),
    );
    final Widget invoice = Container(
      padding: const EdgeInsets.all(18),
      decoration: cardDeco(radius: 22),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('ملخص الفاتورة',
              style: TextStyle(
                  fontSize: 16.5, fontWeight: FontWeight.w800, color: kNavy)),
          SizedBox(height: 12),
          _InvoiceRow(label: 'رسوم الكشف:', value: '350 ج.م'),
          SizedBox(height: 8),
          _InvoiceRow(label: 'رسوم الخدمة:', value: '15 ج.م'),
          Divider(color: kLine, height: 22),
          _InvoiceRow(label: 'الإجمالي:', value: '365 ج.م', bold: true),
        ],
      ),
    );
    final Widget next = _GradientButton(
        label: 'التالي', gradient: true, onPressed: () => _go(10));

    if (wide) {
      return Column(
        children: <Widget>[
          _TopBar(title: 'ملخص الحجز', onBack: _back),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const Center(
                            child: _TagPill('مراجعة التفاصيل قبل التأكيد')),
                        const SizedBox(height: 16),
                        doctorCard,
                        const SizedBox(height: 18),
                        typeSection,
                        const SizedBox(height: 18),
                        details,
                      ],
                    ),
                  ),
                  const SizedBox(width: 18),
                  SizedBox(
                    width: 330,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        invoice,
                        const SizedBox(height: 14),
                        next,
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }
    return Column(
      children: <Widget>[
        _TopBar(title: 'ملخص الحجز', onBack: _back),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Center(child: _TagPill('مراجعة التفاصيل قبل التأكيد')),
                const SizedBox(height: 16),
                doctorCard,
                const SizedBox(height: 18),
                typeSection,
                const SizedBox(height: 18),
                details,
                const SizedBox(height: 18),
                invoice,
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: next,
        ),
      ],
    );
  }

  Widget _calendarScreen() {
    final int firstWeekday = DateTime(_month.year, _month.month, 1).weekday % 7;
    final int daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final List<Widget> cells = <Widget>[];
    for (int i = 0; i < firstWeekday; i++) {
      cells.add(const SizedBox());
    }
    for (int day = 1; day <= daysInMonth; day++) {
      final bool selected =
          _day.year == _month.year && _day.month == _month.month && _day.day == day;
      cells.add(
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () =>
              setState(() => _day = DateTime(_month.year, _month.month, day)),
          child: Container(
            margin: const EdgeInsets.all(2),
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? kMint : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$day',
              style: TextStyle(
                fontSize: 14,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                color: selected ? Colors.white : kInk,
              ),
            ),
          ),
        ),
      );
    }
    final List<Widget> rows = <Widget>[];
    for (int i = 0; i < cells.length; i += 7) {
      final List<Widget> week = <Widget>[];
      for (int j = i; j < i + 7; j++) {
        week.add(Expanded(child: j < cells.length ? cells[j] : const SizedBox()));
      }
      rows.add(Row(children: week));
    }
    const List<String> weekdays = <String>['ح', 'ن', 'ث', 'ر', 'خ', 'ج', 'س'];
    return DecoratedBox(
      decoration: const BoxDecoration(color: Colors.transparent),
      child: Column(
        children: <Widget>[
          _TopBar(title: 'التقويم', onBack: _back),
          const Center(
              child: Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: _TagPill('حدد يوم ووقت مناسب لك'))),
          const Padding(
            padding: EdgeInsets.fromLTRB(18, 10, 18, 4),
            child: Text(
              'التقويم',
              textAlign: TextAlign.right,
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800, color: kNavy),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: kLine),
                      boxShadow: const <BoxShadow>[
                        BoxShadow(
                            color: Color(0x110F2E45),
                            blurRadius: 20,
                            offset: Offset(0, 8)),
                      ],
                    ),
                    child: Column(
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            IconButton(
                              onPressed: () => setState(() => _month =
                                  DateTime(_month.year, _month.month - 1, 1)),
                              icon:
                                  const Icon(Icons.chevron_right, color: kNavy),
                              tooltip: 'الشهر السابق',
                            ),
                            Expanded(
                              child: Text(
                                '${_monthName(_month.month)} ${_month.year}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: kNavy),
                              ),
                            ),
                            IconButton(
                              onPressed: () => setState(() => _month =
                                  DateTime(_month.year, _month.month + 1, 1)),
                              icon:
                                  const Icon(Icons.chevron_left, color: kNavy),
                              tooltip: 'الشهر التالي',
                            ),
                          ],
                        ),
                        Row(
                          children: <Widget>[
                            for (final String w in weekdays)
                              Expanded(
                                child: Center(
                                  child: Text(
                                    w,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: kMuted,
                                        fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ...rows,
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'المواعيد المتاحة',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w800, color: kNavy),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE4F0F7),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_weekdayName(_day)}، ${_day.day} ${_monthName(_day.month)} ${_day.year}',
                        style: const TextStyle(
                            fontSize: 12,
                            color: kNavy,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 2.6,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    children: <Widget>[
                      for (final String slot in kTimeSlots)
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            setState(() => _selectedTime = slot);
                            _toast('الموعد المختار: $slot');
                          },
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient:
                                  _selectedTime == slot ? kBrandGrad : null,
                              color:
                                  _selectedTime == slot ? null : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: _selectedTime == slot
                                      ? Colors.transparent
                                      : kLine),
                            ),
                            child: Text(
                              slot,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: _selectedTime == slot
                                    ? Colors.white
                                    : kNavy,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _GradientButton(label: 'التالي', onPressed: () => _go(11)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _monthName(int month) {
    const List<String> names = <String>[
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
      'ديسمبر',
    ];
    return names[(month - 1) % 12];
  }

  String _weekdayName(DateTime date) {
    const List<String> names = <String>[
      'الاثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد',
    ];
    return names[(date.weekday - 1) % 7];
  }

  Widget _paymentScreen() {
    const Map<String, String> captions = <String, String>{
      'نقدي': 'الدفع نقداً عند الوصول إلى العيادة',
      'فودافون كاش': 'الدفع عبر محفظة فودافون كاش',
      'فوري': 'الدفع عبر نقاط فوري',
      'إنستا باي': 'الدفع عبر تطبيق إنستا باي',
      'بطاقة بنكية': 'Visa / Mastercard / ميزة',
    };
    final bool wide = _size == _Size.expanded;
    final List<Widget> rows = <Widget>[
      for (final String method in kPayMethods)
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            setState(() => _payment = method);
            _toast('طريقة الدفع: $method');
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: _payment == method ? kCta : Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                    color: Color(0x140F2E45),
                    blurRadius: 18,
                    offset: Offset(0, 8)),
              ],
            ),
            child: Row(
              children: <Widget>[
                _PayBadge(method: method),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        method,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: _payment == method ? Colors.white : kNavy,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        captions[method] ?? '',
                        style: TextStyle(
                          fontSize: 11,
                          color: _payment == method
                              ? const Color(0xE6FFFFFF)
                              : kMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  _payment == method
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: _payment == method ? Colors.white : kLine,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
    ];
    final Widget summary = Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          color: kTileBlue, borderRadius: BorderRadius.circular(20)),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text('المبلغ الإجمالي:',
                    style: TextStyle(
                        fontSize: 14,
                        color: kNavy,
                        fontWeight: FontWeight.w700)),
              ),
              Text('365 ج.م',
                  style: TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w800, color: kCta)),
            ],
          ),
          SizedBox(height: 8),
          Row(
            children: <Widget>[
              Icon(Icons.verified_user_outlined, size: 14, color: kMuted),
              SizedBox(width: 5),
              Text('جميع المدفوعات آمنة ومشفرة',
                  style: TextStyle(fontSize: 11, color: kMuted)),
            ],
          ),
        ],
      ),
    );
    final Widget confirm = _GradientButton(
      label: 'تأكيد الحجز',
      icon: Icons.check,
      gradient: true,
      onPressed: _confirmBooking,
    );

    if (wide) {
      return Column(
        children: <Widget>[
          _TopBar(title: 'طرق الدفع', onBack: _back),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const Center(
                            child: _TagPill('اختر طريقة الدفع المناسبة لك')),
                        const SizedBox(height: 16),
                        _CardGrid(columns: 2, items: rows),
                      ],
                    ),
                  ),
                  const SizedBox(width: 18),
                  SizedBox(
                    width: 330,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        summary,
                        const SizedBox(height: 14),
                        confirm,
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }
    return Column(
      children: <Widget>[
        _TopBar(title: 'طرق الدفع', onBack: _back),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Center(child: _TagPill('اختر طريقة الدفع المناسبة لك')),
                const SizedBox(height: 16),
                _CardGrid(columns: 1, items: rows),
                const SizedBox(height: 14),
                summary,
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: confirm,
        ),
      ],
    );
  }

  Widget _appointmentsScreen() {
    final List<Widget> cards = <Widget>[
      for (int index = 0; index < _appointments.length; index++)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: cardDeco(radius: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  _InitialAvatar(
                      name: _appointments[index].doctor,
                      size: 56,
                      tint: const Color(0xFFBFEDE2)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          _appointments[index].doctor,
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: kNavy),
                        ),
                        const SizedBox(height: 2),
                        Text(_appointments[index].specialty,
                            style: const TextStyle(fontSize: 12, color: kMuted)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  const Icon(Icons.calendar_month_outlined,
                      size: 15, color: kMuted),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${_appointments[index].date} • ${_appointments[index].time}',
                      style: const TextStyle(fontSize: 12, color: kInk),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: _appointments[index].tone == kMint
                        ? kTileMint
                        : _appointments[index].tone == kGold
                            ? kTileAmber
                            : const Color(0xFFE8EEF3),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    _appointments[index].status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: _appointments[index].tone == kMint
                          ? kInkMint
                          : _appointments[index].tone == kGold
                              ? kInkAmber
                              : kMuted,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                      child: _SmallButton(
                          label: 'تفاصيل',
                          color: kNavy,
                          onPressed: () => _go(13))),
                  const SizedBox(width: 8),
                  Expanded(
                      child: _SmallButton(
                          label: 'إعادة جدولة',
                          color: kInkBlue,
                          onPressed: () => _go(10))),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _SmallButton(
                      label: 'إلغاء',
                      color: kDanger,
                      onPressed: _appointments[index].status == 'ملغي'
                          ? null
                          : () => _cancelAppointment(index),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
    ];
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
          child: Row(
            children: <Widget>[
              IconButton(
                  onPressed: _back,
                  icon: const Icon(Icons.arrow_forward, color: kNavy),
                  tooltip: 'رجوع'),
              const Expanded(
                child: Text(
                  'مواعيدي',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w800, color: kNavy),
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
        ),
        const SizedBox(height: 4),
        const Center(child: _TagPill('إدارة جميع مواعيدك بسهولة')),
        const SizedBox(height: 14),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
            child: _CardGrid(columns: _columns, items: cards),
          ),
        ),
        _BottomNav(index: 1, onSelect: _selectNav),
      ],
    );
  }

  Widget _appointmentDetailScreen() {
    return DecoratedBox(
      decoration: const BoxDecoration(color: Colors.transparent),
      child: Column(
        children: <Widget>[
          _TopBar(title: 'تفاصيل الموعد', onBack: _back),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: <Color>[
                        Color(0xFFD6F1E6),
                        Color(0xFFDCEFF9)
                      ]),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Row(
                      children: <Widget>[
                        _InitialAvatar(
                            name: 'سارة العلي', size: 58, tint: Colors.white),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'د. سارة العلي',
                                style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: kNavy),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'طب الأسنان • طب أسنان الأطفال',
                                style: TextStyle(fontSize: 12, color: kMuted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'معلومات الموعد',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800, color: kNavy),
                  ),
                  const SizedBox(height: 10),
                  const _DetailTile(
                      icon: Icons.calendar_month_outlined,
                      label: 'التاريخ',
                      value: 'الثلاثاء، 12 أغسطس 2025'),
                  const SizedBox(height: 8),
                  const _DetailTile(
                      icon: Icons.schedule,
                      label: 'الوقت',
                      value: '04:30 مساءً • 30 دقيقة'),
                  const SizedBox(height: 8),
                  const _DetailTile(
                      icon: Icons.location_on_outlined,
                      label: 'المكان',
                      value: 'عيادة الريان - الطابق الثاني، غرفة 205'),
                  const SizedBox(height: 20),
                  const Text(
                    'الدفع والحالة',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800, color: kNavy),
                  ),
                  const SizedBox(height: 10),
                  const _DetailTile(
                      icon: Icons.credit_card,
                      label: 'طريقة الدفع',
                      value: 'دفع عند الزيارة'),
                  const SizedBox(height: 8),
                  const _DetailTile(
                      icon: Icons.check_circle_outline,
                      label: 'الحالة',
                      value: 'مؤكد',
                      highlight: true),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: _SoftButton(
                    label: 'تعديل الموعد',
                    icon: Icons.edit_outlined,
                    onPressed: () => _go(10),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _GradientButton(
                    label: 'إلغاء الموعد',
                    icon: Icons.delete_outline,
                    danger: true,
                    onPressed: _confirmCancel,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmCancel() async {
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        icon: const Icon(Icons.error_outline, color: kDanger, size: 34),
        title: const Text(
          'هل أنت متأكد أنك تريد إلغاء الموعد؟',
          textAlign: TextAlign.center,
          style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.w800, color: kNavy),
        ),
        content: const Text(
          'سيتم إلغاء موعدك مع د. سارة العلي المقرر يوم الثلاثاء 12 أغسطس في 04:30 مساءً. '
          'لا يمكن التراجع عن هذا الإجراء.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: kMuted, height: 1.8),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: <Widget>[
          OutlinedButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('لا، الاحتفاظ'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: kDanger, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('نعم، إلغاء'),
          ),
        ],
      ),
    );
    if (yes == true) {
      if (_appointments.isNotEmpty) {
        await _cancelAppointment(0);
      }
      _replace(12);
    }
  }

  Widget _assistantScreen() {
    final Widget body = Column(
      children: <Widget>[
        Container(
          margin: const EdgeInsets.fromLTRB(14, 14, 14, 0),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: <Color>[Color(0xFFD3F1E6), Color(0xFFD8E9FB)]),
            borderRadius: BorderRadius.circular(24),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                  color: Color(0x140F2E45),
                  blurRadius: 18,
                  offset: Offset(0, 8))
            ],
          ),
          child: Row(
            children: <Widget>[
              IconButton(
                onPressed: () => _replace(5),
                icon: const Icon(Icons.arrow_forward, color: kNavy, size: 20),
                tooltip: 'العودة للرئيسية',
              ),
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                        color: Color(0x1A0F2E45),
                        blurRadius: 10,
                        offset: Offset(0, 4))
                  ],
                ),
                child: const Icon(Icons.smart_toy_outlined,
                    color: kInkMint, size: 26),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'مساعد العيادة الذكي',
                      style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: kNavy),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: <Widget>[
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                              color: kCta, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 5),
                        const Expanded(
                          child: Text(
                            'متصل الآن • يجيب من بيانات العيادة فقط',
                            style: TextStyle(fontSize: 10.5, color: kMuted),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            controller: _chatScroll,
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 10),
            itemCount: _chat.length,
            itemBuilder: (BuildContext context, int index) {
              final ChatMsg msg = _chat[index];
              return Align(
                alignment:
                    msg.fromBot ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.fromLTRB(14, 11, 14, 8),
                  constraints: const BoxConstraints(maxWidth: 320),
                  decoration: BoxDecoration(
                    color: msg.fromBot ? kTileMint : kTileBlue,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: Radius.circular(msg.fromBot ? 18 : 5),
                      bottomRight: Radius.circular(msg.fromBot ? 5 : 18),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        msg.text,
                        style: const TextStyle(
                            fontSize: 13, color: kNavy, height: 1.75),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(msg.time,
                              style:
                                  const TextStyle(fontSize: 9.5, color: kMuted)),
                          if (msg.fromBot) ...<Widget>[
                            const SizedBox(width: 4),
                            const Icon(Icons.done_all,
                                size: 12, color: kInkMint),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: <Widget>[
              Expanded(
                child: _GradientButton(
                    label: 'حجز موعد',
                    icon: Icons.calendar_month_outlined,
                    onPressed: () => _go(9)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SoftButton(
                    label: 'جداول الأطباء',
                    icon: Icons.list_alt,
                    onPressed: () => _go(6)),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Container(
                  decoration: cardDeco(radius: 26),
                  child: Row(
                    children: <Widget>[
                      const Padding(
                        padding: EdgeInsets.only(right: 12, left: 4),
                        child: Icon(Icons.mic_none, size: 20, color: kMuted),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _chatInput,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (String value) => _sendChat(),
                          style: const TextStyle(fontSize: 13, color: kNavy),
                          decoration: const InputDecoration(
                            hintText: 'اكتب رسالتك...',
                            hintStyle: TextStyle(fontSize: 13, color: kMuted),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 8, vertical: 15),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 52,
                height: 52,
                child: ElevatedButton(
                  onPressed: _sendChat,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kCta,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.zero,
                    elevation: 0,
                    shape: const CircleBorder(),
                  ),
                  child: const Icon(Icons.send, size: 20),
                ),
              ),
            ],
          ),
        ),
      ],
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: body,
      ),
    );
  }

  Widget _favoritesScreen() {
    final List<int> saved = _favorites.toList()..sort();
    final List<Widget> cards = <Widget>[
      for (final int i in saved)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: cardDeco(radius: 24),
          child: Row(
            children: <Widget>[
              _InitialAvatar(
                  name: kDoctors[i].name, size: 58, tint: kDoctors[i].tint),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      kDoctors[i].name,
                      style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: kNavy),
                    ),
                    const SizedBox(height: 2),
                    Text(kDoctors[i].specialty,
                        style: const TextStyle(fontSize: 12, color: kMuted)),
                    const SizedBox(height: 6),
                    Row(
                      children: <Widget>[
                        const Icon(Icons.star_rounded, size: 15, color: kGold),
                        const SizedBox(width: 3),
                        Text(
                          '${kDoctors[i].rating} (${kDoctors[i].reviews})',
                          style: const TextStyle(fontSize: 12, color: kInk),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Material(
                color: kTilePink,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _toggleFavorite(i),
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(Icons.favorite, color: kDanger, size: 20),
                  ),
                ),
              ),
            ],
          ),
        ),
    ];
    return Column(
      children: <Widget>[
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Expanded(
                      child: Text(
                        'المفضلة',
                        style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            color: kNavy),
                      ),
                    ),
                    IconButton(
                        onPressed: _back,
                        icon: const Icon(Icons.chevron_left, color: kNavy),
                        tooltip: 'رجوع'),
                  ],
                ),
                Text('${saved.length} أطباء محفوظون',
                    style: const TextStyle(fontSize: 13, color: kMuted)),
                const SizedBox(height: 16),
                if (saved.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Text(
                      'لا يوجد أطباء في المفضلة',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: kMuted),
                    ),
                  ),
                _CardGrid(columns: _columns, items: cards),
              ],
            ),
          ),
        ),
        _BottomNav(index: 3, onSelect: _selectNav),
      ],
    );
  }

  Widget _profileScreen() {
    return DecoratedBox(
      decoration: const BoxDecoration(color: Colors.transparent),
      child: Column(
        children: <Widget>[
          _TopBar(title: 'الملف الشخصي', onBack: _back),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 22, horizontal: 16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: <Color>[
                        Color(0xFFD6F1E6),
                        Color(0xFFCFE7F7)
                      ]),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      children: <Widget>[
                        _InitialAvatar(
                            name: _userName, size: 92, tint: Colors.white),
                        const SizedBox(height: 12),
                        Text(
                          _userName,
                          style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: kNavy),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            const Icon(Icons.phone_outlined,
                                size: 14, color: kMuted),
                            const SizedBox(width: 5),
                            Text(
                              _userPhone,
                              textDirection: TextDirection.ltr,
                              style:
                                  const TextStyle(fontSize: 12, color: kMuted),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final String? value = await _askText('تعديل الاسم',
                                initial: _userName, hint: 'الاسم الكامل');
                            if (value != null && value.isNotEmpty) {
                              setState(() => _userName = value);
                            }
                          },
                          icon: const Icon(Icons.edit_outlined, size: 16),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: kNavy,
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white),
                            minimumSize: const Size(0, 44),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24)),
                          ),
                          label: const Text('تعديل الملف الشخصي',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: kLine),
                    ),
                    child: Column(
                      children: <Widget>[
                        _SettingsRow(
                          icon: Icons.person_outline,
                          label: 'تعديل البيانات',
                          onTap: () => _toast('تم فتح تعديل البيانات'),
                        ),
                        _SettingsRow(
                          icon: Icons.notifications_none,
                          label: 'عرض جميع الإشعارات',
                          badge: '3',
                          onTap: () => _toast('تم فتح الإشعارات'),
                        ),
                        _SettingsRow(
                          icon: Icons.favorite_border,
                          label: 'الأطباء المفضلون',
                          onTap: () => _go(15),
                        ),
                        _SettingsRow(
                          icon: Icons.lock_outline,
                          label: 'تغيير كلمة المرور',
                          onTap: () => _go(3),
                        ),
                        _SettingsRow(
                          icon: Icons.language,
                          label: 'اللغة',
                          trailing: 'العربية / English',
                          onTap: () => _toast('لغة التطبيق: العربية'),
                        ),
                        _SettingsRow(
                          icon: Icons.logout,
                          label: 'تسجيل الخروج',
                          danger: true,
                          last: true,
                          onTap: () {
                            _phoneInput.clear();
                            _passwordInput.clear();
                            _replace(2);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'الإصدار 2.5.0 • متصل بـ Supabase',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: kMuted),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _medicalScreen() {
    final List<Widget> cards = <Widget>[
      for (int i = 0; i < _records.length; i++)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: cardDeco(radius: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: _records[i].tint,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.favorite_border,
                        size: 20, color: kNavy),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _records[i].title,
                      style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: kNavy),
                    ),
                  ),
                  IconButton(
                    onPressed: () async {
                      final String? value = await _askText(
                          'تعديل المعلومة الطبية',
                          hint: 'اكتب التفاصيل');
                      if (value != null && value.isNotEmpty) {
                        setState(() {
                          _records[i] = MedRecord(
                            title: _records[i].title,
                            value: value,
                            note: 'تم التعديل الآن',
                            tint: _records[i].tint,
                          );
                        });
                        _toast('تم تعديل المعلومة');
                      }
                    },
                    icon: const Icon(Icons.edit_outlined,
                        size: 18, color: kMuted),
                    tooltip: 'تعديل',
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() => _records.removeAt(i));
                      _toast('تم حذف المعلومة الطبية');
                    },
                    icon: const Icon(Icons.delete_outline,
                        size: 18, color: kDanger),
                    tooltip: 'حذف',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(_records[i].value,
                  style: const TextStyle(
                      fontSize: 13, color: kInk, height: 1.7)),
              const SizedBox(height: 4),
              Text(_records[i].note,
                  style: const TextStyle(fontSize: 11, color: kMuted)),
            ],
          ),
        ),
    ];
    return Column(
      children: <Widget>[
        _TopBar(title: 'الملف الطبي', onBack: _back),
        const Center(child: _TagPill('معلوماتك الطبية بأمان')),
        const SizedBox(height: 14),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: cardDeco(radius: 22),
                  child: Row(
                    children: <Widget>[
                      _InitialAvatar(
                          name: _userName,
                          size: 58,
                          tint: const Color(0xFFBFEDE2)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              _userName,
                              style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  color: kNavy),
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              'ID: 1245789 • آخر تحديث: 10 أكتوبر 2024',
                              style: TextStyle(fontSize: 11, color: kMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _addRecord,
                  icon: const Icon(Icons.add, size: 18),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kInkMint,
                    backgroundColor: Colors.white,
                    minimumSize: const Size(0, 52),
                    side: const BorderSide(color: kMintSoft),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  label: const Text('إضافة معلومة طبية',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
                const SizedBox(height: 14),
                _CardGrid(columns: _columns, items: cards),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: _GradientButton(
            label: 'حفظ ملفي الطبي',
            icon: Icons.check_circle_outline,
            onPressed: () => _toast('تم حفظ ملفك الطبي'),
          ),
        ),
      ],
    );
  }

  Widget _locationScreen() {
    return DecoratedBox(
      decoration: const BoxDecoration(color: Colors.transparent),
      child: Column(
        children: <Widget>[
          _TopBar(title: 'موقع العيادة', onBack: _back),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 22, horizontal: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6FBFD),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: kLine),
                    ),
                    child: Column(
                      children: <Widget>[
                        Container(
                          width: 92,
                          height: 92,
                          decoration: const BoxDecoration(
                              shape: BoxShape.circle, gradient: kBrandGrad),
                          child: const Icon(Icons.local_hospital_outlined,
                              size: 42, color: Colors.white),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'عيادة الرعاية الذكية',
                          style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: kNavy),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDFF2EC),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'طب عام • طب الأسنان • الأطفال',
                            style: TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF2E8C7B),
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF3F9),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: kLine),
                    ),
                    child: const Column(
                      children: <Widget>[
                        _LocationRow(
                          icon: Icons.location_on_outlined,
                          label: 'العنوان',
                          value: 'حي المروج، شارع الملك فهد، الرياض 12333',
                        ),
                        Divider(height: 1, color: Color(0xFFD9E8EF)),
                        _LocationRow(
                          icon: Icons.schedule,
                          label: 'ساعات العمل',
                          value: 'السبت - الخميس: 9:00 ص - 9:00 م',
                        ),
                        Divider(height: 1, color: Color(0xFFD9E8EF)),
                        _LocationRow(
                          icon: Icons.phone_outlined,
                          label: 'رقم التواصل',
                          value: '+966 11 234 5678',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _GradientButton(
                    label: 'فتح الخريطة',
                    icon: Icons.map_outlined,
                    onPressed: () =>
                        _toast('موقع العيادة: حي المروج، شارع الملك فهد'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _SoftButton(
                          label: 'واتساب',
                          icon: Icons.chat_bubble_outline,
                          onPressed: () =>
                              _toast('رقم واتساب العيادة: +966 11 234 5678'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _SoftButton(
                          label: 'الاتصال بالعيادة',
                          icon: Icons.call_outlined,
                          onPressed: () =>
                              _toast('رقم العيادة: +966 11 234 5678'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'يمكنك مشاركة الموقع أو الحصول على الاتجاهات بسهولة',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: kMuted),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _supportScreen() {
    return DecoratedBox(
      decoration: const BoxDecoration(color: Colors.transparent),
      child: Column(
        children: <Widget>[
          _TopBar(title: 'الدعم - تواصل مع العيادة', onBack: _back),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Text(
                    'نحن هنا لمساعدتك. تواصل معنا لأي استفسار أو مساعدة',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12.5, color: kMuted, height: 1.7),
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: Container(
                      width: 130,
                      height: 130,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(colors: <Color>[
                          Color(0xFFD9F2E8),
                          Color(0xFFCFE7F7)
                        ]),
                      ),
                      child: const Icon(Icons.support_agent,
                          size: 62, color: kNavy),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: kLine),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const Text(
                          'اكتب مشكلتك',
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: kNavy),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _supportInput,
                          maxLines: 4,
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(fontSize: 13, color: kNavy),
                          decoration: InputDecoration(
                            hintText: 'اكتب مشكلتك هنا...',
                            hintStyle:
                                const TextStyle(fontSize: 12, color: kMuted),
                            filled: true,
                            fillColor: kField,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _GradientButton(
                          label: 'إرسال رسالتك',
                          icon: Icons.send,
                          onPressed: _sendSupport,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'أو تواصل معنا مباشرة',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700, color: kNavy),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _SoftButton(
                          label: 'واتساب',
                          icon: Icons.chat_bubble_outline,
                          onPressed: () =>
                              _toast('رقم واتساب العيادة: +966 11 234 5678'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _SoftButton(
                          label: 'اتصل بنا',
                          icon: Icons.call_outlined,
                          onPressed: () =>
                              _toast('رقم العيادة: +966 11 234 5678'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'ساعات الدعم: يوميًا 9:00 صباحًا - 9:00 مساءً',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: kMuted),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

BoxDecoration cardDeco({double radius = 24, Color color = Colors.white}) {
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    boxShadow: const <BoxShadow>[
      BoxShadow(color: Color(0x140F2E45), blurRadius: 20, offset: Offset(0, 8)),
    ],
  );
}

class _GradientButton extends StatelessWidget {
  const _GradientButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.danger = false,
    this.gradient = false,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool danger;
  final bool gradient;

  @override
  Widget build(BuildContext context) {
    final List<Color> colors = danger
        ? const <Color>[Color(0xFFE0607A), Color(0xFFD6455D)]
        : gradient
            ? const <Color>[Color(0xFF00B389), Color(0xFF3FA9C9)]
            : const <Color>[kCta, kCtaDark];
    return SizedBox(
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors),
          borderRadius: BorderRadius.circular(18),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color:
                  danger ? const Color(0x33D6455D) : const Color(0x3D00A87E),
              blurRadius: 18,
              offset: const Offset(0, 9),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onPressed,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (icon != null) ...<Widget>[
                    Icon(icon, color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SoftButton extends StatelessWidget {
  const _SoftButton({required this.label, required this.onPressed, this.icon});

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: kNavy,
          backgroundColor: Colors.white,
          side: const BorderSide(color: kMintSoft),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 18, color: kNavy),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700, color: kNavy),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallButton extends StatelessWidget {
  const _SmallButton({required this.label, required this.color, this.onPressed});

  final String label;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          disabledForegroundColor: kLine,
          side: BorderSide(color: onPressed == null ? kLine : color),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.right,
      style: const TextStyle(
          fontSize: 13, fontWeight: FontWeight.w700, color: kNavy),
    );
  }
}

class _RoundedField extends StatelessWidget {
  const _RoundedField({
    required this.controller,
    required this.hint,
    this.icon,
    this.obscure = false,
    this.keyboardType,
    this.ltr = false,
  });

  final TextEditingController controller;
  final String hint;
  final IconData? icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: kField,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFCDE5EA)),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        textDirection: ltr ? TextDirection.ltr : TextDirection.rtl,
        textAlign: TextAlign.right,
        style: const TextStyle(fontSize: 14, color: kNavy),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 13, color: kMuted),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          suffixIcon: icon == null ? null : Icon(icon, size: 20, color: kMint),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField(
      {required this.controller, required this.hint, this.onSubmitted});

  final TextEditingController controller;
  final String hint;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFCFE7EC)),
      ),
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        onSubmitted: (String value) => onSubmitted?.call(),
        style: const TextStyle(fontSize: 13, color: kNavy),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 12.5, color: kMuted),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          prefixIcon: IconButton(
            onPressed: onSubmitted,
            icon: const Icon(Icons.search, color: kMuted, size: 20),
            tooltip: 'بحث',
          ),
        ),
      ),
    );
  }
}

class _SpecialtyTile extends StatelessWidget {
  const _SpecialtyTile({
    required this.label,
    required this.icon,
    required this.tint,
    required this.ink,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color tint;
  final Color ink;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 84,
        decoration: BoxDecoration(
          color: selected ? kCta : tint,
          borderRadius: BorderRadius.circular(20),
          boxShadow: selected
              ? const <BoxShadow>[
                  BoxShadow(
                      color: Color(0x3D00A87E),
                      blurRadius: 14,
                      offset: Offset(0, 6))
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: 24, color: selected ? Colors.white : ink),
            const SizedBox(height: 7),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: selected ? kMint : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border:
              Border.all(color: selected ? kMint : const Color(0xFFCFE7EC)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 15, color: selected ? Colors.white : kNavy),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : kNavy,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InitialAvatar extends StatelessWidget {
  const _InitialAvatar(
      {required this.name, required this.size, required this.tint});

  final String name;
  final double size;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final String bare = name.startsWith('د. ') ? name.substring(3) : name;
    final String initial = bare.isEmpty ? '؟' : bare.substring(0, 1);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tint,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: size * 0.06),
        boxShadow: const <BoxShadow>[
          BoxShadow(
              color: Color(0x1A0F2E45), blurRadius: 12, offset: Offset(0, 4)),
        ],
      ),
      child: Text(
        initial,
        style: TextStyle(
          fontSize: size * 0.40,
          fontWeight: FontWeight.w800,
          color: kNavy,
        ),
      ),
    );
  }
}

class _Stars extends StatelessWidget {
  const _Stars({required this.rating, this.size = 15});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 1; i <= 5; i++)
          Icon(
            rating >= i
                ? Icons.star_rounded
                : rating >= i - 0.5
                    ? Icons.star_half_rounded
                    : Icons.star_border_rounded,
            size: size,
            color: kGold,
          ),
      ],
    );
  }
}

class _DoctorCard extends StatelessWidget {
  const _DoctorCard({
    required this.doctor,
    required this.favorite,
    required this.onFavorite,
    required this.onTap,
  });

  final Doctor doctor;
  final bool favorite;
  final VoidCallback onFavorite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: cardDeco(),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _InitialAvatar(name: doctor.name, size: 62, tint: doctor.tint),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      doctor.name,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: kNavy),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: <Widget>[
                        const Icon(Icons.location_on_outlined,
                            size: 13, color: kMuted),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            '${doctor.specialty} • ${doctor.clinic.split(' • ').first}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                const TextStyle(fontSize: 11.5, color: kMuted),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: <Widget>[
                        _Stars(
                            rating: double.parse(doctor.rating), size: 14),
                        const SizedBox(width: 5),
                        Text(
                          '${doctor.rating} (${doctor.reviews} تقييم)',
                          style: const TextStyle(fontSize: 11, color: kMuted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: kTileMint,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(Icons.bookmark_border,
                              size: 12, color: kInkMint),
                          const SizedBox(width: 4),
                          Text(
                            '${doctor.availability} • من 1:00 م',
                            style: const TextStyle(
                                fontSize: 10.5,
                                color: kInkMint,
                                fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: kTileBlue,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: onFavorite,
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(
                      favorite ? Icons.bookmark : Icons.bookmark_border,
                      color: kInkBlue,
                      size: 21,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.doctor,
    required this.favorite,
    required this.onFavorite,
    required this.onTap,
    required this.onBook,
  });

  final Doctor doctor;
  final bool favorite;
  final VoidCallback onFavorite;
  final VoidCallback onTap;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _InitialAvatar(name: doctor.name, size: 58, tint: doctor.tint),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            doctor.name,
                            style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: kNavy),
                          ),
                        ),
                        InkWell(
                          onTap: onFavorite,
                          borderRadius: BorderRadius.circular(20),
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Icon(
                              favorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              size: 20,
                              color: favorite ? kDanger : kMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      doctor.specialty,
                      style: const TextStyle(fontSize: 12, color: kMuted),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: <Widget>[
                        _Stars(
                            rating: double.parse(doctor.rating), size: 13),
                        const SizedBox(width: 5),
                        Text(
                          '${doctor.rating} (${doctor.reviews})',
                          style: const TextStyle(fontSize: 11, color: kMuted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Flexible(
                  child: _MiniTag(
                      text: doctor.availability,
                      tint: kTileMint,
                      ink: kInkMint)),
              const SizedBox(width: 6),
              Flexible(
                  child: _MiniTag(
                      text: doctor.clinic, tint: kTileBlue, ink: kInkBlue)),
              const SizedBox(width: 6),
              _MiniTag(text: doctor.price, tint: kTileBlue, ink: kInkBlue),
              const SizedBox(width: 8),
              SizedBox(
                height: 40,
                child: ElevatedButton(
                  onPressed: onBook,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kCta,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('حجز الآن',
                      style: TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 12.5)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  const _MiniTag({required this.text, required this.tint, required this.ink});

  final String text;
  final Color tint;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration:
          BoxDecoration(color: tint, borderRadius: BorderRadius.circular(10)),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
            fontSize: 10.5, color: ink, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _PayBadge extends StatelessWidget {
  const _PayBadge({required this.method});

  final String method;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String letter;
    IconData? icon;
    switch (method) {
      case 'نقدي':
        bg = kTileMint;
        fg = kInkMint;
        letter = '';
        icon = Icons.payments_outlined;
        break;
      case 'فودافون كاش':
        bg = const Color(0xFFE60000);
        fg = Colors.white;
        letter = 'V';
        break;
      case 'فوري':
        bg = const Color(0xFFFFC300);
        fg = Colors.white;
        letter = 'F';
        break;
      case 'إنستا باي':
        bg = const Color(0xFF7B2FBE);
        fg = Colors.white;
        letter = 'I';
        break;
      default:
        bg = kTileBlue;
        fg = kInkBlue;
        letter = '';
        icon = Icons.credit_card;
    }
    return Container(
      width: 42,
      height: 42,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: icon != null
          ? Icon(icon, color: fg, size: 21)
          : Text(
              letter,
              style: TextStyle(
                  color: fg, fontSize: 17, fontWeight: FontWeight.w900),
            ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  static const List<String> _labels = <String>[
    'الرئيسية',
    'المواعيد',
    'الرسائل',
    'حسابي'
  ];
  static const List<IconData> _icons = <IconData>[
    Icons.home_outlined,
    Icons.calendar_month_outlined,
    Icons.chat_bubble_outline,
    Icons.person_outline,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: <BoxShadow>[
          BoxShadow(
              color: Color(0x140F2E45), blurRadius: 18, offset: Offset(0, -6))
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: <Widget>[
            for (int i = 0; i < _labels.length; i++)
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => onSelect(i),
                  child: Container(
                    height: 52,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: index == i ? kCta : Colors.transparent,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(_icons[i],
                            size: 21,
                            color: index == i ? Colors.white : kMuted),
                        const SizedBox(height: 3),
                        Text(
                          _labels[i],
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: index == i
                                ? FontWeight.w800
                                : FontWeight.w500,
                            color: index == i ? Colors.white : kMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CardGrid extends StatelessWidget {
  const _CardGrid({required this.items, required this.columns});

  final List<Widget> items;
  final int columns;
  final double spacing = 14;

  @override
  Widget build(BuildContext context) {
    if (columns <= 1) {
      return Column(
        children: <Widget>[
          for (final Widget item in items)
            Padding(padding: EdgeInsets.only(bottom: spacing), child: item),
        ],
      );
    }
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double w = (c.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: <Widget>[
            for (final Widget item in items) SizedBox(width: w, child: item),
          ],
        );
      },
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
      child: Row(
        children: <Widget>[
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_forward, color: kNavy),
            tooltip: 'رجوع',
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w800, color: kNavy),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFDDF2EA),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
            fontSize: 11.5,
            color: Color(0xFF2E8C7B),
            fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 17, color: const Color(0xFF4F8BA8)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 12.5, color: kNavy, height: 1.6),
          ),
        ),
      ],
    );
  }
}

class _InvoiceRow extends StatelessWidget {
  const _InvoiceRow(
      {required this.label, required this.value, this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: bold ? 15 : 13,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
              color: bold ? kNavy : kInk,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 17 : 13,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            color: bold ? kMint : kInk,
          ),
        ),
      ],
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.caption,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: 19, color: iconColor),
            const SizedBox(width: 5),
            Text(
              value,
              style: const TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w800, color: kNavy),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          caption,
          style: const TextStyle(fontSize: 11, color: kMuted),
        ),
      ],
    );
  }
}

class _ChoiceBox extends StatelessWidget {
  const _ChoiceBox({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 58,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? kCta : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? kCta : kLine),
          boxShadow: selected
              ? const <BoxShadow>[
                  BoxShadow(
                      color: Color(0x3300A87E),
                      blurRadius: 14,
                      offset: Offset(0, 6))
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: 19, color: selected ? Colors.white : kNavy),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : kNavy,
              ),
            ),
            if (selected) ...<Widget>[
              const SizedBox(width: 6),
              const Icon(Icons.check_circle, size: 17, color: Colors.white),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({
    required this.icon,
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF3F9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 19, color: const Color(0xFF4F8BA8)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: const TextStyle(fontSize: 11, color: kMuted),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: highlight ? kMint : kNavy,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
    this.trailing,
    this.danger = false,
    this.last = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? badge;
  final String? trailing;
  final bool danger;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: <Widget>[
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: danger
                        ? const Color(0xFFFBE3E7)
                        : const Color(0xFFE3F2EE),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 19, color: danger ? kDanger : kNavy),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: danger ? kDanger : kNavy,
                    ),
                  ),
                ),
                if (badge != null)
                  Container(
                    margin: const EdgeInsets.only(left: 6),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: kDanger,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      badge!,
                      style: const TextStyle(
                          fontSize: 10,
                          color: Colors.white,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                if (trailing != null)
                  Text(
                    trailing!,
                    style: const TextStyle(fontSize: 11, color: kMuted),
                  ),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_left, size: 18, color: kMuted),
              ],
            ),
          ),
        ),
        if (!last)
          const Divider(height: 1, indent: 14, endIndent: 14, color: kLine),
      ],
    );
  }
}

class _LocationRow extends StatelessWidget {
  const _LocationRow(
      {required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 20, color: kMint),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w800, color: kNavy),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                      fontSize: 12, color: kMuted, height: 1.6),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

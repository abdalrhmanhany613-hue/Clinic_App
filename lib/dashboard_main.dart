import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_config.dart';

// ---------- Settings ----------
const table = 'appointments';

// Column names: change these if your table uses different ones.
const cId = 'id';
const cDate = 'appointment_date';
const cTime = 'appointment_time';
const cNotes = 'notes';
const cStatus = 'status';

const clinicName = 'عيادتي الذكية — Al-Shifa Clinic';
const doctorName = 'لوحة تحكم العيادة';
const doctorSpecialty = 'إدارة المواعيد والحجوزات المباشرة';

const teal = Color(0xFF0F9D9A);
const softBlue = Color(0xFFE6F3FA);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseKey);
  runApp(const DoctorApp());
}

class DoctorApp extends StatelessWidget {
  const DoctorApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Doctor Dashboard',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: teal,
          scaffoldBackgroundColor: const Color(0xFFF4F9FB),
        ),
        home: const DashboardPage(),
      );
}

// Single status mapping: DB values (English) <-> Arabic labels used in the patient app.
class AppStatus {
  static const pending = 'pending';
  static const confirmed = 'confirmed';
  static const cancelled = 'cancelled';

  static const _arToDb = {
    'قيد الانتظار': pending,
    'مؤكد': confirmed,
    'ملغي': cancelled,
  };
  static const _dbToAr = {
    pending: 'قيد الانتظار',
    confirmed: 'مؤكد',
    cancelled: 'ملغي',
  };
  static const _dbToEn = {
    pending: 'Pending',
    confirmed: 'Confirmed',
    cancelled: 'Cancelled',
  };

  /// Accepts a DB value or an Arabic label and returns the DB value.
  static String fromAny(dynamic s) {
    final v = (s ?? pending).toString().trim();
    if (_arToDb.containsKey(v)) return _arToDb[v]!;
    final l = v.toLowerCase();
    if (l == 'canceled') return cancelled;
    return _dbToEn.containsKey(l) ? l : pending;
  }

  static String ar(String db) => _dbToAr[db] ?? _dbToAr[pending]!;
  static String en(String db) => _dbToEn[db] ?? _dbToEn[pending]!;
}

String norm(dynamic s) => AppStatus.fromAny(s);

Color statusColor(String s) => switch (s) {
      'confirmed' => const Color(0xFF17803D),
      'cancelled' => const Color(0xFFC0392B),
      _ => const Color(0xFFB7791F),
    };

String fmtDate(dynamic d) {
  final x = DateTime.tryParse('$d');
  if (x == null) return '$d';
  const m = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  return '${x.day} ${m[x.month - 1]} ${x.year}';
}

String fmtTime(dynamic t) {
  final m = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch('${t ?? ''}');
  if (m == null) return '${t ?? ''}';
  final h = int.parse(m.group(1)!);
  return '${h % 12 == 0 ? 12 : h % 12}:${m.group(2)} ${h >= 12 ? 'PM' : 'AM'}';
}

bool isToday(dynamic d) {
  final x = DateTime.tryParse('$d');
  final n = DateTime.now();
  return x != null && x.year == n.year && x.month == n.month && x.day == n.day;
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _client = Supabase.instance.client;
  final _search = TextEditingController();
  late final Stream<List<Map<String, dynamic>>> _stream;
  StreamSubscription<List<Map<String, dynamic>>>? _sub;
  final Map<dynamic, String> _overrides = {};
  final Set<dynamic> _busy = {};
  String _filter = 'all';
  Map<dynamic, String> _patientNames = {};
  Map<dynamic, String> _doctorNames = {};

  @override
  void initState() {
    super.initState();
    _stream = _client.from(table).stream(primaryKey: [cId]).asBroadcastStream();
    _sub = _stream.listen((_) => _loadLookups(), onError: (_) {});
    _search.addListener(() => setState(() {}));
    _loadLookups();
  }

  Future<void> _loadLookups() async {
    try {
      final patientsRows = await _client.from('patients').select('id,name');
      final doctorsRows = await _client.from('doctors').select('id,name');
      if (!mounted) return;
      setState(() {
        _patientNames = {for (final p in patientsRows) p['id']: '${p['name']}'};
        _doctorNames = {for (final d in doctorsRows) d['id']: '${d['name']}'};
      });
    } catch (_) {}
  }

  String _patientOf(Map<String, dynamic> r) =>
      _patientNames[r['patient_id']] ?? 'Unnamed patient';

  String _doctorOf(Map<String, dynamic> r) =>
      _doctorNames[r['doctor_id']] ?? 'Doctor #${r['doctor_id'] ?? '-'}';

  @override
  void dispose() {
    _sub?.cancel();
    _search.dispose();
    super.dispose();
  }

  String _statusOf(Map<String, dynamic> r) =>
      _overrides[r[cId]] ?? norm(r[cStatus]);

  Future<void> _setStatus(Map<String, dynamic> r, String status) async {
    final id = r[cId];
    setState(() => _busy.add(id));
    try {
      final out =
          await _client.from(table).update({cStatus: status}).eq(cId, id).select();
      if (out.isEmpty) {
        throw 'No row was updated. Check the UPDATE policy (RLS) on the table.';
      }
      _overrides[id] = status;
      _toast(status == AppStatus.confirmed
          ? 'Appointment confirmed'
          : 'Appointment cancelled');
    } catch (e) {
      _toast('Update failed: $e');
    } finally {
      if (mounted) setState(() => _busy.remove(id));
    }
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
          SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<List<Map<String, dynamic>>>(
          stream: _stream,
          builder: (context, snap) {
            final rows = <Map<String, dynamic>>[...(snap.data ?? const [])]
              ..sort((a, b) =>
                  '${a[cDate]} ${a[cTime]}'.compareTo('${b[cDate]} ${b[cTime]}'));
            int count(String s) => rows.where((r) => _statusOf(r) == s).length;
            final q = _search.text.trim().toLowerCase();
            final list = rows
                .where((r) =>
                    (_filter == 'all' || _statusOf(r) == _filter) &&
                    (_patientOf(r).toLowerCase().contains(q) ||
                        _doctorOf(r).toLowerCase().contains(q)))
                .toList();

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _header(),
                    const SizedBox(height: 16),
                    Wrap(spacing: 14, runSpacing: 14, children: [
                      _stat(
                          'Appointments today',
                          rows.where((r) => isToday(r[cDate])).length,
                          teal),
                      _stat('Pending', count('pending'), statusColor('pending')),
                      _stat('Confirmed', count('confirmed'),
                          statusColor('confirmed')),
                      _stat('Cancelled', count('cancelled'),
                          statusColor('cancelled')),
                    ]),
                    const SizedBox(height: 16),
                    _panel(snap, list, rows.isEmpty),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _header() => Card(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFFDBE9EE))),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 14,
            spacing: 16,
            children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                      color: teal, borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.local_hospital, color: Colors.white),
                ),
                const SizedBox(width: 14),
                const Text(clinicName,
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              ]),
              Row(mainAxisSize: MainAxisSize.min, children: [
                const CircleAvatar(
                  backgroundColor: softBlue,
                  foregroundColor: teal,
                  child: Icon(Icons.person),
                ),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text(doctorName,
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  Text(doctorSpecialty,
                      style: TextStyle(color: Colors.blueGrey.shade600)),
                ]),
              ]),
            ],
          ),
        ),
      );

  Widget _stat(String label, int value, Color accent) => Container(
        width: 230,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border(left: BorderSide(color: accent, width: 5)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(color: Colors.blueGrey.shade600)),
          Text('$value',
              style:
                  const TextStyle(fontSize: 32, fontWeight: FontWeight.w700)),
        ]),
      );

  Widget _panel(AsyncSnapshot<List<Map<String, dynamic>>> snap,
      List<Map<String, dynamic>> list, bool noData) {
    return Card(
      elevation: 0,
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFFDBE9EE))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final f in const [
                  'all',
                  'pending',
                  'confirmed',
                  'cancelled'
                ])
                  ChoiceChip(
                    label: Text(f == 'all' ? 'All' : AppStatus.en(f)),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                SizedBox(
                  width: 280,
                  child: TextField(
                    controller: _search,
                    decoration: InputDecoration(
                      hintText: 'Search patient or doctor',
                      prefixIcon: const Icon(Icons.search),
                      isDense: true,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ]),
        ),
        const Divider(height: 1),
        if (snap.hasError)
          _message(
              'Could not load appointments: ${snap.error}\nCheck the table name, columns and the SELECT policy (RLS).',
              error: true)
        else if (snap.connectionState == ConnectionState.waiting)
          _message('Loading appointments…')
        else if (list.isEmpty)
          _message(noData
              ? 'No appointments yet.'
              : 'No appointments match this filter.')
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 860),
              child: DataTable(
                headingRowColor:
                    const WidgetStatePropertyAll(Color(0xFFF4F9FB)),
                columns: const [
                  DataColumn(label: Text('Patient')),
                  DataColumn(label: Text('Doctor')),
                  DataColumn(label: Text('Date')),
                  DataColumn(label: Text('Time')),
                  DataColumn(label: Text('Reason / notes')),
                  DataColumn(label: Text('Status')),
                  DataColumn(label: Text('Actions')),
                ],
                rows: [for (final r in list) _row(r)],
              ),
            ),
          ),
      ]),
    );
  }

  DataRow _row(Map<String, dynamic> r) {
    final st = _statusOf(r);
    final busy = _busy.contains(r[cId]);
    return DataRow(cells: [
      DataCell(Text(_patientOf(r),
          style: const TextStyle(fontWeight: FontWeight.w600))),
      DataCell(Text(_doctorOf(r))),
      DataCell(Text(fmtDate(r[cDate]))),
      DataCell(Text(fmtTime(r[cTime]))),
      DataCell(ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 220),
        child: Text('${r[cNotes] ?? '–'}', overflow: TextOverflow.ellipsis),
      )),
      DataCell(Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 3),
        decoration: BoxDecoration(
          color: statusColor(st).withValues(alpha: .12),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(AppStatus.en(st),
            style: TextStyle(
                color: statusColor(st), fontWeight: FontWeight.w600)),
      )),
      DataCell(Row(mainAxisSize: MainAxisSize.min, children: [
        FilledButton(
          onPressed: busy || st == 'confirmed'
              ? null
              : () => _setStatus(r, AppStatus.confirmed),
          child: const Text('Confirm'),
        ),
        const SizedBox(width: 8),
        FilledButton.tonal(
          style: FilledButton.styleFrom(
              foregroundColor: statusColor('cancelled')),
          onPressed: busy || st == 'cancelled'
              ? null
              : () => _setStatus(r, AppStatus.cancelled),
          child: const Text('Cancel'),
        ),
      ])),
    ]);
  }

  Widget _message(String text, {bool error = false}) => Padding(
        padding: const EdgeInsets.all(40),
        child: Center(
          child: Text(text,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: error
                      ? statusColor('cancelled')
                      : Colors.blueGrey.shade600)),
        ),
      );
}

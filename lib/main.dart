import 'package:flutter/material.dart';

void main() {
  runApp(const LucaApp());
}

class LucaApp extends StatelessWidget {
  const LucaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LUCA831 Sample',
      theme: ThemeData(useMaterial3: true),
      home: const FacilityListPage(),
    );
  }
}

/// 데모용 시설 데이터
class Facility {
  final String id;
  final String name;
  final String subtitle;
  final TimeOfDay open;
  final TimeOfDay close;

  const Facility({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.open,
    required this.close,
  });
}

const _facilities = <Facility>[
  Facility(
    id: 'rooftop_pool',
    name: '루프탑 수영장',
    subtitle: '09:00 ~ 21:00',
    open: TimeOfDay(hour: 9, minute: 0),
    close: TimeOfDay(hour: 21, minute: 0),
  ),
  Facility(
    id: 'gym',
    name: '지하1층 헬스장',
    subtitle: '06:00 ~ 23:00',
    open: TimeOfDay(hour: 6, minute: 0),
    close: TimeOfDay(hour: 23, minute: 0),
  ),
  Facility(
    id: 'meeting_room',
    name: '지하1층 회의실',
    subtitle: '09:00 ~ 22:00',
    open: TimeOfDay(hour: 9, minute: 0),
    close: TimeOfDay(hour: 22, minute: 0),
  ),
  Facility(
    id: 'screen_golf',
    name: '지하1층 스크린골프',
    subtitle: '10:00 ~ 22:00',
    open: TimeOfDay(hour: 10, minute: 0),
    close: TimeOfDay(hour: 22, minute: 0),
  ),
];

class FacilityListPage extends StatelessWidget {
  const FacilityListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('시설 목록 (오프라인 데모)')),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _facilities.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final f = _facilities[index];
          return ListTile(
            title: Text(f.name),
            subtitle: Text(f.subtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => BookingPage(facility: f),
              ));
            },
          );
        },
      ),
    );
  }
}

class BookingPage extends StatefulWidget {
  const BookingPage({super.key, required this.facility});
  final Facility facility;

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  DateTime _selectedDate = DateTime.now();
  late List<_Slot> _slots;

  @override
  void initState() {
    super.initState();
    _slots = _generateSlots(_selectedDate, widget.facility);
  }

  List<_Slot> _generateSlots(DateTime date, Facility f) {
    // 60분 단위 슬롯 생성
    final start = DateTime(
      date.year,
      date.month,
      date.day,
      f.open.hour,
      f.open.minute,
    );
    final end = DateTime(
      date.year,
      date.month,
      date.day,
      f.close.hour,
      f.close.minute,
    );
    final slots = <_Slot>[];
    var cursor = start;
    while (cursor.isBefore(end)) {
      final next = cursor.add(const Duration(minutes: 60));
      if (next.isAfter(end)) break;
      slots.add(_Slot(begin: cursor, end: next));
      cursor = next;
    }
    return slots;
  }

  String _fmt(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 0)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      initialDate: _selectedDate,
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _selectedDate.hour,
          _selectedDate.minute,
        );
        _slots = _generateSlots(_selectedDate, widget.facility);
      });
    }
  }

  void _book(_Slot s) {
    final msg =
        '[${widget.facility.name}] ${_fmt(s.begin)} ~ ${_fmt(s.end)} 예약됨 (데모)';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.facility.name} 예약')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Text(
                  '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_month),
                  label: const Text('날짜 변경'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              itemCount: _slots.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final s = _slots[i];
                return ListTile(
                  title: Text('${_fmt(s.begin)} ~ ${_fmt(s.end)}'),
                  subtitle: const Text('1시간 / 동반인 옵션(데모)'),
                  trailing: FilledButton(
                    onPressed: () => _book(s),
                    child: const Text('예약'),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Slot {
  final DateTime begin;
  final DateTime end;
  const _Slot({required this.begin, required this.end});
}

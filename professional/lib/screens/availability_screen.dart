import 'package:flutter/material.dart';
import '../services/session.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';

class AvailabilityScreen extends StatefulWidget {
  const AvailabilityScreen({super.key});
  @override State<AvailabilityScreen> createState() => _AvailabilityScreenState();
}
class _AvailabilityScreenState extends State<AvailabilityScreen> {
  final _days = <int>{1,2,3,4,5};
  TimeOfDay _start = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 17, minute: 0);
  int _slot = 30;
  bool _accepting = true;
  bool _saving = false;
  bool _loaded = false;

  String _fmt(TimeOfDay t) => '${t.hour.toString().padLeft(2,'0')}:${t.minute.toString().padLeft(2,'0')}';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    SessionService().profile().then((snap) {
      final m = snap.data() ?? {};
      final av = Map<String, dynamic>.from(m['availability'] ?? {});
      final days = (av['days'] as List?)?.map((e)=>int.tryParse('$e') ?? 0).where((e)=>e>0).toSet();
      if (days != null && days.isNotEmpty) _days..clear()..addAll(days);
      final st = (av['startTime'] ?? '').toString().split(':');
      final en = (av['endTime'] ?? '').toString().split(':');
      if (st.length==2) _start = TimeOfDay(hour:int.parse(st[0]), minute:int.parse(st[1]));
      if (en.length==2) _end = TimeOfDay(hour:int.parse(en[0]), minute:int.parse(en[1]));
      _slot = int.tryParse('${av['slotMinutes'] ?? 30}') ?? 30;
      _accepting = m['acceptingBookings'] != false;
      if (mounted) setState((){});
    });
  }

  Future<void> _pickStart() async { final v = await showTimePicker(context: context, initialTime: _start); if (v!=null) setState(()=>_start=v); }
  Future<void> _pickEnd() async { final v = await showTimePicker(context: context, initialTime: _end); if (v!=null) setState(()=>_end=v); }

  Future<void> _save() async {
    setState(()=>_saving=true);
    await SessionService().saveProfile({
      'acceptingBookings': _accepting,
      'availability': {
        'days': _days.toList()..sort(),
        'startTime': _fmt(_start),
        'endTime': _fmt(_end),
        'slotMinutes': _slot,
      },
    });
    if (mounted) { setState(()=>_saving=false); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Availability saved.'))); }
  }

  @override
  Widget build(BuildContext context) {
    const names = {1:'Mon',2:'Tue',3:'Wed',4:'Thu',5:'Fri',6:'Sat',7:'Sun'};
    return SafeArea(child: ListView(padding: const EdgeInsets.all(20), children:[
      Text('Availability', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 6),
      const Text('Set real working days and time slots for patient booking.'),
      const SizedBox(height: 16),
      AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        SwitchListTile.adaptive(contentPadding: EdgeInsets.zero, title: const Text('Accepting bookings'), subtitle: const Text('Turn off when you are unavailable.'), value: _accepting, onChanged: (v)=>setState(()=>_accepting=v)),
        const Divider(),
        const SizedBox(height: 8),
        const Text('Working days', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: names.entries.map((e){
          final on = _days.contains(e.key);
          return FilterChip(label: Text(e.value), selected: on, onSelected: (v)=>setState(()=> v?_days.add(e.key):_days.remove(e.key)), selectedColor: AppColors.tealTint, checkmarkColor: AppColors.primary);
        }).toList()),
        const SizedBox(height: 16),
        Row(children:[
          Expanded(child: OutlinedButton(onPressed: _pickStart, child: Text('Start: ${_fmt(_start)}'))),
          const SizedBox(width: 10),
          Expanded(child: OutlinedButton(onPressed: _pickEnd, child: Text('End: ${_fmt(_end)}'))),
        ]),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(value: _slot, decoration: fieldDeco('Slot minutes'), items: const [15,30,45,60].map((m)=>DropdownMenuItem(value:m,child:Text('$m minutes'))).toList(), onChanged:(v)=>setState(()=>_slot=v!)),
        const SizedBox(height: 18),
        PrimaryBtn(label: 'Save availability', loading: _saving, icon: Icons.save_rounded, onPressed: _save),
      ])),
    ]));
  }
}

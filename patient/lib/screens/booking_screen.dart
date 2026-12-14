import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/session.dart';
import '../services/native_bridge.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';

class BookingScreen extends StatefulWidget {
  final String proId;
  final Map<String, dynamic> pro;
  const BookingScreen({super.key, required this.proId, required this.pro});
  @override State<BookingScreen> createState() => _BookingScreenState();
}
class _BookingScreenState extends State<BookingScreen> {
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  String? _slot;
  final _notes = TextEditingController();
  final _address = TextEditingController();
  String _forWhom = 'Myself';
  final _familyName = TextEditingController();
  bool _emergency = false;
  bool _saving = false; String? _error;

  List<DateTime> get _days => List.generate(14, (i)=>DateTime.now().add(Duration(days:i)));
  String _d(DateTime d) => '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';

  List<String> get _slots {
    final av = Map<String, dynamic>.from(widget.pro['availability'] ?? {});
    final start = (av['startTime'] ?? '09:00').toString();
    final end = (av['endTime'] ?? '17:00').toString();
    final step = int.tryParse('${av['slotMinutes'] ?? 30}') ?? 30;
    final offDays = ((av['days'] as List?) ?? [1,2,3,4,5,6,7]).map((e)=>int.tryParse('$e')??0).toSet();
    if (!offDays.contains(_date.weekday)) return [];
    int toMin(String t){ final p=t.split(':'); return int.parse(p[0])*60 + int.parse(p[1]); }
    String fromMin(int m)=>'${(m~/60).toString().padLeft(2,'0')}:${(m%60).toString().padLeft(2,'0')}';
    final out=<String>[]; for(int m=toMin(start); m+step<=toMin(end); m+=step){ out.add(fromMin(m)); }
    return out;
  }

  Future<void> _book() async {
    if (_slot == null) { setState(()=>_error='Select a time slot.'); return; }
    if (_address.text.trim().isEmpty) { setState(()=>_error='Enter visit address.'); return; }
    if (_emergency) { setState(()=>_error='This is not an emergency service. Please call 1122 now.'); return; }
    setState((){_saving=true;_error=null;});
    try {
      final user = SessionService().user!;
      final patientSnap = await FirebaseFirestore.instance.collection('patients').doc(user.uid).get();
      final p = patientSnap.data() ?? {};
      final dateStr = _d(_date);
      final bookingId = 'HG-${DateTime.now().millisecondsSinceEpoch}';
      final ref = FirebaseFirestore.instance.collection('appointments').doc();
      final lockId = '${widget.proId}_${dateStr}_${_slot!.replaceAll(':','')}';
      final lockRef = FirebaseFirestore.instance.collection('slotLocks').doc(lockId);
      final forWhomName = _forWhom == 'Myself' ? (p['fullName'] ?? 'Patient').toString() : _familyName.text.trim();
      if (_forWhom != 'Myself' && forWhomName.isEmpty) throw Exception('Enter family member name.');
      await FirebaseFirestore.instance.runTransaction((tx) async {
        final lock = await tx.get(lockRef);
        if (lock.exists) throw Exception('This slot was just booked. Please choose another.');
        tx.set(lockRef, {'appointmentId': ref.id, 'professionalId': widget.proId, 'date': dateStr, 'slotTime': _slot, 'createdAt': FieldValue.serverTimestamp()});
        tx.set(ref, {
          'id': ref.id, 'bookingId': bookingId,
          'patientId': user.uid, 'patientName': p['fullName'] ?? 'Patient', 'patientPhone': p['phone'] ?? user.phoneNumber,
          'professionalId': widget.proId, 'professionalName': widget.pro['fullName'] ?? 'Professional', 'professionalPhone': widget.pro['phone'],
          'date': dateStr, 'slotTime': _slot, 'status': 'PENDING',
          'notes': _notes.text.trim(), 'address': _address.text.trim(), 'city': p['city'] ?? widget.pro['city'],
          'forWhom': _forWhom, 'forWhomName': forWhomName,
          'createdAt': FieldValue.serverTimestamp(), 'updatedAt': FieldValue.serverTimestamp(),
          'statusHistory': [{'status':'PENDING','at':DateTime.now().millisecondsSinceEpoch,'by':user.uid}],
        });
        final notifRef = FirebaseFirestore.instance.collection('notifications').doc();
        tx.set(notifRef, {'id': notifRef.id, 'toUid': widget.proId, 'title':'New booking request', 'body':'${p['fullName'] ?? 'A patient'} requested ${dateStr} ${_slot}.', 'type':'appointment', 'read':false, 'createdAt':FieldValue.serverTimestamp(), 'appointmentId': ref.id});
      });
      if (!mounted) return;
      showDialog(context: context, builder: (_)=>AlertDialog(title: const Text('Booking requested'), content: Text('Booking $bookingId sent. Status will update in real time.'), actions:[
        TextButton(onPressed: () async {
          final parts = _slot!.split(':');
          final start = DateTime(_date.year,_date.month,_date.day,int.parse(parts[0]),int.parse(parts[1]));
          await NativeBridge.addToCalendar(title: 'Homigo appointment', description: 'Booking $bookingId with ${widget.pro['fullName'] ?? 'Professional'}', location: _address.text.trim(), startMs: start.millisecondsSinceEpoch, endMs: start.add(const Duration(minutes:30)).millisecondsSinceEpoch);
        }, child: const Text('Add to calendar')),
        FilledButton(onPressed: ()=>Navigator.of(context).popUntil((r)=>r.isFirst), child: const Text('Done')),
      ]));
    } catch (e) { setState(()=>_error=e.toString().replaceFirst('Exception: ','')); }
    finally { if(mounted) setState(()=>_saving=false); }
  }

  @override
  Widget build(BuildContext context) {
    final name = (widget.pro['fullName'] ?? 'Professional').toString();
    final slots = _slots;
    return Scaffold(appBar: AppBar(title: const Text('Book appointment')), bottomNavigationBar: SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(20,8,20,16), child: PrimaryBtn(label:'Confirm booking', loading:_saving, icon: Icons.check_circle_rounded, onPressed:_saving?null:_book))), body: ListView(padding: const EdgeInsets.all(20), children:[
      AppCard(child: Row(children:[ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.asset('../shared/assets/images/doctor-male.jpg', width:68,height:68,fit:BoxFit.cover)), const SizedBox(width:12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[Text(name, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink, fontSize: 17)), Text('${widget.pro['specialty'] ?? ''} • ${widget.pro['city'] ?? ''}')]))])),
      const SizedBox(height:16),
      Text('Select date', style: Theme.of(context).textTheme.titleMedium), const SizedBox(height:8),
      SizedBox(height: 74, child: ListView.separated(scrollDirection: Axis.horizontal, itemCount: _days.length, separatorBuilder: (_,__)=>const SizedBox(width:8), itemBuilder: (_,i){ final d=_days[i]; final sel=_d(d)==_d(_date); return InkWell(onTap: ()=>setState((){_date=d; _slot=null;}), child: AnimatedContainer(duration: const Duration(milliseconds: 180), width: 58, padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: sel?AppColors.primary:Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: sel?AppColors.primary:AppColors.line)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children:[Text(['Mon','Tue','Wed','Thu','Fri','Sat','Sun'][d.weekday-1], style: TextStyle(color: sel?Colors.white:AppColors.slate, fontSize: 11)), const SizedBox(height:4), Text('${d.day}', style: TextStyle(color: sel?Colors.white:AppColors.ink, fontWeight: FontWeight.w800, fontSize: 18))]))); })),
      const SizedBox(height:16),
      Text('Select time slot', style: Theme.of(context).textTheme.titleMedium), const SizedBox(height:8),
      if (slots.isEmpty) const Text('No slots available on this day. Choose another date.') else Wrap(spacing:8, runSpacing:8, children: slots.map((s)=>ChoiceChip(label: Text(s), selected:_slot==s, onSelected: (_)=>setState(()=>_slot=s), selectedColor: AppColors.tealTint)).toList()),
      const SizedBox(height:16),
      DropdownButtonFormField<String>(value:_forWhom, decoration: fieldDeco('For whom'), items: const [DropdownMenuItem(value:'Myself',child:Text('Myself')),DropdownMenuItem(value:'Family member',child:Text('Family member'))], onChanged:(v)=>setState(()=>_forWhom=v!)),
      if (_forWhom=='Family member') ...[const SizedBox(height:12), TextField(controller:_familyName, decoration: fieldDeco('Family member name'))],
      const SizedBox(height:12),
      TextField(controller: _address, maxLines: 2, decoration: fieldDeco('Visit address', hint:'House/street/area', icon: Icons.location_on_rounded)),
      const SizedBox(height:12),
      TextField(controller: _notes, maxLines: 3, decoration: fieldDeco('Notes (optional)', hint:'Symptoms or instructions')),
      const SizedBox(height:12),
      CheckboxListTile(value:_emergency, onChanged:(v)=>setState(()=>_emergency=v??false), controlAffinity: ListTileControlAffinity.leading, contentPadding: EdgeInsets.zero, title: const Text('This is an emergency (chest pain, severe bleeding, trouble breathing...)')),
      if (_emergency) Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: AppColors.errorTint, borderRadius: BorderRadius.circular(12)), child: const Text('HOMIGO CARE is not an emergency service. Call 1122 now.', style: TextStyle(color: AppColors.error))),
      if(_error!=null) Padding(padding: const EdgeInsets.only(top:10), child: Text(_error!, style: const TextStyle(color: AppColors.error))),
      const SizedBox(height:90),
    ]));
  }
}

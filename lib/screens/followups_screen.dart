// lib/screens/followups_screen.dart   (ADMINS ONLY)
//
// Follow-ups: say the morning plan once, it becomes tasks, and each task gets a question to ask at the end of the day.
//   "12 workers came. Keep 2 women to spread corn in sun. Send tanker to Choufuli for spraying. Send 2 men to Malli for sprinkler."
// 1. Today's plan   - tap Speak (Hindi / English) or type, then "Read the plan": check the tasks, tap Save. Nothing is saved before that.
// 2. What he told you - speak or type "Choufuli ploughing 6 acres done, 4 left": the app finds the task. Or write a note on the task itself.
// 3. Open tasks stay in the list and carry to the next day until you close them. "List only" = no notification for that task.
// 4. Summary tab    - one day's tasks with what was said; Copy.
// Reminders: one notification each evening (time under "Reminder time") and, for a task where you name a time ("ask me at 4 pm"), at that time.
// When a task is answered its notification is removed from the phone's notification tray by this screen.
// API: /followups (routes/followups.js).   Web counterpart: src/pages/Followups.jsx.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/intl.dart';
import '../widgets/voice_allocation_sheet.dart';
import 'agronomy/agronomy_common.dart';

Map<String, dynamic> _m(dynamic v) => Map<String, dynamic>.from(v as Map);
List<Map<String, dynamic>> _ml(dynamic v) => ((v as List?) ?? const []).map((e) => _m(e)).toList();
String _s(dynamic v) => v == null ? '' : v.toString();
int? _i(String t) {
  final x = int.tryParse(t.trim());
  return (x == null || x < 0) ? null : x;
}

String _dmy(String s) {
  final p = s.length >= 10 ? s.substring(0, 10).split('-') : <String>[];
  return p.length == 3 ? '${p[2]}/${p[1]}/${p[0]}' : s;
}

const List<List<String>> _restOptions = [
  ['0', 'No'],
  ['1', 'The rest of the workers'],
  ['2', 'The rest of the women'],
  ['3', 'The rest of the men'],
];

// one task being checked (new from the plan) or edited
class _DTask {
  final Map<String, dynamic> src;
  final TextEditingController title = TextEditingController();
  final TextEditingController women = TextEditingController();
  final TextEditingController men = TextEditingController();
  final TextEditingController anyone = TextEditingController();
  final TextEditingController question = TextEditingController();
  int? farmId;
  String farm = '';
  int rest = 0;
  String? remindAt;
  bool notify = true;

  _DTask(this.src) {
    title.text = _s(src['title']);
    women.text = src['women'] == null ? '' : _s(src['women']);
    men.text = src['men'] == null ? '' : _s(src['men']);
    anyone.text = src['anyone'] == null ? '' : _s(src['anyone']);
    question.text = _s(src['question']);
    farmId = src['farm_id'] == null ? null : int.tryParse(_s(src['farm_id']));
    farm = _s(src['farm']);
    rest = int.tryParse(_s(src['rest'])) ?? 0;
    remindAt = _s(src['remind_at']).isEmpty ? null : _s(src['remind_at']);
    notify = src['notify'] == null ? true : (src['notify'] == true || src['notify'] == 1);
  }

  Map<String, dynamic> toJson() => {
        'title': title.text.trim(),
        'kind': src['kind'],
        'detail': src['detail'],
        'farm_id': farmId,
        'farm': farm,
        'women': _i(women.text),
        'men': _i(men.text),
        'anyone': _i(anyone.text),
        'rest': rest,
        'question': question.text.trim(),
        'remind_at': remindAt,
        'notify': notify ? 1 : 0,
      };

  void dispose() {
    title.dispose();
    women.dispose();
    men.dispose();
    anyone.dispose();
    question.dispose();
  }
}

// the boxes of one task (used on the "check the tasks" card and in the edit sheet)
class _TaskFields extends StatefulWidget {
  final _DTask d;
  final List<Map<String, dynamic>> farms;
  final bool farmNeeded;
  const _TaskFields({super.key, required this.d, required this.farms, this.farmNeeded = false});
  @override
  State<_TaskFields> createState() => _TaskFieldsState();
}

class _TaskFieldsState extends State<_TaskFields> {
  Future<void> _pickTime() async {
    final cur = widget.d.remindAt;
    var init = const TimeOfDay(hour: 16, minute: 0);
    if (cur != null && cur.contains(':')) {
      final p = cur.split(':');
      init = TimeOfDay(hour: int.tryParse(p[0]) ?? 16, minute: int.tryParse(p[1]) ?? 0);
    }
    final t = await showTimePicker(context: context, initialTime: init);
    if (t != null && mounted) {
      setState(() => widget.d.remindAt = '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.d;
    final farmIds = widget.farms.map((f) => int.tryParse(_s(f['id']))).toList();
    final farmValue = (d.farmId != null && farmIds.contains(d.farmId)) ? d.farmId : null;
    Widget num(String label, TextEditingController c) => Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextField(
              controller: c,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: label, isDense: true, border: const OutlineInputBorder()),
            ),
          ),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TextField(controller: d.title, decoration: const InputDecoration(labelText: 'Task', isDense: true, border: OutlineInputBorder())),
      const SizedBox(height: 10),
      DropdownButtonFormField<int?>(
        value: farmValue,
        isExpanded: true,
        decoration: InputDecoration(labelText: widget.farmNeeded && farmValue == null ? 'Farm (choose)' : 'Farm', isDense: true, border: const OutlineInputBorder()),
        items: [
          const DropdownMenuItem<int?>(value: null, child: Text('No farm')),
          for (final f in widget.farms) DropdownMenuItem<int?>(value: int.tryParse(_s(f['id'])), child: Text(_s(f['name']))),
        ],
        onChanged: (v) => setState(() {
          d.farmId = v;
          final f = widget.farms.where((x) => int.tryParse(_s(x['id'])) == v).toList();
          d.farm = f.isEmpty ? '' : _s(f.first['name']);
        }),
      ),
      const SizedBox(height: 10),
      Row(children: [num('Women', d.women), num('Men', d.men), num('Workers', d.anyone)]),
      const SizedBox(height: 10),
      DropdownButtonFormField<String>(
        value: d.rest.toString(),
        isExpanded: true,
        decoration: const InputDecoration(labelText: 'The rest', isDense: true, border: OutlineInputBorder()),
        items: [for (final o in _restOptions) DropdownMenuItem<String>(value: o[0], child: Text(o[1]))],
        onChanged: (v) => setState(() => d.rest = int.tryParse(v ?? '0') ?? 0),
      ),
      const SizedBox(height: 10),
      Row(children: [
        OutlinedButton.icon(
          onPressed: _pickTime,
          icon: const Icon(Icons.access_time, size: 18),
          label: Text(d.remindAt == null ? 'Ask at (optional)' : 'Ask at ${d.remindAt}'),
        ),
        if (d.remindAt != null) IconButton(tooltip: 'Remove the time', icon: const Icon(Icons.close, size: 18), onPressed: () => setState(() => d.remindAt = null)),
      ]),
      const SizedBox(height: 10),
      TextField(
        controller: d.question,
        minLines: 2,
        maxLines: 4,
        decoration: const InputDecoration(labelText: 'Question to ask at the end of the day', isDense: true, border: OutlineInputBorder()),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        title: const Text('List only (no notification)'),
        value: !d.notify,
        onChanged: (v) => setState(() => d.notify = !v),
      ),
    ]);
  }
}

class FollowupsScreen extends StatefulWidget {
  const FollowupsScreen({super.key});
  @override
  State<FollowupsScreen> createState() => _FollowupsScreenState();
}

class _FollowupsScreenState extends State<FollowupsScreen> {
  Map<String, dynamic> data = {};
  bool loading = true;
  bool forbidden = false;
  bool busy = false;
  String? error;
  int tab = 0;

  final TextEditingController planCtrl = TextEditingController();
  final TextEditingController answerCtrl = TextEditingController();
  final TextEditingController cameTotal = TextEditingController();
  final TextEditingController cameWomen = TextEditingController();
  final TextEditingController cameMen = TextEditingController();
  Map<String, dynamic>? draft; // the parsed plan
  List<_DTask> dTasks = [];
  Map<String, dynamic>? match; // answer matched to a task
  String? pickId;
  final Map<int, TextEditingController> noteCtl = {};

  // summary tab
  String sumDate = '';
  Map<String, dynamic>? summary;
  List<Map<String, dynamic>> sumDays = [];

  String get today => _s(data['today']).isEmpty ? DateFormat('yyyy-MM-dd').format(DateTime.now()) : _s(data['today']);
  List<Map<String, dynamic>> get farms => _ml(data['farms']);
  List<Map<String, dynamic>> get open => _ml(data['open']);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    planCtrl.dispose();
    answerCtrl.dispose();
    cameTotal.dispose();
    cameWomen.dispose();
    cameMen.dispose();
    for (final d in dTasks) {
      d.dispose();
    }
    for (final c in noteCtl.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final d = _m(await AgriApi.get('/followups'));
      if (!mounted) return;
      setState(() {
        data = d;
        error = null;
        loading = false;
      });
      _clearTray();
    } catch (e) {
      final t = e.toString();
      if (!mounted) return;
      setState(() {
        loading = false;
        if (RegExp(r'admin|403|forbidden', caseSensitive: false).hasMatch(t)) {
          forbidden = true;
        } else {
          error = t;
        }
      });
    }
  }

  // notifications of tasks that were answered or are out of date: take them out of the phone's tray
  Future<void> _clearTray() async {
    try {
      final r = _m(await AgriApi.get('/followups/cleared'));
      final plugin = FlutterLocalNotificationsPlugin();
      for (final id in ((r['ids'] as List?) ?? const [])) {
        final n = int.tryParse(_s(id));
        if (n != null) await plugin.cancel(n);
      }
    } catch (_) {}
  }

  void _say(String msg, {bool bad = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: bad ? Colors.red.shade700 : agGreen));
  }

  Future<Map<String, dynamic>?> _listen({required String endpoint, required String title, required String hint}) async {
    final res = await showModalBottomSheet<Map>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => VoiceAllocationSheet(
        dateStr: today,
        idaGreen: agGreen,
        endpoint: endpoint,
        extraBody: {'date': today},
        title: title,
        hint: hint,
      ),
    );
    if (res == null) return null;
    return _m(res);
  }

  // ── 1. the plan ────────────────────────────────────────────────────
  void _applyDraft(Map<String, dynamic> r) {
    for (final d in dTasks) {
      d.dispose();
    }
    final came = r['came'] == null ? <String, dynamic>{} : _m(r['came']);
    final day = data['day'] == null ? <String, dynamic>{} : _m(data['day']);
    setState(() {
      draft = r;
      dTasks = _ml(r['tasks']).map((t) => _DTask(t)).toList();
      cameTotal.text = _s(came['total'] ?? day['came_total']);
      cameWomen.text = _s(came['women'] ?? day['came_women']);
      cameMen.text = _s(came['men'] ?? day['came_men']);
      error = null;
    });
  }

  Future<void> _speakPlan() async {
    final r = await _listen(
      endpoint: '/followups/parse',
      title: 'Say the plan for today',
      hint: 'First how many workers came, then the work: "12 workers came. Keep 2 women to spread corn in sun. '
          'Send tanker to Choufuli for spraying. Send 2 men to Malli for sprinkler. Send the rest of the women for cotton plucking. '
          'Ask me at 4 pm." Hindi or English.',
    );
    if (r == null || !mounted) return;
    _applyDraft(r);
  }

  Future<void> _readTyped() async {
    final t = planCtrl.text.trim();
    if (t.isEmpty) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final r = _m(await AgriApi.post('/followups/parse', {'text': t, 'date': today}));
      _applyDraft(r);
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
    if (mounted) setState(() => busy = false);
  }

  List<String> _warnings() {
    final out = <String>[];
    final total = _i(cameTotal.text);
    final women = _i(cameWomen.text);
    final men = _i(cameMen.text);
    int sum(TextEditingController Function(_DTask) f) => dTasks.fold<int>(0, (a, d) => a + (_i(f(d).text) ?? 0));
    final pw = sum((d) => d.women);
    final pm = sum((d) => d.men);
    final pa = sum((d) => d.anyone);
    final all = pw + pm + pa;
    final hasRest = dTasks.any((d) => d.rest != 0);
    if (total != null && total > 0) {
      if (!hasRest && all > total) out.add('The plan puts $all people to work but only $total came.');
      if (women != null && pw > women) out.add('The plan uses $pw women but only $women came.');
      if (men != null && pm > men) out.add('The plan uses $pm men but only $men came.');
      if (hasRest) {
        out.add('"The rest" works out to about ${(total - all) < 0 ? 0 : total - all} people after the people named in the other tasks.');
      }
    } else if (all > 0) {
      out.add('No head count given, so the plan is not checked against how many came.');
    }
    return out;
  }

  Future<void> _savePlan() async {
    if (draft == null) return;
    for (final d in dTasks) {
      if (d.title.text.trim().isEmpty) {
        _say('A task has no name.', bad: true);
        return;
      }
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await AgriApi.post('/followups/save', {
        'date': _s(draft!['date']),
        'came': {'total': _i(cameTotal.text), 'women': _i(cameWomen.text), 'men': _i(cameMen.text)},
        'plan_text': _s(draft!['text']),
        'tasks': dTasks.map((d) => d.toJson()).toList(),
      });
      for (final d in dTasks) {
        d.dispose();
      }
      setState(() {
        draft = null;
        dTasks = [];
        planCtrl.clear();
      });
      await _load();
      _say('Saved.');
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
    if (mounted) setState(() => busy = false);
  }

  // ── 2. what he told you ────────────────────────────────────────────
  void _applyMatch(Map<String, dynamic> r) {
    setState(() {
      match = r;
      pickId = r['best'] == null ? null : _s(r['best']);
      answerCtrl.text = _s(r['note']);
    });
  }

  Future<void> _speakAnswer() async {
    final r = await _listen(
      endpoint: '/followups/match',
      title: 'What did he tell you?',
      hint: 'Say the place, the work and what he said. Example: "Choufuli ploughing 6 acres done, 4 left" or "Malli 5 lines changed".',
    );
    if (r == null || !mounted) return;
    _applyMatch(r);
  }

  Future<void> _findTask() async {
    final t = answerCtrl.text.trim();
    if (t.isEmpty) return;
    setState(() => busy = true);
    try {
      _applyMatch(_m(await AgriApi.post('/followups/match', {'text': t})));
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> _putNote(String id, String note, bool close) async {
    setState(() => busy = true);
    try {
      await AgriApi.post('/followups/tasks/$id/note', {'note': note, 'close': close});
      await _load();
      if (!mounted) return;
      _say(close ? 'Saved and closed.' : 'Note saved.');
    } catch (e) {
      if (mounted) _say(e.toString(), bad: true);
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> _saveMatched(bool close) async {
    if (match == null || pickId == null || pickId!.isEmpty) return;
    final id = pickId!;
    final note = answerCtrl.text.trim();
    await _putNote(id, note, close);
    if (mounted) {
      setState(() {
        match = null;
        pickId = null;
        answerCtrl.clear();
      });
    }
  }

  Future<void> _noteVoice(Map<String, dynamic> t) async {
    final r = await _listen(
      endpoint: '/followups/match',
      title: _s(t['title']),
      hint: _s(t['question']),
    );
    if (r == null || !mounted) return;
    final c = _noteFor(int.parse(_s(t['id'])));
    setState(() => c.text = c.text.isEmpty ? _s(r['note']) : '${c.text} ${_s(r['note'])}');
  }

  TextEditingController _noteFor(int id) => noteCtl.putIfAbsent(id, () => TextEditingController());

  // ── edit / delete / reopen ────────────────────────────────────────
  Future<void> _edit(Map<String, dynamic> t) async {
    final d = _DTask(t);
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (c) => Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(c).viewInsets.bottom),
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Edit task', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            _TaskFields(d: d, farms: farms),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: FilledButton(style: FilledButton.styleFrom(backgroundColor: agGreen), onPressed: () => Navigator.pop(c, true), child: const Text('Save changes'))),
              const SizedBox(width: 10),
              OutlinedButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
            ]),
          ]),
        ),
      ),
    );
    if (ok == true) {
      try {
        final j = d.toJson();
        await AgriApi.patch('/followups/tasks/${t['id']}', {
          'title': j['title'], 'farm_id': j['farm_id'], 'farm': j['farm'], 'women': j['women'], 'men': j['men'], 'anyone': j['anyone'],
          'rest': j['rest'], 'question': j['question'], 'remind_at': j['remind_at'], 'notify': j['notify'],
        });
        await _load();
      } catch (e) {
        if (mounted) _say(e.toString(), bad: true);
      }
    }
    d.dispose();
  }

  Future<void> _delete(Map<String, dynamic> t) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete this task?'),
        content: Text('"${_s(t['title'])}" and its notes will be deleted.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('No')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await AgriApi.delete('/followups/tasks/${t['id']}');
      await _load();
    } catch (e) {
      if (mounted) _say(e.toString(), bad: true);
    }
  }

  Future<void> _reopen(Map<String, dynamic> t) async {
    try {
      await AgriApi.post('/followups/tasks/${t['id']}/reopen', {});
      await _load();
    } catch (e) {
      if (mounted) _say(e.toString(), bad: true);
    }
  }

  Future<void> _eveningTime() async {
    final cur = _s(_m(data['settings'])['evening_time']);
    var init = const TimeOfDay(hour: 18, minute: 0);
    if (cur.contains(':')) {
      final p = cur.split(':');
      init = TimeOfDay(hour: int.tryParse(p[0]) ?? 18, minute: int.tryParse(p[1]) ?? 0);
    }
    final t = await showTimePicker(context: context, initialTime: init);
    if (t == null) return;
    try {
      await AgriApi.put('/followups/settings', {'evening_time': '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}'});
      await _load();
      if (mounted) _say('Reminder time saved.');
    } catch (e) {
      if (mounted) _say(e.toString(), bad: true);
    }
  }

  // ── summary ────────────────────────────────────────────────────────
  Future<void> _loadSummary(String date) async {
    setState(() {
      sumDate = date;
      summary = null;
    });
    try {
      final s = _m(await AgriApi.get('/followups/summary?date=$date'));
      List<Map<String, dynamic>> days = sumDays;
      if (days.isEmpty) {
        try {
          days = _ml(await AgriApi.get('/followups/days?limit=14'));
        } catch (_) {}
      }
      if (mounted) {
        setState(() {
          summary = s;
          sumDays = days;
        });
      }
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
  }

  Future<void> _pickSummaryDate() async {
    final cur = DateTime.tryParse(sumDate) ?? DateTime.now();
    final d = await showDatePicker(context: context, initialDate: cur, firstDate: DateTime(2025, 1, 1), lastDate: DateTime.now().add(const Duration(days: 1)));
    if (d != null) _loadSummary(DateFormat('yyyy-MM-dd').format(d));
  }

  void _shiftSummary(int days) {
    final cur = DateTime.tryParse(sumDate) ?? DateTime.now();
    _loadSummary(DateFormat('yyyy-MM-dd').format(cur.add(Duration(days: days))));
  }

  // ── building the screen ────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: agBg,
      appBar: AppBar(title: const Text('Follow-ups'), backgroundColor: agGreen, foregroundColor: Colors.white),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : forbidden
              ? const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('Follow-ups are for admins.')))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(padding: const EdgeInsets.all(12), children: [
                    Row(children: [
                      ChoiceChip(label: Text('To follow up (${open.length})'), selected: tab == 0, onSelected: (_) => setState(() => tab = 0)),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Summary'),
                        selected: tab == 1,
                        onSelected: (_) {
                          setState(() => tab = 1);
                          if (summary == null) _loadSummary(sumDate.isEmpty ? today : sumDate);
                        },
                      ),
                    ]),
                    if (error != null) _banner(error!, bad: true),
                    const SizedBox(height: 8),
                    if (tab == 0) ..._workTab() else ..._summaryTab(),
                  ]),
                ),
    );
  }

  Widget _banner(String text, {bool bad = false, bool warn = false}) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: bad ? const Color(0xFFFDF2F1) : warn ? const Color(0xFFFFF4E0) : const Color(0xFFEEF3EA),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(text, style: TextStyle(fontSize: 13.5, color: bad ? const Color(0xFF9E2419) : warn ? const Color(0xFF7A4D00) : const Color(0xFF3B4F2F))),
      );

  Widget _card({required Widget child, Color? border}) => Card(
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: border ?? agBorder)),
        color: Colors.white,
        child: Padding(padding: const EdgeInsets.all(14), child: child),
      );

  Widget _heading(String t) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(t, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)));

  List<Widget> _workTab() {
    final carried = open.where((t) => t['carried'] == true).toList();
    final todays = open.where((t) => t['carried'] != true).toList();
    final done = _ml(data['done']);
    return [
      _card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _heading("1. Today's plan"),
          TextField(
            controller: planCtrl,
            minLines: 3,
            maxLines: 6,
            decoration: const InputDecoration(
              hintText: '12 workers came. Keep 2 women to spread corn in sun. Send tanker to Choufuli for spraying. Send 2 men to Malli for sprinkler.',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(spacing: 10, runSpacing: 8, children: [
            FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: agGreen), onPressed: busy ? null : _speakPlan, icon: const Icon(Icons.mic), label: const Text('Speak the plan')),
            OutlinedButton(onPressed: busy ? null : _readTyped, child: const Text('Read the typed plan')),
          ]),
          const SizedBox(height: 6),
          Text('Hindi, English or both. Nothing is saved until you check the tasks and tap Save.', style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700)),
        ]),
      ),
      if (draft != null) _draftCard(),
      if (open.isNotEmpty) _answerCard(),
      if (open.isEmpty && draft == null) _card(child: Text('Nothing is waiting for a follow-up. Add today\'s plan above.', style: TextStyle(color: Colors.grey.shade700))),
      if (carried.isNotEmpty) ...[_heading('Carried over from earlier days (${carried.length})'), ...carried.map(_taskCard)],
      if (todays.isNotEmpty) ...[_heading('Today (${todays.length})'), ...todays.map(_taskCard)],
      _card(
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Reminder time', style: TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text('Evening reminder at ${_s(_m(data['settings'])['evening_time'])}. A task with "ask at" gets its own reminder. '
              'The phone checks for notifications about every 15 minutes when the app is closed, so a reminder can come a little late.'),
          trailing: TextButton(onPressed: _eveningTime, child: const Text('Change')),
        ),
      ),
      if (done.isNotEmpty)
        _card(
          child: ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text('Closed in the last 2 days (${done.length})', style: const TextStyle(fontWeight: FontWeight.w800)),
            children: [
              for (final t in done)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(_s(t['title'])),
                  subtitle: Text(_ml(t['notes']).map((n) => '– ${_s(n['note'])}').join('\n')),
                  trailing: TextButton(onPressed: () => _reopen(t), child: const Text('Reopen')),
                ),
            ],
          ),
        ),
    ];
  }

  Widget _draftCard() {
    final warn = _warnings();
    final needFarm = dTasks.where((d) => d.farmId == null && d.farm.isEmpty && !_s(d.src['kind']).startsWith('corn_') && _s(d.src['kind']) != 'other').toList();
    return _card(
      border: const Color(0xFFB8D6A8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _heading('Check the tasks, then Save'),
        Row(children: [
          for (final e in [['Workers who came', cameTotal], ['of them women', cameWomen], ['of them men', cameMen]])
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: TextField(
                  controller: e[1] as TextEditingController,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(labelText: e[0] as String, isDense: true, border: const OutlineInputBorder()),
                ),
              ),
            ),
        ]),
        for (final w in warn) _banner(w, warn: !w.startsWith('"The rest') && !w.startsWith('No head')),
        if (needFarm.isNotEmpty) _banner('Choose the farm for: ${needFarm.map((d) => d.title.text).join(', ')}.', warn: true),
        if (dTasks.isEmpty) const Padding(padding: EdgeInsets.only(top: 8), child: Text('No tasks. Say or type the plan again.')),
        for (var i = 0; i < dTasks.length; i++) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: const Color(0xFFFBFCF9), border: Border.all(color: agBorder), borderRadius: BorderRadius.circular(10)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Heard: "${_s(dTasks[i].src['detail'])}"', style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700)),
              const SizedBox(height: 8),
              _TaskFields(
                key: ObjectKey(dTasks[i]),
                d: dTasks[i],
                farms: farms,
                farmNeeded: !_s(dTasks[i].src['kind']).startsWith('corn_') && _s(dTasks[i].src['kind']) != 'other',
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => setState(() {
                    dTasks[i].dispose();
                    dTasks.removeAt(i);
                  }),
                  child: const Text('Remove this task'),
                ),
              ),
            ]),
          ),
        ],
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: agGreen),
              onPressed: busy || dTasks.isEmpty ? null : _savePlan,
              child: Text(busy ? 'Saving…' : 'Save ${dTasks.length} ${dTasks.length == 1 ? 'task' : 'tasks'}'),
            ),
          ),
          const SizedBox(width: 10),
          OutlinedButton(
            onPressed: () => setState(() {
              for (final d in dTasks) {
                d.dispose();
              }
              dTasks = [];
              draft = null;
            }),
            child: const Text('Discard'),
          ),
        ]),
      ]),
    );
  }

  Widget _answerCard() {
    final cands = open;
    final valid = cands.any((t) => _s(t['id']) == pickId);
    return _card(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _heading('2. What he told you'),
        TextField(
          controller: answerCtrl,
          minLines: 1,
          maxLines: 3,
          onChanged: (_) => setState(() => match = null),
          decoration: const InputDecoration(hintText: 'e.g. "Choufuli ploughing 6 acres done, 4 left"', border: OutlineInputBorder(), isDense: true),
        ),
        const SizedBox(height: 10),
        Wrap(spacing: 10, runSpacing: 8, children: [
          FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: agGreen), onPressed: busy ? null : _speakAnswer, icon: const Icon(Icons.mic), label: const Text('Speak')),
          OutlinedButton(onPressed: busy ? null : _findTask, child: const Text('Find the task')),
        ]),
        if (match != null) ...[
          const SizedBox(height: 12),
          Text(match!['best'] != null ? 'It looks like this task:' : 'Which task is it about?', style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: valid ? pickId : null,
            isExpanded: true,
            decoration: const InputDecoration(isDense: true, border: OutlineInputBorder()),
            hint: const Text('Choose the task'),
            items: [
              for (final t in cands) DropdownMenuItem<String>(value: _s(t['id']), child: Text('${_s(t['title'])}${t['carried'] == true ? ' (from ${_dmy(_s(t['date']))})' : ''}', overflow: TextOverflow.ellipsis)),
            ],
            onChanged: (v) => setState(() => pickId = v),
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 10, runSpacing: 8, children: [
            FilledButton(style: FilledButton.styleFrom(backgroundColor: agGreen), onPressed: busy || !valid ? null : () => _saveMatched(false), child: const Text('Save note')),
            OutlinedButton(onPressed: busy || !valid ? null : () => _saveMatched(true), child: const Text('Save and close the task')),
          ]),
        ],
      ]),
    );
  }

  Widget _chip(String t, {Color bg = const Color(0xFFEEF3FA)}) => Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
        child: Text(t, style: const TextStyle(fontSize: 12)),
      );

  Widget _taskCard(Map<String, dynamic> t) {
    final id = int.parse(_s(t['id']));
    final ctl = _noteFor(id);
    final notes = _ml(t['notes']);
    return _card(
      border: t['carried'] == true ? const Color(0xFFECD9A4) : null,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Text(_s(t['title']), style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800))),
          PopupMenuButton<String>(
            onSelected: (v) => v == 'edit' ? _edit(t) : _delete(t),
            itemBuilder: (_) => const [PopupMenuItem(value: 'edit', child: Text('Edit')), PopupMenuItem(value: 'delete', child: Text('Delete'))],
          ),
        ]),
        Wrap(runSpacing: 4, children: [
          if (t['carried'] == true) _chip('from ${_dmy(_s(t['date']))}', bg: const Color(0xFFFFF4E0)),
          if (_s(t['remind_at']).isNotEmpty) _chip('ask at ${_s(t['remind_at'])}'),
          if (t['notify'] == false) _chip('list only', bg: const Color(0xFFF0F0F0)),
          if (_s(t['people_text']).isNotEmpty) _chip(_s(t['people_text']), bg: const Color(0xFFEEF3EA)),
        ]),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: const Color(0xFFEEF3FA), borderRadius: BorderRadius.circular(8)),
          child: Text('Ask: ${_s(t['question'])}', style: const TextStyle(fontSize: 14, color: Color(0xFF1D3F66))),
        ),
        for (final n in notes) Padding(padding: const EdgeInsets.only(top: 6), child: Text('– ${_s(n['note'])}', style: const TextStyle(fontSize: 14))),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: TextField(
              controller: ctl,
              minLines: 1,
              maxLines: 3,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(hintText: 'What he said (acres, kg, lines…)', isDense: true, border: OutlineInputBorder()),
            ),
          ),
          IconButton(tooltip: 'Speak', icon: const Icon(Icons.mic, color: agGreen), onPressed: busy ? null : () => _noteVoice(t)),
        ]),
        const SizedBox(height: 8),
        Wrap(spacing: 10, runSpacing: 8, children: [
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: agGreen),
            onPressed: busy || ctl.text.trim().isEmpty
                ? null
                : () async {
                    final text = ctl.text.trim();
                    await _putNote(_s(t['id']), text, false);
                    ctl.clear();
                  },
            child: const Text('Save note'),
          ),
          OutlinedButton(
            onPressed: busy
                ? null
                : () async {
                    final text = ctl.text.trim();
                    await _putNote(_s(t['id']), text, true);
                    ctl.clear();
                  },
            child: Text(ctl.text.trim().isEmpty ? 'Close' : 'Save and close'),
          ),
        ]),
      ]),
    );
  }

  List<Widget> _summaryTab() {
    final s = summary;
    final tasks = s == null ? <Map<String, dynamic>>[] : _ml(s['tasks']);
    final day = (s == null || s['day'] == null) ? null : _m(s['day']);
    return [
      _card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            IconButton(onPressed: () => _shiftSummary(-1), icon: const Icon(Icons.chevron_left)),
            Expanded(child: OutlinedButton(onPressed: _pickSummaryDate, child: Text(_dmy(sumDate.isEmpty ? today : sumDate)))),
            IconButton(onPressed: () => _shiftSummary(1), icon: const Icon(Icons.chevron_right)),
          ]),
          if (sumDays.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(spacing: 6, runSpacing: 6, children: [
                for (final d in sumDays)
                  ActionChip(
                    label: Text('${_dmy(_s(d['date']))} · ${_s(d['tasks'])}${(int.tryParse(_s(d['open'])) ?? 0) > 0 ? ' (${_s(d['open'])} open)' : ''}', style: const TextStyle(fontSize: 12)),
                    onPressed: () => _loadSummary(_s(d['date'])),
                  ),
              ]),
            ),
          if (s != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: _s(s['text'])));
                  if (mounted) _say('Summary copied.');
                },
                icon: const Icon(Icons.copy, size: 18),
                label: const Text('Copy summary'),
              ),
            ),
          if (s == null) const Padding(padding: EdgeInsets.all(12), child: Center(child: CircularProgressIndicator())),
          if (s != null && tasks.isEmpty) const Padding(padding: EdgeInsets.only(top: 8), child: Text('No tasks on this day.')),
          if (day != null && day['came_total'] != null)
            Padding(padding: const EdgeInsets.only(top: 6), child: Text('Workers who came: ${_s(day['came_total'])}${day['came_women'] != null || day['came_men'] != null ? ' (${_s(day['came_women'])} women, ${_s(day['came_men'])} men)' : ''}', style: const TextStyle(fontWeight: FontWeight.w700))),
          for (final t in tasks) ...[
            const Divider(height: 22),
            Row(children: [
              Expanded(child: Text('${_s(t['title'])}${_s(t['people_text']).isEmpty ? '' : ' — ${_s(t['people_text'])}'}', style: const TextStyle(fontWeight: FontWeight.w800))),
              _chip(t['status'] == 'done' ? 'closed' : 'open', bg: t['status'] == 'done' ? const Color(0xFFE8F5E2) : const Color(0xFFFFF4E0)),
            ]),
            if (_s(t['date']) != (sumDate.isEmpty ? today : sumDate)) Text('planned ${_dmy(_s(t['date']))}', style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
            if (_ml(t['notes']).isEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text('Not answered yet: ${_s(t['question'])}', style: const TextStyle(fontSize: 13.5, color: Color(0xFF1D3F66)))),
            for (final n in _ml(t['notes'])) Padding(padding: const EdgeInsets.only(top: 4), child: Text('– ${_s(n['note'])}')),
          ],
        ]),
      ),
    ];
  }
}

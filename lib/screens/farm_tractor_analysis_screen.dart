// lib/screens/farm_tractor_analysis_screen.dart
//
// Farm tractor › Analysis (Dec 2026, same as the web): what the tractors
// did for any dates — hours, acres and diesel by farm, by work, by day and
// week, and by tractor.
//   - Work WITH acres is "field work" (litres per acre, acres per hour).
//     Work that never has acres (trolley, transport…) is "general work":
//     hours, diesel and trips only, left out of every per-acre figure.
//   - Diesel per farm / work is the app's ESTIMATE (hours × litres per
//     hour); "filled" is the diesel put in at fill-ups. Rupees use the
//     average price paid on the fill-ups in the dates.
// Opens on THIS MONTH.
//
// API: GET /farm-tractor/analysis?from=&to=&tractor_id=

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/responsive.dart';
import 'agronomy/agronomy_common.dart';

final NumberFormat _nf1 = NumberFormat.decimalPattern('en_IN')..maximumFractionDigits = 1;
final NumberFormat _nf0 = NumberFormat.decimalPattern('en_IN')..maximumFractionDigits = 0;

String _f1(dynamic v) {
  final d = toD(v);
  return d == null ? '—' : _nf1.format(d);
}

String _litres(dynamic v) {
  final d = toD(v);
  return d == null ? '—' : '${_nf1.format(d)} L';
}

String _rs(dynamic v) {
  final d = toD(v);
  return d == null ? '—' : '₹${_nf0.format(d)}';
}

String _dm(String? s) {
  final d = s == null ? null : DateTime.tryParse(s);
  return d == null ? '' : DateFormat('d MMM').format(d);
}

String _isoDay(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

String _tripText(dynamic t) {
  if (t is! Map) return '—';
  final q = toD(t['qty']);
  if (q == null) return '—';
  return '${_nf1.format(q)} ${t['unit']}${q == 1 ? '' : 's'}';
}

const _periods = <String, String>{
  'month': 'This month',
  'last': 'Last month',
  'week': 'Last 7 days',
  '30d': 'Last 30 days',
  'custom': 'Pick dates…',
};

class FarmTractorAnalysisScreen extends StatefulWidget {
  const FarmTractorAnalysisScreen({super.key});
  @override
  State<FarmTractorAnalysisScreen> createState() => _FarmTractorAnalysisScreenState();
}

class _FarmTractorAnalysisScreenState extends State<FarmTractorAnalysisScreen> {
  String period = 'month';
  DateTime? customFrom;
  DateTime? customTo;
  int? tractorId;
  String metric = 'litres'; // litres | hours | acres
  int? selectedBar;
  List tractors = [];
  Map? data;
  bool loading = true;
  String? error;
  final Set<int> openFarms = {};

  @override
  void initState() {
    super.initState();
    AgriApi.get('/farm-tractor/tractors').then((r) {
      if (mounted) setState(() => tractors = r as List);
    }).catchError((_) {});
    _load();
  }

  Map<String, String> _range() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    switch (period) {
      case 'week':
        return {'from': _isoDay(today.subtract(const Duration(days: 6))), 'to': _isoDay(today)};
      case '30d':
        return {'from': _isoDay(today.subtract(const Duration(days: 29))), 'to': _isoDay(today)};
      case 'last':
        final firstThis = DateTime(today.year, today.month, 1);
        final lastPrev = firstThis.subtract(const Duration(days: 1));
        return {'from': _isoDay(DateTime(lastPrev.year, lastPrev.month, 1)), 'to': _isoDay(lastPrev)};
      case 'custom':
        return {'from': _isoDay(customFrom ?? today), 'to': _isoDay(customTo ?? today)};
      default:
        return {'from': _isoDay(DateTime(today.year, today.month, 1)), 'to': _isoDay(today)};
    }
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    final r = _range();
    try {
      final d = await AgriApi.get('/farm-tractor/analysis?from=${r['from']}&to=${r['to']}${tractorId != null ? '&tractor_id=$tractorId' : ''}');
      if (!mounted) return;
      setState(() {
        data = d as Map;
        selectedBar = null;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  Future<void> _pickPeriod(String? k) async {
    if (k == null) return;
    if (k == 'custom') {
      final now = DateTime.now();
      final picked = await showDateRangePicker(
        context: context,
        firstDate: DateTime(2023),
        lastDate: now,
        initialDateRange: DateTimeRange(start: customFrom ?? DateTime(now.year, now.month, 1), end: customTo ?? now),
      );
      if (picked == null) return;
      setState(() {
        period = 'custom';
        customFrom = picked.start;
        customTo = picked.end;
      });
    } else {
      setState(() => period = k);
    }
    _load();
  }

  // ── Small pieces ──
  Widget _card({required Widget child, EdgeInsets padding = const EdgeInsets.all(12)}) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: padding,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: agBorder)),
        child: child,
      );

  Widget _h(String title, [String? note]) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 8, 2, 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          if (note != null) Text(note, style: const TextStyle(fontSize: 12, color: agMuted)),
        ]),
      );

  Widget _tile(String label, String value, [String? sub, String? sub2]) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: agBorder)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: agMuted)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          if (sub != null) Text(sub, style: const TextStyle(fontSize: 12, color: agMuted)),
          if (sub2 != null) Text(sub2, style: const TextStyle(fontSize: 12, color: agMuted)),
        ]),
      );

  Widget _warn(String text) => Container(
        margin: const EdgeInsets.only(top: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
            color: const Color(0xFFFFF7EA), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFF3D7A6))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.warning_amber_rounded, size: 16, color: Color(0xFFB8660B)),
          const SizedBox(width: 6),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12.5, color: Color(0xFF7A4D00)))),
        ]),
      );

  Widget _chip(String text, {bool warn = false}) => Container(
        margin: const EdgeInsets.only(left: 6),
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
        decoration: BoxDecoration(color: warn ? const Color(0xFFFCEFD2) : const Color(0xFFECEEE8), borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: warn ? const Color(0xFF7A4D00) : const Color(0xFF4A5643))),
      );

  Widget _dropdown<T>({required T value, required List<DropdownMenuItem<T>> items, required ValueChanged<T?> onChanged}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: agBorder)),
        child: DropdownButtonHideUnderline(child: DropdownButton<T>(value: value, isExpanded: true, items: items, onChanged: onChanged)),
      );

  Widget _line(String text) => Padding(padding: const EdgeInsets.only(top: 2), child: Text(text, style: const TextStyle(fontSize: 12.5, color: agMuted)));

  // ── Day bars ──
  Widget _dayBars(Map d) {
    final days = (d['days'] as List).cast<Map>().where((x) => x['future'] != true).toList();
    final weeks = (d['weeks'] as List).cast<Map>();
    final byWeek = days.length > 70; // very long dates: one bar per week
    final bars = byWeek
        ? weeks.map((w) => <String, dynamic>{'date': w['week_start'], 'hours': w['hours'], 'acres': w['acres'], 'litres': w['litres'], 'filled_l': w['filled_l']}).toList()
        : days.map((x) => Map<String, dynamic>.from(x)).toList();
    double val(Map x) => toD(metric == 'hours' ? x['hours'] : metric == 'acres' ? x['acres'] : x['litres']) ?? 0;
    double mx = 0;
    for (final x in bars) {
      if (val(x) > mx) mx = val(x);
    }
    final sel = (selectedBar != null && selectedBar! < bars.length) ? bars[selectedBar!] : null;
    final unit = metric == 'hours' ? 'hours' : metric == 'acres' ? 'acres' : 'litres (estimated)';
    return _card(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 8, children: [
          for (final k in const ['litres', 'hours', 'acres'])
            ChoiceChip(
              label: Text(k == 'litres' ? 'Diesel' : k == 'hours' ? 'Hours' : 'Acres'),
              selected: metric == k,
              selectedColor: const Color(0xFFDCEBD0),
              onSelected: (_) => setState(() => metric = k),
            ),
        ]),
        const SizedBox(height: 10),
        Text('${byWeek ? 'Per week' : 'Per day'} · $unit', style: const TextStyle(fontSize: 12, color: agMuted)),
        const SizedBox(height: 6),
        SizedBox(
          height: 130,
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (var i = 0; i < bars.length; i++)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => selectedBar = i),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: bars.length > 40 ? 0.5 : 1.5),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        heightFactor: mx > 0 ? (val(bars[i]) / mx).clamp(0.02, 1.0).toDouble() : 0.02,
                        child: Container(
                          decoration: BoxDecoration(
                            color: val(bars[i]) <= 0 ? agBorder : (i == selectedBar ? agDark : agGreen),
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 4),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(bars.isEmpty ? '' : _dm('${bars.first['date']}'), style: const TextStyle(fontSize: 11, color: agMuted)),
          Text(mx > 0 ? 'highest ${_nf1.format(mx)}' : '', style: const TextStyle(fontSize: 11, color: agMuted)),
          Text(bars.isEmpty ? '' : _dm('${bars.last['date']}'), style: const TextStyle(fontSize: 11, color: agMuted)),
        ]),
        const SizedBox(height: 8),
        if (sel == null)
          const Text('Tap a bar to see that day.', style: TextStyle(fontSize: 12.5, color: agMuted))
        else
          Text(
            '${byWeek ? 'Week of ' : ''}${_dm('${sel['date']}')} · ${_f1(sel['hours'])} h · ${_f1(sel['acres'])} acres · diesel ${_litres(sel['litres'])}'
            '${(toD(sel['filled_l']) ?? 0) > 0 ? ' · filled ${_litres(sel['filled_l'])}' : ''}',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
      ]),
    );
  }

  // ── Sections ──
  Widget _tiles(Map d) {
    final t = d['totals'] as Map;
    final price = toD(d['price_per_l']);
    final lpa = toD(t['l_per_acre']);
    final tiles = <Widget>[
      _tile('Tractor hours', _f1(t['hours']), '${t['days']} days · ${t['jobs']} jobs', 'field ${_f1(t['field_hours'])} h · general ${_f1(t['general_hours'])} h'),
      _tile('Acres worked', _f1(t['field_acres']), toD(t['acres_per_hour']) != null ? '${_f1(t['acres_per_hour'])} acres per hour' : null),
      _tile('Diesel used (est.)', _litres(t['litres']), t['rupees'] != null ? _rs(t['rupees']) : 'no cost on fill-ups', toD(t['lph']) != null ? '${_f1(t['lph'])} L per hour' : null),
      _tile('Diesel per acre', lpa != null ? '${_f1(lpa)} L' : '—', lpa != null && price != null ? '≈ ${_rs((lpa * price).round())} per acre' : null, 'field work only'),
      _tile('Diesel filled', _litres(t['filled_l']), t['paid'] != null ? '${_rs(t['paid'])} paid' : null,
          t['filled_vs_est_pct'] != null ? '${t['filled_vs_est_pct']}% of estimate' : null),
      _tile('Diesel price', price != null ? '₹${_f1(price)}/L' : '—', 'average of fill-ups'),
    ];
    return LayoutBuilder(builder: (context, c) {
      final cols = c.maxWidth > 760 ? 3 : 2;
      final w = (c.maxWidth - 10 * (cols - 1)) / cols;
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Wrap(spacing: 10, runSpacing: 10, children: [for (final x in tiles) SizedBox(width: w, child: x)]),
      );
    });
  }

  Widget _checks(Map d) {
    final ck = d['checks'] as Map;
    final ma = ck['missing_acres'] as Map;
    final nh = ck['no_hours'] as Map;
    final mm = ck['meter_mismatch'] as Map;
    final maN = toI(ma['count']) ?? 0;
    final nhN = toI(nh['count']) ?? 0;
    final mmN = toI(mm['count']) ?? 0;
    final priceBad = d['price_note'] != null;
    final n = maN + nhN + mmN + (priceBad ? 1 : 0);
    if (n == 0) return const SizedBox.shrink();
    final maItems = (ma['items'] as List).cast<Map>().take(4).map((i) => '${_dm('${i['date']}')} ${i['farm']} – ${i['work']}').join('; ');
    final mmItems = (mm['items'] as List)
        .cast<Map>()
        .take(4)
        .map((i) => '${_dm('${i['date']}')} ${i['tractor']} (jobs ${_f1(i['job_hours'])} h, meter ${_f1(i['meter_hours'])} h)')
        .join('; ');
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: agBorder)),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          shape: const Border(),
          collapsedShape: const Border(),
          tilePadding: const EdgeInsets.symmetric(horizontal: 12),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          leading: const Icon(Icons.warning_amber_rounded, color: Color(0xFFB8660B)),
          title: Text('Data check · $n thing${n == 1 ? '' : 's'} to look at', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          children: [
            if (maN > 0)
              _warn('$maN field job${maN == 1 ? '' : 's'} (${_f1(ma['hours'])} h) have no acres typed, so they are left out of diesel per acre. Latest: $maItems.'),
            if (nhN > 0) _warn('$nhN job${nhN == 1 ? ' has' : 's have'} no hours, so no diesel is estimated for ${nhN == 1 ? 'it' : 'them'}.'),
            if (mmN > 0)
              _warn('On $mmN day${mmN == 1 ? '' : 's'} the job hours differ from the meter hours by more than half an hour: $mmItems.'),
            if (priceBad)
              _warn('The average diesel price works out to ₹${_f1(d['price_per_l'])} per litre. Check the cost typed on the fill-ups: it should be the total paid for that fill-up.'),
          ],
        ),
      ),
    );
  }

  Widget _farms(Map d) {
    final farms = (d['farms'] as List).cast<Map>();
    final t = d['totals'] as Map;
    final avg = toD(t['l_per_acre']);
    double mx = 0;
    for (final f in farms) {
      final l = toD(f['litres']) ?? 0;
      if (l > mx) mx = l;
    }
    return Column(children: [
      for (final f in farms)
        Builder(builder: (context) {
          final id = toI(f['farm_id']) ?? 0;
          final lpa = toD(f['l_per_acre']);
          final high = avg != null && lpa != null && (toD(f['acres']) ?? 0) >= 2 && lpa > avg * 1.25;
          final gen = f['general'] as Map?;
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: agBorder)),
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                key: PageStorageKey('farm$id'),
                shape: const Border(),
                collapsedShape: const Border(),
                tilePadding: const EdgeInsets.symmetric(horizontal: 12),
                childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                title: Row(children: [
                  Expanded(child: Text('${f['farm']}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800), overflow: TextOverflow.ellipsis)),
                  Text(_litres(f['litres']), style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800)),
                ]),
                subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const SizedBox(height: 4),
                  Text.rich(TextSpan(style: const TextStyle(fontSize: 12.5, color: agMuted), children: [
                    TextSpan(text: '${_f1(f['hours'])} h'),
                    if ((toD(f['acres']) ?? 0) > 0) TextSpan(text: ' · ${_f1(f['acres'])} acres'),
                    if (f['rupees'] != null) TextSpan(text: ' · ${_rs(f['rupees'])}'),
                    if (lpa != null) TextSpan(text: ' · ${_f1(lpa)} L/acre${high ? ' ▲' : ''}', style: TextStyle(color: high ? const Color(0xFFB0540A) : agMuted, fontWeight: high ? FontWeight.w700 : FontWeight.w400)),
                    if (gen != null) TextSpan(text: ' · general ${_f1(gen['hours'])} h'),
                  ])),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(value: mx > 0 ? ((toD(f['litres']) ?? 0) / mx).clamp(0.0, 1.0).toDouble() : 0, minHeight: 5, color: agGreen, backgroundColor: const Color(0xFFE3F0DA)),
                  ),
                ]),
                children: [
                  for (final w in (f['works'] as List).cast<Map>())
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [Flexible(child: Text('${w['work']}', style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600))), if (w['group'] == 'general') _chip('general')]),
                            _line('${_f1(w['hours'])} h'
                                '${(toD(w['acres']) ?? 0) > 0 ? ' · ${_f1(w['acres'])} acres' : w['trips'] != null ? ' · ${_tripText(w['trips'])}' : ''}'
                                '${toD(w['l_per_acre']) != null ? ' · ${_f1(w['l_per_acre'])} L/acre' : ''}'),
                          ]),
                        ),
                        Text(_litres(w['litres']), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                      ]),
                    ),
                ],
              ),
            ),
          );
        }),
    ]);
  }

  Widget _fieldWork(List<Map> works) {
    if (works.isEmpty) return _card(child: const Text('No field work in these dates.', style: TextStyle(color: agMuted)));
    return _card(
      child: Column(children: [
        for (var i = 0; i < works.length; i++) ...[
          if (i > 0) const Divider(height: 18, color: agBorder),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(child: Text('${works[i]['work']}', style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700))),
                  if ((toI(works[i]['missing_acres_jobs']) ?? 0) > 0) _chip('${works[i]['missing_acres_jobs']} no acres', warn: true),
                ]),
                _line('${_f1(works[i]['hours'])} h · ${_f1(works[i]['acres'])} acres · ${works[i]['farms']} farm${works[i]['farms'] == 1 ? '' : 's'}'
                    '${toD(works[i]['acres_per_hour']) != null ? ' · ${_f1(works[i]['acres_per_hour'])} acres/h' : ''}'),
                _line('diesel ${_litres(works[i]['litres'])}${works[i]['rupees'] != null ? ' · ${_rs(works[i]['rupees'])}' : ''}'),
              ]),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(toD(works[i]['l_per_acre']) != null ? '${_f1(works[i]['l_per_acre'])} L' : '—', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const Text('per acre', style: TextStyle(fontSize: 11, color: agMuted)),
            ]),
          ]),
        ],
      ]),
    );
  }

  Widget _generalWork(List<Map> works) {
    if (works.isEmpty) return _card(child: const Text('No general work in these dates.', style: TextStyle(color: agMuted)));
    return _card(
      child: Column(children: [
        for (var i = 0; i < works.length; i++) ...[
          if (i > 0) const Divider(height: 18, color: agBorder),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${works[i]['work']}', style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
                _line('${_f1(works[i]['hours'])} h'
                    '${works[i]['trips'] != null ? ' · ${_tripText(works[i]['trips'])}' : ''}'
                    '${toD(works[i]['lph']) != null ? ' · ${_f1(works[i]['lph'])} L/h' : ''}'),
              ]),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(_litres(works[i]['litres']), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              if (works[i]['rupees'] != null) Text(_rs(works[i]['rupees']), style: const TextStyle(fontSize: 11.5, color: agMuted)),
            ]),
          ]),
        ],
      ]),
    );
  }

  Widget _tractorList(Map d) {
    final list = (d['tractors'] as List).cast<Map>();
    return _card(
      child: Column(children: [
        for (var i = 0; i < list.length; i++) ...[
          if (i > 0) const Divider(height: 18, color: agBorder),
          Align(
            alignment: Alignment.centerLeft,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${list[i]['name']}', style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
              _line('${_f1(list[i]['hours'])} h · worked ${list[i]['days']} d'
                  '${list[i]['utilisation_pct'] != null ? ' (${list[i]['utilisation_pct']}%)' : ''} · idle ${list[i]['idle_days']} d'),
              _line('used (est.) ${_litres(list[i]['litres'])} · filled ${_litres(list[i]['filled_l'])}'
                  '${toD(list[i]['lph']) != null ? ' · ${_f1(list[i]['lph'])} L/h' : ''}'),
            ]),
          ),
        ],
      ]),
    );
  }

  Widget _weekList(Map d) {
    final list = (d['weeks'] as List).cast<Map>();
    return _card(
      child: Column(children: [
        for (var i = 0; i < list.length; i++) ...[
          if (i > 0) const Divider(height: 18, color: agBorder),
          Align(
            alignment: Alignment.centerLeft,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Week of ${_dm('${list[i]['week_start']}')}', style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
              _line('${list[i]['days']} days · ${_f1(list[i]['hours'])} h'
                  '${(toD(list[i]['acres']) ?? 0) > 0 ? ' · ${_f1(list[i]['acres'])} acres' : ''}'),
              _line('used (est.) ${_litres(list[i]['litres'])} · filled ${_litres(list[i]['filled_l'])}'),
            ]),
          ),
        ],
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = data;
    final r = _range();
    final totals = d?['totals'] as Map?;
    final empty = d != null && (toI(totals?['jobs']) ?? 0) == 0;
    final works = ((d?['works'] as List?) ?? []).cast<Map>();
    return Scaffold(
      backgroundColor: agBg,
      appBar: AppBar(
        backgroundColor: agDark,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Tractor analysis', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
      ),
      body: Responsive.constrainedContent(
        context,
        RefreshIndicator(
          onRefresh: _load,
          child: ListView(padding: const EdgeInsets.fromLTRB(14, 14, 14, 40), children: [
            Row(children: [
              Expanded(
                child: _dropdown<String>(
                  value: period,
                  items: [for (final e in _periods.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
                  onChanged: _pickPeriod,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _dropdown<int?>(
                  value: tractorId,
                  items: [
                    const DropdownMenuItem<int?>(value: null, child: Text('All tractors')),
                    for (final t in tractors) DropdownMenuItem<int?>(value: toI(t['id']), child: Text([t['name'], t['model']].where((x) => x != null && '$x'.isNotEmpty).join(' '), overflow: TextOverflow.ellipsis)),
                  ],
                  onChanged: (v) {
                    setState(() => tractorId = v);
                    _load();
                  },
                ),
              ),
            ]),
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 6, 2, 10),
              child: Text('${_dm(r['from'])} – ${_dm(r['to'])}${loading ? ' · loading…' : ''}', style: const TextStyle(fontSize: 12.5, color: agMuted)),
            ),
            if (error != null) _warn(error!),
            if (loading && d == null) const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator(color: agGreen))),
            if (empty) _card(child: const Padding(padding: EdgeInsets.all(18), child: Center(child: Text('No tractor work was entered in these dates.', style: TextStyle(color: agMuted))))),
            if (d != null && !empty) ...[
              _tiles(d),
              _checks(d),
              _h('Day by day', (toI((d['checks'] as Map)['no_meter_end']) ?? 0) > 0 ? '${(d['checks'] as Map)['no_meter_end']} tractor-days without a meter end' : null),
              _dayBars(d),
              _h('By farm', 'Tap a farm to see its work. Diesel is estimated from hours. General work is not in litres per acre.'),
              _farms(d),
              _h('Field work', 'Work with acres — diesel per acre is only worked out here'),
              _fieldWork(works.where((w) => w['group'] == 'field').toList()),
              _h('General work', 'Work without acres — hours, diesel and trips'),
              _generalWork(works.where((w) => w['group'] == 'general').toList()),
              _h('By tractor', '${d['days_in_range']} days in these dates; idle = no job entered'),
              _tractorList(d),
              _h('Week by week', 'Weeks start on Monday'),
              _weekList(d),
            ],
          ]),
        ),
      ),
    );
  }
}

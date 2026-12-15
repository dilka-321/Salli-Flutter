import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/currency.dart';
import '../core/loans.dart';
import '../core/ops.dart';
import '../core/planning.dart';
import '../core/store.dart';
import '../core/util.dart';
import 'plans_common.dart';
import 'theme.dart';
import 'widgets.dart';

/// Loan ⇄ lending offset with the same person.
/// Start from a loan ([loanId]) or a lending ([lendId]); the sheet lists that person's open items on the other side.
Future<void> showOffsetPicker(BuildContext context, {String? loanId, String? lendId}) async {
  final s = StoreScope.read(context);
  final fromLoan = loanId != null;
  final src = loanId != null ? s.loan(loanId) : s.lending(lendId!);
  if (src == null) return;
  final person = fromLoan ? '${(src['lender'] ?? '').toString().trim().isNotEmpty ? src['lender'] : src['name']}' : '${src['name']}';
  final items = fromLoan
      ? s.lendings.where((x) => s.lendRemain(x) > 0.004 && s.samePerson(src, x)).toList()
      : s.loans.where((l) => l['settled'] != true && s.loanRemain(l) > 0.004 && s.samePerson(l, src)).toList();
  if (items.isEmpty) {
    toast(context, fromLoan ? 'No open lendings with $person' : 'No open loans with $person');
    return;
  }
  final pick = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (c) {
      final p = Palette.of(c);
      final srcRem = fromLoan ? s.loanRemain(src) : s.lendRemain(src);
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(c).size.height * .8),
          child: ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), children: [
            Text(fromLoan ? "Settle against $person's lendings" : "Settle against $person's loans", textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(
              fromLoan ? 'You owe $person ${money(srcRem, s.lcur(src))} on ${src['name']}. Pick the lending to set it off against.' : '$person owes you ${money(srcRem, s.lcur(src))}. Pick the loan to set it off against.',
              textAlign: TextAlign.center,
              style: TextStyle(color: p.muted, fontSize: 12.5),
            ),
            const SizedBox(height: 14),
            for (final it in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: p.fg.withOpacity(.05),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: p.line)),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Navigator.pop(c, '${it['id']}'),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(color: (fromLoan ? p.pos : p.neg).withOpacity(.85), borderRadius: BorderRadius.circular(11)),
                          child: Icon(fromLoan ? Icons.call_made_rounded : Icons.account_balance_rounded, color: Colors.black87, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('${it['name']}', style: const TextStyle(fontWeight: FontWeight.w800)),
                            Text(
                              fromLoan
                                  ? 'Lending · given ${fmtDate('${it['created'] ?? ''}')} · of ${money(toD(it['amount']), s.lcur(it))}'
                                  : 'Loan${'${it['lender'] ?? ''}'.isNotEmpty ? ' · ${it['lender']}' : ''} · of ${money(s.loanTotal(it), s.lcur(it))}',
                              style: TextStyle(color: p.muted, fontSize: 12),
                            ),
                          ]),
                        ),
                        const SizedBox(width: 8),
                        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          CountText(money(fromLoan ? s.lendRemain(it) : s.loanRemain(it), s.lcur(it)), style: TextStyle(fontWeight: FontWeight.w800, color: fromLoan ? p.pos : p.neg)),
                          Text('remaining', style: TextStyle(color: p.muted, fontSize: 11)),
                        ]),
                        Icon(Icons.chevron_right_rounded, color: p.muted),
                      ]),
                    ),
                  ),
                ),
              ),
          ]),
        ),
      );
    },
  );
  if (pick == null || !context.mounted) return;
  await Navigator.of(context).push(pageRoute(OffsetSettleScreen(loanId: loanId ?? pick, lendId: fromLoan ? pick : lendId!, fromLoan: fromLoan)));
}

class OffsetSettleScreen extends StatefulWidget {
  const OffsetSettleScreen({super.key, required this.loanId, required this.lendId, required this.fromLoan});
  final String loanId, lendId;
  final bool fromLoan;
  @override
  State<OffsetSettleScreen> createState() => _OffsetSettleScreenState();
}

class _OffsetSettleScreenState extends State<OffsetSettleScreen> {
  final amt = TextEditingController();
  final rateCtl = TextEditingController();
  final refCtl = TextEditingController();
  final noteCtl = TextEditingController();
  String date = today();
  bool? dispFromX; // true: 1 lending-cur = ? loan-cur
  bool _init = false;
  String? err;

  double _p(TextEditingController c) => parseAmount(c.text) ?? 0;
  String _n6(double v) => v.toStringAsFixed(6).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');

  @override
  void dispose() {
    amt.dispose();
    rateCtl.dispose();
    refCtl.dispose();
    noteCtl.dispose();
    super.dispose();
  }

  Widget _line(Palette p, String k, String v, {Color? color, bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Expanded(child: Text(k, style: TextStyle(color: p.muted, fontSize: 13))),
          Text(v, style: TextStyle(color: color, fontWeight: bold ? FontWeight.w800 : FontWeight.w600)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final p = Palette.of(context);
    final l = s.loan(widget.loanId), x = s.lending(widget.lendId);
    if (l == null || x == null) return const Scaffold(body: Center(child: Text('Not found')));
    final lc = s.lcur(l), xc = s.lcur(x);
    final cx = lc != xc;
    final lRem = s.loanRemain(l), xRem = s.lendRemain(x);
    final defR = s.offsetDefaultRate(l, x); // loan-cur per 1 lending-cur
    dispFromX ??= s.fxStrong(xc, lc);
    final fx = dispFromX!;
    final qa = fx ? xc : lc, qb = fx ? lc : xc;
    final defQ = fx ? defR : (defR == 0 ? 0.0 : 1 / defR);
    final rq = _p(rateCtl);
    final r = !cx ? 1.0 : (rq > 0 ? (fx ? rq : 1 / rq) : defR);
    final refQ = _p(refCtl);
    final refR = refQ > 0 ? (fx ? refQ : 1 / refQ) : 0.0;
    final srcCur = widget.fromLoan ? lc : xc;
    final maxSrc = widget.fromLoan ? (r > 0 ? (lRem < xRem * r ? lRem : xRem * r) : lRem) : (r > 0 ? (xRem < lRem / r ? xRem : lRem / r) : xRem);
    if (!_init) {
      _init = true;
      amt.text = plainNum(round2(maxSrc));
      noteCtl.text = '';
    }
    final v = _p(amt);
    final loanAmt = widget.fromLoan ? v : v * r;
    final lendAmt = widget.fromLoan ? (r > 0 ? v / r : 0.0) : v;
    final baseline = lendAmt * (refR > 0 ? refR : defR);
    final diff = cx ? loanAmt - baseline : 0.0;
    final diffB = s.lconv(l, diff.abs(), lc, s.base);

    return Scaffold(
      appBar: AppBar(title: const Text('Loan ⇄ Lending settlement')),
      bottomNavigationBar: kbLift(SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
          child: FilledButton.icon(
            icon: const Icon(Icons.swap_horiz_rounded),
            label: const Text('Settle'),
            onPressed: () {
              if (v <= 0) return setState(() => err = 'Enter an amount above zero.');
              if (cx && r <= 0) return setState(() => err = 'Enter the exchange rate.');
              if (loanAmt > lRem + 0.01) return setState(() => err = 'That is more than the loan balance (${money(lRem, lc)}).');
              if (lendAmt > xRem + 0.01) return setState(() => err = 'That is more than the lending balance (${money(xRem, xc)}).');
              HapticFeedback.lightImpact();
              s.offsetLoanLending(
                loanId: widget.loanId,
                lendId: widget.lendId,
                loanAmt: loanAmt > lRem ? lRem : loanAmt,
                lendAmt: lendAmt > xRem ? xRem : lendAmt,
                refRate: refR,
                date: date,
                note: noteCtl.text,
              );
              Navigator.pop(context);
              toast(context, 'Settled · loan and lending updated');
            },
          ),
        ),
      )),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 30), children: [
        GlassCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Breakdown · ${x['name']}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
            const SizedBox(height: 10),
            _sideRow(p, Icons.account_balance_rounded, 'You owe (loan)', '${l['name']}${'${l['lender'] ?? ''}'.isNotEmpty && l['lender'] != l['name'] ? ' · ${l['lender']}' : ''}', money(lRem, lc), p.neg),
            const SizedBox(height: 8),
            _sideRow(p, Icons.call_made_rounded, 'They owe you (lending)', '${x['name']}', money(xRem, xc), p.pos),
            if (!cx) ...[
              Divider(color: p.line, height: 22),
              _line(p, 'Net after full set-off', lRem >= xRem ? 'You owe ${money(round2(lRem - xRem), lc)}' : 'They owe ${money(round2(xRem - lRem), xc)}', bold: true),
            ],
          ]),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Text('AMOUNT TO SETTLE ($srcCur)', style: TextStyle(color: p.muted, fontSize: 12, fontWeight: FontWeight.w800)),
          const Spacer(),
          ActionChip(label: const Text('Max'), onPressed: () => setState(() => amt.text = plainNum(round2(maxSrc)))),
        ]),
        AmountBox(controller: amt, currency: srcCur, label: '', onChanged: (_) => setState(() => err = null)),
        if (cx) ...[
          const SizedBox(height: 14),
          GlassCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Exchange rate for this settlement', style: TextStyle(fontWeight: FontWeight.w700)),
              Text('The loan is in $lc and the lending is in $xc. Leave blank to use the agreed / app rate.', style: TextStyle(color: p.muted, fontSize: 12.5)),
              const SizedBox(height: 12),
              Row(children: [
                const Text('1 '),
                ActionChip(
                  label: Text('$qa  ⇄', style: TextStyle(color: p.accent, fontWeight: FontWeight.w800)),
                  onPressed: () => setState(() {
                    final a = _p(rateCtl), b = _p(refCtl);
                    dispFromX = !fx;
                    if (a > 0) rateCtl.text = _n6(1 / a);
                    if (b > 0) refCtl.text = _n6(1 / b);
                  }),
                ),
                const Text('  =  '),
                Expanded(
                  child: TextField(
                    controller: rateCtl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(hintText: defQ.toStringAsFixed(4), isDense: true),
                    onChanged: (_) => setState(() => err = null),
                  ),
                ),
                const SizedBox(width: 8),
                Text(qb, style: const TextStyle(fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 16),
              const Text('Reference rate for gain / loss (optional)', style: TextStyle(fontWeight: FontWeight.w700)),
              Text('The rate to measure the exchange gain or loss against. Leave blank to use the agreed / app rate.', style: TextStyle(color: p.muted, fontSize: 12.5)),
              const SizedBox(height: 10),
              Row(children: [
                Text('1 $qa  =  '),
                Expanded(
                  child: TextField(
                    controller: refCtl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(hintText: defQ.toStringAsFixed(4), isDense: true),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                Text(qb, style: const TextStyle(fontWeight: FontWeight.w700)),
              ]),
            ]),
          ),
        ],
        if (v > 0) ...[
          const SizedBox(height: 14),
          GlassCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Result', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              _line(p, 'Cleared from loan · ${l['name']}', money(loanAmt, lc)),
              _line(p, 'Cleared from lending · ${x['name']}', money(lendAmt, xc)),
              _line(p, 'Loan balance after', money(round2(lRem - loanAmt).clamp(0, double.infinity).toDouble(), lc)),
              _line(p, 'Lending balance after', money(round2(xRem - lendAmt).clamp(0, double.infinity).toDouble(), xc)),
              if (cx) ...[
                _line(p, '${refR > 0 ? 'At reference rate' : 'At agreed / app rate'} (1 $qa = ${(refR > 0 ? refQ : defQ).toStringAsFixed(4)} $qb)', money(baseline, lc)),
                if (diff.abs() >= 0.01) ...[
                  Divider(color: p.line),
                  _line(p, 'Exchange ${diff > 0 ? 'gain' : 'loss'}', '${diff > 0 ? '+' : '−'}${money(diffB, s.base)}', color: diff > 0 ? p.pos : p.neg, bold: true),
                  Text('Recorded as ${diff > 0 ? 'income' : 'an expense'} ("Exchange ${diff > 0 ? 'Gain' : 'Loss'}"). No account balance changes.', style: TextStyle(color: p.muted, fontSize: 12)),
                ],
              ],
              const SizedBox(height: 4),
              Text('No cash moves — both balances go down by the same value.', style: TextStyle(color: p.muted, fontSize: 12)),
            ]),
          ),
        ],
        const SizedBox(height: 14),
        DateButton(value: date, label: 'Date', onChanged: (d) => setState(() => date = d)),
        const SizedBox(height: 10),
        TextField(controller: noteCtl, decoration: const InputDecoration(labelText: 'Note (optional)')),
        if (err != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(err!, style: TextStyle(color: p.neg))),
      ]),
    );
  }

  Widget _sideRow(Palette p, IconData ic, String k, String name, String v, Color col) => Row(children: [
        Container(width: 36, height: 36, decoration: BoxDecoration(color: col.withOpacity(.85), borderRadius: BorderRadius.circular(10)), child: Icon(ic, color: Colors.black87, size: 20)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(k, style: TextStyle(color: p.muted, fontSize: 11.5, fontWeight: FontWeight.w700)),
            Text(name, style: const TextStyle(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
          ]),
        ),
        Text(v, style: TextStyle(fontWeight: FontWeight.w800, color: col)),
      ]);
}

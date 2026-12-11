import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:salli_flutter/core/loans.dart';
import 'package:salli_flutter/core/planning.dart';
import 'package:salli_flutter/core/plans.dart';
import 'package:salli_flutter/core/store.dart';
import 'package:salli_flutter/core/util.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppStore s;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    s = AppStore(await SharedPreferences.getInstance());
    s.data = jsonDecode(jsonEncode({
      'accounts': [
        {'id': 'lk', 'name': 'COM LKR', 'currency': 'LKR', 'type': 'wallet'},
        {'id': 'mv', 'name': 'CBM MVR', 'currency': 'MVR', 'type': 'wallet'},
      ],
      'txns': [],
      'categories': [
        {'id': 'bc', 'name': 'Bank Charges', 'kind': 'expense', 'icon': '🏦', 'parent': null},
        {'id': 'in', 'name': 'Interest', 'kind': 'income', 'icon': '🪙', 'parent': null},
      ],
      'settings': {'base': 'LKR'},
    })) as Map<String, dynamic>;
    s.ensureShape();
  });

  test('loan with agreed rate: received amount, payment, fee, delete', () {
    // 1 MVR = 18 LKR agreed (stored as units of LKR per 1 MVR)
    final id = s.saveLoan(name: 'Shali', type: 'personal', lender: '', currency: 'MVR', principal: 1000, rate: 0, months: 0, start: today(), rates: {'LKR': 18}, rateDir: {'LKR': false}, accId: 'mv');
    final l = s.loan(id)!;
    expect(s.txns.single['kind'], 'loan_receive');
    expect(s.txns.single['amount'], 1000);
    expect(s.loanRemainB(l), 18000);
    s.payLoan(id, v: 9000, cur: 'LKR', fee: 100, accId: 'lk', date: today(), note: 'x');
    expect(s.loanPaid(l), 500); // 9000 LKR / 18
    expect(s.txns.where((t) => t['kind'] == 'bank_fee').single['catId'], 'bc');
    final pid = '${s.loanPayments(l).single['id']}';
    s.editLoanPayment(id, pid, v: 18000, fee: 0, accId: 'lk', date: today(), note: 'y');
    expect(s.loanRemain(l), 0);
    expect(s.txns.where((t) => t['kind'] == 'bank_fee'), isEmpty);
    expect(s.loanLinkOfTx(s.txns.first)!.kind, 'loan');
    s.removeLoan(id);
    expect(s.txns, isEmpty);
    expect(s.loans, isEmpty);
  });

  test('loan overdue and schedule', () {
    final id = s.saveLoan(name: 'Bank', type: 'bank', lender: 'BOC', currency: 'LKR', principal: 120000, rate: 12, months: 12, start: addMonths(today(), -2), rates: {}, rateDir: {});
    final l = s.loan(id)!;
    expect(s.loanSchedule(l).length, 12);
    expect(s.loanOverdue(l)!.k, 1);
    expect(s.dueItems().any((d) => d.scr == 'loan'), isTrue);
  });

  test('lending give / receive / remove', () {
    final id = s.saveLending(name: 'Ali', currency: 'LKR', amount: 5000, accId: 'lk', due: addMonths(today(), 1), note: '');
    final x = s.lending(id)!;
    expect(s.txns.single['kind'], 'lend_give');
    s.receiveLending(id, v: 2000, cur: 'LKR', accId: 'lk', date: today(), note: '');
    expect(s.lendRemain(x), 3000);
    s.removeLending(id);
    expect(s.txns, isEmpty);
  });

  test('lending agreed rate is used first when giving and receiving', () {
    final id = s.saveLending(name: 'Nimal', currency: 'MVR', amount: 100, accId: 'lk', due: '2026-12-01', note: '', rates: {'LKR': 20}, rateDir: {'LKR': false});
    final x = s.lending(id)!;
    expect(s.txns.single['amount'], 2000);
    expect(s.lendRemainB(x), 2000);
    s.receiveLending(id, v: 1000, cur: 'LKR', accId: 'lk', date: today(), note: '');
    expect(s.lendRemain(x), 50);
  });

  test('lending entries are shown in the main currency at the lending agreed rate', () {
    final id = s.saveLending(name: 'Dilka', currency: 'LKR', amount: 1000, accId: 'mv', due: '2026-12-01', note: '', rates: {'MVR': 0.05}, rateDir: {'MVR': true});
    final give = s.txns.single;
    expect(give['amount'], 50); // 1000 LKR at 1 MVR = 20 LKR
    expect(s.tBase(give), 1000);
    s.receiveLending(id, v: 10, cur: 'MVR', accId: 'mv', date: today(), note: '');
    final rec = s.txns.firstWhere((t) => t['kind'] == 'lend_receive');
    expect(s.tBase(rec), 200);
    s.settleLendingAgainstExpense(id, v: 5, cur: 'MVR', catId: 'bc', date: today(), note: '');
    final e = s.txns.firstWhere((t) => t['catId'] == 'bc');
    expect(s.tBase(e), 100);
    expect(s.tBase(s.txns.firstWhere((t) => t['kind'] == 'lend_offset')), 100);
  });

  test('lending settled in the main currency shows the exact amount typed (no rounding drift)', () {
    final id = s.saveLending(name: 'Dilka', currency: 'MVR', amount: 3000, accId: 'mv', due: '2026-12-01', note: '', rates: {'LKR': 14.9318}, rateDir: {'LKR': false});
    s.settleLendingAgainstExpense(id, v: 20000, cur: 'LKR', catId: 'bc', date: today(), note: '');
    final e = s.txns.firstWhere((t) => t['catId'] == 'bc');
    expect(s.tBase(e), 20000);
    expect(s.tBase(s.txns.firstWhere((t) => t['kind'] == 'lend_offset')), 20000);
  });

  test('settle lending against an expense: lending goes down, expense booked, balance unchanged', () {
    final id = s.saveLending(name: 'Ali', currency: 'LKR', amount: 5000, accId: 'lk', due: '2026-12-01', note: '');
    final x = s.lending(id)!;
    final bal = s.accBal(s.acc('lk')!);
    s.settleLendingAgainstExpense(id, v: 1200, cur: 'LKR', catId: 'bc', date: today(), note: 'Lunch');
    expect(s.lendRemain(x), 3800);
    expect(s.accBal(s.acc('lk')!), bal);
    final e = s.txns.firstWhere((t) => t['catId'] == 'bc');
    expect(e['amount'], 1200);
    expect(s.isExp(e), true);
    expect(s.canEdit(e), false);
    s.deleteLendPayment(id, '${s.lendPayments(x).single['id']}');
    expect(s.txns.length, 1);
  });

  test('lending taken date sets the lending and its transaction date', () {
    final id = s.saveLending(name: 'Kamal', currency: 'LKR', amount: 1000, accId: 'lk', due: '2026-12-01', note: '', taken: '2026-10-05');
    expect(s.lending(id)!['created'], '2026-10-05');
    expect(s.txns.single['date'], '2026-10-05');
    s.saveLending(id: id, name: 'Kamal', currency: 'LKR', amount: 1000, accId: 'lk', due: '2026-12-01', note: '', taken: '2026-10-07');
    expect(s.txns.single['date'], '2026-10-07');
  });

  test('fixed deposit posts monthly interest once', () {
    final types = s.assetTypes;
    final fdType = types.firstWhere((t) => t['fd'] == true);
    final n = s.saveAsset(name: 'BOC FD', typeId: '${fdType['id']}', value: 120000, note: '', fd: {'currency': 'LKR', 'rate': 12, 'basis': 'yearly', 'start': addMonths(today(), -3), 'months': 12, 'payout': 'monthly', 'accId': 'lk'});
    expect(n, 3);
    expect(s.txns.first['amount'], 1200);
    expect(s.runFDInterest(), 0);
    final nw = s.netWorthDetail();
    expect(nw.A, closeTo(120000 + 3600, .01));
  });

  test('close / manual override: settle and reopen with a custom balance', () {
    final id = s.saveLoan(name: 'Nipun', type: 'personal', lender: '', currency: 'LKR', principal: 1000, rate: 0, months: 0, start: today(), rates: {}, rateDir: {}, accId: 'lk');
    final l = s.loan(id)!;
    expect(s.loanRemain(l), 1000);
    s.settleLoan(id, mode: 'closed');
    expect(s.loanRemain(l), 0);
    s.reopenLoan(id, 400);
    expect(s.loanRemain(l), 400);
    s.payLoan(id, v: 100, cur: 'LKR', fee: 0, accId: 'lk', date: today(), note: 'x');
    expect(s.loanRemain(l), 300);
  });

  test('loan ⇄ lending offset with the same person: both balances drop, no cash moves, exchange loss, delete undoes both', () {
    final lid = s.saveLoan(name: 'Ali loan', type: 'personal', lender: 'Ali', currency: 'MVR', principal: 1000, rate: 0, months: 0, start: today(), rates: {'LKR': 18}, rateDir: {'LKR': false}, accId: 'mv');
    final xid = s.saveLending(name: 'ali ', currency: 'LKR', amount: 9000, accId: 'lk', due: addMonths(today(), 1), note: '');
    final l = s.loan(lid)!, x = s.lending(xid)!;
    expect(s.samePerson(l, x), isTrue);
    expect(s.offsetDefaultRate(l, x), closeTo(1 / 18, 1e-9));
    final balLk = s.accBal(s.acc('lk')!), balMv = s.accBal(s.acc('mv')!), nTx = s.txns.length;
    // at the agreed rate → no gain / loss
    s.offsetLoanLending(loanId: lid, lendId: xid, lendAmt: 4500, loanAmt: 250, date: today());
    expect(s.loanRemain(l), 750);
    expect(s.lendRemain(x), 4500);
    expect(s.txns.length, nTx);
    // own rate 1 MVR = 20 LKR → 4500 LKR clears only 225 MVR → loss of 25 MVR = 450 LKR
    final oid = s.offsetLoanLending(loanId: lid, lendId: xid, lendAmt: 4500, loanAmt: 225, date: today());
    expect(s.lendRemain(x), 0);
    expect(s.loanRemain(l), 525);
    final fx = s.txns.where((t) => t['kind'] == 'fx_loss').single;
    expect(fx['amount'], 450);
    expect(s.offsetFx(oid), -450);
    expect(s.accBal(s.acc('lk')!), balLk);
    expect(s.accBal(s.acc('mv')!), balMv);
    expect(s.loanLinkOfTx(fx)!.kind, 'loan');
    final pid = '${s.lendPayments(x).last['id']}';
    s.deleteLendPayment(xid, pid);
    expect(s.lendRemain(x), 4500);
    expect(s.loanRemain(l), 750);
    expect(s.txns.where((t) => t['kind'] == 'fx_loss'), isEmpty);
  });
}

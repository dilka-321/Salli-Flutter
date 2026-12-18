import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../core/currency.dart';
import '../core/store.dart';
import '../core/util.dart';
import 'lock_screen.dart';
import 'theme.dart';

/// Gives every screen access to the store and rebuilds it on changes.
class StoreScope extends InheritedNotifier<AppStore> {
  const StoreScope({super.key, required AppStore store, required super.child}) : super(notifier: store);
  static AppStore of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;
  static AppStore read(BuildContext c) => c.getInheritedWidgetOfExactType<StoreScope>()!.notifier!;
}

class GlassCard extends StatefulWidget {
  const GlassCard({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.onTap, this.gradient, this.margin});
  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets? margin;
  final VoidCallback? onTap;
  final Gradient? gradient;

  @override
  State<GlassCard> createState() => _GlassCardState();
}

class _GlassCardState extends State<GlassCard> {
  bool _down = false;

  void _press(bool v) {
    if (widget.onTap != null && _down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final onTap = widget.onTap;
    final box = Container(
      margin: widget.margin,
      decoration: p.apple
          // Apple: plain grouped card — white (or #1C1C1E), 16pt corners, no border, barely-there shadow
          // premium: 22pt continuous-feel corners, hairline rim that catches the light, soft layered shadow
          ? BoxDecoration(
              color: widget.gradient == null ? p.card : null,
              gradient: widget.gradient,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: dark ? Colors.white.withOpacity(.06) : Colors.black.withOpacity(.035), width: .8),
              boxShadow: dark
                  ? null
                  : [
                      BoxShadow(color: Colors.black.withOpacity(.035), blurRadius: 2, offset: const Offset(0, 1)),
                      BoxShadow(color: Colors.black.withOpacity(.05), blurRadius: 24, offset: const Offset(0, 10), spreadRadius: -8),
                    ],
            )
          : p.glass
          // frosted glass: milky white, bright rim, soft warm shadow
          ? BoxDecoration(
              gradient: widget.gradient ??
                  const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xD9FFFFFF), Color(0x99FFFFFF)]),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withOpacity(.75), width: 1.2),
              boxShadow: [BoxShadow(color: const Color(0xFF7A3B26).withOpacity(.14), blurRadius: 28, offset: const Offset(0, 12), spreadRadius: -12)],
            )
          : BoxDecoration(
              color: widget.gradient == null ? p.card : null,
              gradient: widget.gradient,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: p.line),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(dark ? .5 : .07), blurRadius: 30, offset: const Offset(0, 14), spreadRadius: -14),
              ],
            ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(p.apple ? 22 : 24),
          onTapDown: onTap == null ? null : (_) => _press(true),
          onTapCancel: onTap == null ? null : () => _press(false),
          onTapUp: onTap == null ? null : (_) => _press(false),
          onTap: onTap == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onTap();
                },
          child: Padding(padding: widget.padding, child: widget.child),
        ),
      ),
    );
    // sinks a little while pressed. (No per-card fade-in: it made big pages repaint every frame while opening.)
    return AnimatedScale(scale: _down ? .975 : 1, duration: const Duration(milliseconds: 140), curve: Curves.easeOut, child: box);
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.action, this.onAction});
  final String text;
  final String? action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 10),
      child: Row(children: [
        Expanded(child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
        if (action != null) TextButton(onPressed: onAction, child: Text(action!, style: TextStyle(color: p.accent, fontWeight: FontWeight.w600))),
      ]),
    );
  }
}

class EmojiTile extends StatelessWidget {
  const EmojiTile(this.emoji, {super.key, this.tint, this.size = 46});
  final String emoji;
  final Color? tint;
  final double size;
  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: (tint ?? p.fg).withOpacity(.08),
        borderRadius: BorderRadius.circular(size * .32),
        border: Border.all(color: p.line),
      ),
      child: Text(emoji, style: TextStyle(fontSize: size * .45)),
    );
  }
}

/// One transaction row, same layout as the web app list.
class TxTile extends StatelessWidget {
  const TxTile({super.key, required this.t, this.onTap});
  final J t;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final p = Palette.of(context);
    final inc = t['type'] == 'income';
    final c = s.accCur(t['accId']);
    final note = (t['note'] ?? '').toString();
    final color = inc ? p.pos : p.neg;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(children: [
          EmojiTile(s.txIcon(t), tint: inc ? p.pos : p.neg),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.txTitle(t), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(s.accName(t['accId']), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.muted, fontSize: 13)),
              if (note.isNotEmpty) Text(note, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.muted, fontSize: 12.5, fontStyle: FontStyle.italic)),
            ]),
          ),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            CountText(money(s.tBase(t), s.base), style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 15.5, fontFeatures: const [FontFeature.tabularFigures()])),
            if (c != s.base) CountText(money(toD(t['amount']), c), style: TextStyle(color: color.withOpacity(.75), fontSize: 12)),
          ]),
        ]),
      ),
    );
  }
}

/// Transactions grouped by day with the day's in/out totals (like the web dashboard).
class TxGroups extends StatelessWidget {
  const TxGroups({super.key, required this.list, required this.onOpen});
  final List<J> list;
  final void Function(J t) onOpen;
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final p = Palette.of(context);
    final sorted = [...list]..sort((a, b) => ('${b['date']}${b['time'] ?? ''}').compareTo('${a['date']}${a['time'] ?? ''}'));
    final groups = <String, List<J>>{};
    for (final t in sorted) {
      groups.putIfAbsent('${t['date']}', () => []).add(t);
    }
    final td = today();
    final yd = isoDate(DateTime.now().subtract(const Duration(days: 1)));
    final children = <Widget>[];
    groups.forEach((d, arr) {
      final inn = arr.where((t) => t['type'] == 'income').fold(0.0, (a, t) => a + s.tBase(t));
      final out = arr.where((t) => t['type'] != 'income').fold(0.0, (a, t) => a + s.tBase(t));
      children.add(Padding(
        padding: const EdgeInsets.fromLTRB(6, 16, 6, 8),
        child: Row(children: [
          Text(d == td ? 'Today' : d == yd ? 'Yesterday' : fmtDate(d), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(color: p.accent.withOpacity(.14), borderRadius: BorderRadius.circular(99)),
            child: Text(weekday(d), style: TextStyle(color: p.accent, fontSize: 12, fontWeight: FontWeight.w700)),
          ),
          const Spacer(),
          if (inn > 0) Text('↑ ${money(inn, s.base)}', style: TextStyle(color: p.pos, fontSize: 12.5, fontWeight: FontWeight.w700)),
          if (inn > 0 && out > 0) const SizedBox(width: 8),
          if (out > 0) Text('↓ ${money(out, s.base)}', style: TextStyle(color: p.neg, fontSize: 12.5, fontWeight: FontWeight.w700)),
        ]),
      ));
      children.add(GlassCard(
        padding: EdgeInsets.zero,
        child: Column(children: [
          for (var i = 0; i < arr.length; i++) ...[
            if (i > 0) Divider(height: 1, color: p.line),
            TxTile(t: arr[i], onTap: () => onOpen(arr[i])),
          ]
        ]),
      ));
    });
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
  }
}

class EmptyNote extends StatelessWidget {
  const EmptyNote(this.text, {super.key, this.icon = Icons.inbox_outlined});
  final String text;
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Column(children: [
        Icon(icon, size: 42, color: p.muted),
        const SizedBox(height: 10),
        Text(text, textAlign: TextAlign.center, style: TextStyle(color: p.muted)),
      ]),
    );
  }
}

void toast(BuildContext c, String msg) {
  ScaffoldMessenger.of(c)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg), duration: const Duration(seconds: 2)));
}

/// iOS page push: full slide from the right with the page underneath moving back by a third, plus the
/// edge swipe-back gesture (drag from the left edge to go back, following your finger 1:1).
class _ApplePageRoute<T> extends CupertinoPageRoute<T> {
  _ApplePageRoute({required super.builder});
  @override
  Duration get transitionDuration => const Duration(milliseconds: 380);
  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 320);
}

/// Page route used for every page: Apple style → iOS push with swipe-back; other styles → fast slide-and-fade.
Route<T> pageRoute<T>(Widget page) {
  final ctx = rootNavKey.currentContext;
  final apple = ctx != null && (Theme.of(ctx).extension<Palette>()?.apple ?? false);
  if (apple) return _ApplePageRoute<T>(builder: (_) => page);
  return _fadeRoute<T>(page);
}

Route<T> _fadeRoute<T>(Widget page) => PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 250),
      // glass look: each page carries the warm backdrop, so pages never show through each other while sliding
      pageBuilder: (c, __, ___) => Palette.of(c).glass ? GlassBackdrop(child: page) : page,
      transitionsBuilder: (_, a, sa, child) {
        final move = CurvedAnimation(parent: a, curve: Curves.fastOutSlowIn, reverseCurve: Curves.easeInCubic);
        // fade only during the first part so the page is fully solid sooner (less work for the GPU)
        final fade = CurvedAnimation(parent: a, curve: const Interval(0, .55, curve: Curves.easeOut), reverseCurve: const Interval(.3, 1, curve: Curves.easeIn));
        final back = CurvedAnimation(parent: sa, curve: Curves.fastOutSlowIn, reverseCurve: Curves.easeInCubic);
        return SlideTransition(
          position: Tween(begin: const Offset(.18, 0), end: Offset.zero).animate(move),
          child: FadeTransition(
            opacity: fade,
            child: SlideTransition(
              position: Tween(begin: Offset.zero, end: const Offset(-.08, 0)).animate(back),
              child: RepaintBoundary(child: child),
            ),
          ),
        );
      },
    );

/// Money that counts up smoothly to its value (and glides when the value changes).
class CountUpMoney extends StatelessWidget {
  const CountUpMoney(this.value, this.cur, {super.key, this.style});
  final double value;
  final String cur;
  final TextStyle? style;
  @override
  Widget build(BuildContext context) => CountText(money(value, cur), style: style); // counts up on open and on coming back
}

/// A page's bottom button bar (Save etc.) rides above the keyboard, like Add Expense, so it can always be reached.
Widget? kbLift(Widget? w) => w == null ? null : Builder(builder: (c) => Padding(padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom), child: w));

/// Keyboard helpers for every page:
/// - a slim "Done" bar sits on top of any open keyboard (the iPhone number pad has no Done key), and pages make room for it;
/// - tapping anywhere outside a text box hides the keyboard.
class KeyboardDone extends StatelessWidget {
  const KeyboardDone({super.key, required this.child});
  final Widget child;
  static const _h = 42.0;

  static void hide() => FocusManager.instance.primaryFocus?.unfocus();

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final kb = mq.viewInsets.bottom;
    final open = kb > 80;
    final p = Palette.of(context);
    return Stack(children: [
      Positioned.fill(
        child: MediaQuery(
          data: open ? mq.copyWith(viewInsets: mq.viewInsets.copyWith(bottom: kb + _h)) : mq,
          child: GestureDetector(behavior: HitTestBehavior.translucent, onTap: hide, child: child),
        ),
      ),
      if (open)
        Positioned(
          left: 0,
          right: 0,
          bottom: kb,
          height: _h,
          child: Material(
            color: p.card,
            child: DecoratedBox(
              decoration: BoxDecoration(border: Border(top: BorderSide(color: p.line))),
              child: Row(children: [
                const Spacer(),
                TextButton.icon(
                  onPressed: hide,
                  icon: Icon(Icons.keyboard_hide_rounded, size: 18, color: p.accent),
                  label: Text('Done', style: TextStyle(color: p.accent, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 6),
              ]),
            ),
          ),
        ),
    ]);
  }
}

/// Lets money figures replay their count-up when you come back to a page.
final CountRouteObserver countRouteObserver = CountRouteObserver();

class CountRouteObserver extends RouteObserver<ModalRoute<dynamic>> {
  /// true when the page just closed was a full page (not a sheet, menu or dialog)
  bool lastPopWasPage = false;
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    lastPopWasPage = route is PageRoute;
    super.didPop(route, previousRoute);
  }
}

final _moneyRx = RegExp(r'^([-+]?[^\d\s]*\s?)(\d{1,3}(?:,\d{3})*)(\.\d+)?$');
final _fmtCache = <int, NumberFormat>{};

/// A money figure ("Rs 1,234.50") that counts up from zero when its page opens and again when you
/// return to the page. Anything that isn't a money figure is shown as plain text.
class CountText extends StatefulWidget {
  const CountText(this.text, {super.key, this.style, this.maxLines, this.overflow, this.textAlign, this.softWrap});
  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;
  final bool? softWrap;
  @override
  State<CountText> createState() => _CountTextState();
}

class _CountTextState extends State<CountText> with SingleTickerProviderStateMixin, RouteAware {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 750));
  ModalRoute<dynamic>? _route;

  @override
  void initState() {
    super.initState();
    _c.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final r = ModalRoute.of(context);
    if (r != _route) {
      if (_route != null) countRouteObserver.unsubscribe(this);
      _route = r;
      if (r != null) countRouteObserver.subscribe(this, r);
    }
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) _c.value = 1;
  }

  @override
  void didPopNext() {
    if (mounted && countRouteObserver.lastPopWasPage && !(MediaQuery.maybeDisableAnimationsOf(context) ?? false)) _c.forward(from: 0);
  }

  @override
  void dispose() {
    if (_route != null) countRouteObserver.unsubscribe(this);
    _c.dispose();
    super.dispose();
  }

  Text _t(String v) => Text(v, style: widget.style, maxLines: widget.maxLines, overflow: widget.overflow, textAlign: widget.textAlign, softWrap: widget.softWrap);

  @override
  Widget build(BuildContext context) {
    final m = _moneyRx.firstMatch(widget.text.trim());
    if (m == null) return _t(widget.text);
    final dec = m.group(3) == null ? 0 : m.group(3)!.length - 1;
    final full = double.tryParse('${m.group(2)!.replaceAll(',', '')}${m.group(3) ?? ''}') ?? 0;
    if (full == 0) return _t(widget.text);
    final f = _fmtCache[dec] ??= NumberFormat(dec > 0 ? '#,##0.${'0' * dec}' : '#,##0', 'en_US');
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        if (_c.value >= 1) return _t(widget.text);
        final v = full * Curves.easeOutCubic.transform(_c.value);
        return _t('${m.group(1)}${f.format(v)}');
      },
    );
  }
}

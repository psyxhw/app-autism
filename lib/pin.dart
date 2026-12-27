import 'package:flutter/material.dart';
import 'data.dart';
import 'ui.dart';

/// Wraps a page of the child's side: leaving it, also with the phone's back button, asks for the PIN.
class ParentLock extends StatelessWidget {
  final Widget child;
  final VoidCallback onUnlock;
  const ParentLock({super.key, required this.child, required this.onUnlock});
  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (popped, _) async {
      if (popped) return;
      final ok = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => PinScreen(
        title: t('Parent PIN', 'Code PIN du parent'),
        note: data.pin == AppData.samplePin ? t('In this demo the PIN is 1234', 'Dans cette démo, le code est 1234') : '',
        right: t('Correct', 'Code correct'),
        check: (pin) => pin == data.pin,
      )));
      if (ok == true && context.mounted) onUnlock();
    },
    child: child,
  );
}

class ParentButton extends StatelessWidget {
  final Color color;
  const ParentButton({super.key, required this.color});
  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: () => Navigator.maybePop(context),
    icon: Icon(Icons.lock, color: color, size: 20),
    label: Text('Parent', style: TextStyle(color: color, fontSize: 16)),
  );
}

/// The parent types a new PIN twice.
Future<void> changePin(BuildContext context) async {
  var first = '';
  final chosen = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => PinScreen(title: t('Choose a new PIN', 'Choisissez un code'), check: (pin) { first = pin; return true; })));
  if (chosen != true || !context.mounted) return;
  final same = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => PinScreen(title: t('Type it again', 'Retapez le code'), check: (pin) => pin == first)));
  if (same != true || !context.mounted) return;
  data.pin = first;
  say(context, t('The PIN has changed', 'Le code a changé'));
}

/// Four digits. Closes with true when [check] accepts them.
class PinScreen extends StatefulWidget {
  final String title, note;
  /// Shown in green for a moment before closing. Empty: closes at once.
  final String right;
  final bool Function(String pin) check;
  const PinScreen({super.key, required this.title, required this.check, this.note = '', this.right = ''});
  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  String typed = '';
  bool wrong = false, correct = false;

  Future<void> press(String digit) async {
    if (typed.length == 4) return;
    setState(() { typed += digit; wrong = false; });
    if (typed.length < 4) return;
    if (widget.check(typed)) {
      if (widget.right.isNotEmpty) {
        setState(() => correct = true);
        await Future.delayed(const Duration(milliseconds: 700));
      }
      if (mounted) Navigator.pop(context, true);
    } else {
      setState(() { typed = ''; wrong = true; });
    }
  }

  Color get tint => correct ? Colors.green.shade800 : wrong ? Colors.red.shade800 : orange;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: cream,
    appBar: AppBar(backgroundColor: cream),
    body: Center(child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(24, 0, 24, 24), child: Column(children: [
      Icon(correct ? Icons.lock_open : Icons.lock, size: 44, color: tint),
      const SizedBox(height: 8),
      Text(widget.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: brown)),
      SizedBox(height: 26, child: Text(correct ? widget.right : wrong ? t('Wrong PIN, try again', 'Code incorrect, réessayez') : widget.note, style: TextStyle(fontSize: 16, color: wrong || correct ? tint : brown))),
      if (wrong && widget.note.isNotEmpty) Text(widget.note, style: const TextStyle(color: brown)),
      const SizedBox(height: 12),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [for (var i = 0; i < 4; i++) Container(
        width: 18, height: 18, margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(shape: BoxShape.circle, color: i < typed.length ? tint : Colors.white, border: Border.all(color: tint, width: 2)),
      )]),
      const SizedBox(height: 22),
      SizedBox(width: 264, child: Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.end, children: [
        for (final k in ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0', '<']) SizedBox(width: 80, height: 62, child: ElevatedButton(
          onPressed: () => correct ? null : k == '<' ? setState(() => typed = typed.isEmpty ? '' : typed.substring(0, typed.length - 1)) : press(k),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: brown, elevation: 0, padding: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
          child: k == '<' ? Icon(Icons.backspace_outlined, semanticLabel: t('Delete', 'Effacer')) : Text(k, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        )),
      ])),
    ]))),
  );
}
